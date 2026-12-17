use cpal::{
    FromSample, Sample, SampleFormat, SizedSample, Stream,
    traits::{DeviceTrait, HostTrait, StreamTrait},
};
use std::{
    ffi::{CStr, CString, c_char, c_void},
    path::PathBuf,
    sync::{Arc, Mutex},
    time::Instant,
};
type Buffer = Arc<Mutex<Vec<i16>>>;
pub struct Mic {
    stream: Stream,
    samples: Buffer,
    rate: u32,
    pub started: Instant,
}
fn record<T: SizedSample>(
    device: &cpal::Device,
    cfg: &cpal::StreamConfig,
    out: Buffer,
) -> Result<Stream, String>
where
    i16: FromSample<T>,
{
    let channels = cfg.channels as usize;
    let limit = cfg.sample_rate.0 as usize * 30;
    device
        .build_input_stream(
            cfg,
            move |data: &[T], _| {
                if let Ok(mut v) = out.try_lock() {
                    let rem = limit.saturating_sub(v.len());
                    v.extend(
                        data.chunks_exact(channels)
                            .take(rem)
                            .map(|p| i16::from_sample(p[0])),
                    );
                }
            },
            |_| eprintln!("Audio input interrupted"),
            None,
        )
        .map_err(|e| e.to_string())
}
fn paths() -> Result<(PathBuf, PathBuf), String> {
    let dir = std::env::current_exe()
        .map_err(|e| e.to_string())?
        .parent()
        .unwrap()
        .to_owned();
    let lib = dir.join(if cfg!(windows) {
        "libvosk.dll"
    } else if cfg!(target_os = "macos") {
        "libvosk.dylib"
    } else {
        "libvosk.so"
    });
    let model = std::env::var_os("OPENSKYDIVE_VOSK_MODEL")
        .map(PathBuf::from)
        .unwrap_or_else(|| dir.join("model"));
    if !lib.is_file() || !model.join("am/final.mdl").is_file() {
        return Err("Instala la biblioteca Vosk y la carpeta model junto al ejecutable.".into());
    }
    Ok((lib, model))
}
impl Mic {
    pub fn start() -> Result<Self, String> {
        paths()?;
        let device = cpal::default_host()
            .default_input_device()
            .ok_or("No hay micrófono disponible.")?;
        let conf = device
            .default_input_config()
            .map_err(|_| "Revisa el permiso del micrófono.")?;
        let cfg = conf.config();
        let samples = Arc::new(Mutex::new(Vec::new()));
        let stream = match conf.sample_format() {
            SampleFormat::I16 => record::<i16>(&device, &cfg, samples.clone()),
            SampleFormat::F32 => record::<f32>(&device, &cfg, samples.clone()),
            SampleFormat::U16 => record::<u16>(&device, &cfg, samples.clone()),
            _ => Err("Formato de micrófono incompatible.".into()),
        }?;
        stream.play().map_err(|e| e.to_string())?;
        Ok(Self {
            stream,
            samples,
            rate: cfg.sample_rate.0,
            started: Instant::now(),
        })
    }
    pub fn finish(self) -> (Vec<i16>, u32) {
        drop(self.stream);
        let data = std::mem::take(&mut *self.samples.lock().unwrap());
        (data, self.rate)
    }
}

pub fn decode(samples: Vec<i16>, rate: u32, commands: bool) -> Result<String, String> {
    if samples.len() < rate as usize / 5 {
        return Err("Mantén pulsado el atajo mientras hablas.".into());
    }
    let (lib, path) = paths()?;
    let path = CString::new(path.to_string_lossy().as_bytes()).map_err(|e| e.to_string())?;
    type Ptr = *mut c_void;
    // Vosk C ABI. Resolve every symbol before allocating handles. The library
    // remains loaded through the last call and the result is copied before free.
    unsafe {
        let api = libloading::Library::new(lib).map_err(|e| e.to_string())?;
        macro_rules! sym {
            ($name:literal,$ty:ty) => {
                api.get::<$ty>($name).map_err(|e| e.to_string())?
            };
        }
        let model_new = sym!(
            b"vosk_model_new",
            unsafe extern "C" fn(*const c_char) -> Ptr
        );
        let model_free = sym!(b"vosk_model_free", unsafe extern "C" fn(Ptr));
        let new = sym!(
            b"vosk_recognizer_new",
            unsafe extern "C" fn(Ptr, f32) -> Ptr
        );
        let restricted = sym!(
            b"vosk_recognizer_new_grm",
            unsafe extern "C" fn(Ptr, f32, *const c_char) -> Ptr
        );
        let free = sym!(b"vosk_recognizer_free", unsafe extern "C" fn(Ptr));
        let accept = sym!(
            b"vosk_recognizer_accept_waveform_s",
            unsafe extern "C" fn(Ptr, *const i16, i32) -> i32
        );
        let result = sym!(
            b"vosk_recognizer_final_result",
            unsafe extern "C" fn(Ptr) -> *const c_char
        );
        let model = model_new(path.as_ptr());
        if model.is_null() {
            return Err("Modelo de voz no válido.".into());
        }
        let rec = if commands {
            let grammar=cr#"["abre la calculadora","abre las notas","abre el editor","abre el correo","subir","bajar","señalar","hacer clic","[unk]"]"#;
            restricted(model, rate as f32, grammar.as_ptr())
        } else {
            new(model, rate as f32)
        };
        if rec.is_null() {
            model_free(model);
            return Err("No se pudo iniciar Vosk.".into());
        }
        let mut text = String::new();
        if accept(rec, samples.as_ptr(), samples.len() as i32) >= 0 {
            let raw = result(rec);
            if !raw.is_null() {
                if let Ok(v) =
                    serde_json::from_slice::<serde_json::Value>(CStr::from_ptr(raw).to_bytes())
                {
                    text = v["text"].as_str().unwrap_or_default().trim().to_owned();
                }
            }
        }
        free(rec);
        model_free(model);
        if text.is_empty() {
            Err("No se reconoció voz. Vuelve a intentarlo.".into())
        } else {
            Ok(text)
        }
    }
}

#[test]
#[ignore = "Requires Vosk beside the test binary and 16 kHz mono signed PCM"]
fn spanish_audio() {
    let bytes = std::fs::read(std::env::var("TEST_PCM").unwrap()).unwrap();
    let words = decode(
        bytes
            .chunks_exact(2)
            .map(|p| i16::from_le_bytes([p[0], p[1]]))
            .collect(),
        16000,
        true,
    )
    .unwrap();
    println!("{words}");
    assert!(words.contains("calculadora"));
}
