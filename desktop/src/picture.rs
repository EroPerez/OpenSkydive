use image::{DynamicImage, ImageReader, RgbaImage};
use std::path::Path;

pub struct Picture {
    pub pixels: eframe::egui::ColorImage,
    pub jpeg: Vec<u8>,
}
pub fn prepare(image: DynamicImage) -> Result<Picture, String> {
    let mut rgb = image.thumbnail(1800, 1800).to_rgb8();
    // Composite transparent pixels over white, so hidden RGB is never sent.
    if image.color().has_alpha() {
        let rgba = image.thumbnail(1800, 1800).to_rgba8();
        for (out, p) in rgb.pixels_mut().zip(rgba.pixels()) {
            for channel in &mut out.0 {
                *channel = 255 - ((255 - *channel as u16) * p[3] as u16 / 255) as u8;
            }
        }
    }
    let mut jpeg = Vec::new();
    image::codecs::jpeg::JpegEncoder::new_with_quality(&mut jpeg, 90)
        .encode_image(&rgb)
        .map_err(|_| "No se pudo codificar la captura.")?;
    let pixels = eframe::egui::ColorImage::from_rgb(
        [rgb.width() as usize, rgb.height() as usize],
        rgb.as_raw(),
    );
    Ok(Picture { pixels, jpeg })
}
pub fn open(path: &Path) -> Result<Picture, String> {
    let mut reader = ImageReader::open(path)
        .and_then(|r| r.with_guessed_format())
        .map_err(|_| "No se pudo abrir la imagen.")?;
    let mut limits = image::Limits::default();
    limits.max_image_width = Some(12000);
    limits.max_image_height = Some(12000);
    limits.max_alloc = Some(192 * 1024 * 1024);
    reader.limits(limits);
    prepare(
        reader
            .decode()
            .map_err(|_| "Usa una captura PNG, JPEG o WebP de menor tamaño.")?,
    )
}
pub fn paste() -> Result<Picture, String> {
    let p = arboard::Clipboard::new()
        .and_then(|mut c| c.get_image())
        .map_err(|_| "Copia primero una imagen al portapapeles.")?;
    let img = RgbaImage::from_raw(p.width as u32, p.height as u32, p.bytes.into_owned())
        .ok_or("Imagen no válida.")?;
    prepare(img.into())
}
#[cfg(target_os = "linux")]
pub fn capture() -> Result<Picture, String> {
    use ashpd::desktop::screenshot::Screenshot;
    let error = "Captura cancelada o portal no disponible. Usa Impr Pant y pega la imagen.";
    let rt = tokio::runtime::Builder::new_current_thread()
        .enable_all()
        .build()
        .map_err(|_| error)?;
    let shot = rt
        .block_on(async {
            tokio::time::timeout(
                std::time::Duration::from_secs(90),
                Screenshot::request().interactive(true).send(),
            )
            .await
        })
        .map_err(|_| error)?
        .and_then(|r| r.response())
        .map_err(|_| error)?;
    open(&shot.uri().to_file_path().map_err(|_| error)?)
}
#[cfg(target_os = "macos")]
pub fn capture() -> Result<Picture, String> {
    let ok = std::process::Command::new("/usr/sbin/screencapture")
        .arg("-ic")
        .status()
        .is_ok_and(|s| s.success());
    if !ok {
        return Err("Captura cancelada.".into());
    }
    paste()
}
#[cfg(target_os = "windows")]
pub fn capture() -> Result<Picture, String> {
    std::process::Command::new("explorer.exe")
        .arg("ms-screenclip:")
        .spawn()
        .map_err(|_| "Usa Win + Mayús + S.")?;
    Err("Selecciona la zona y pulsa Pegar imagen.".into())
}
#[cfg(test)]
mod tests {
    use super::*;
    #[test]
    fn preview() {
        let p = prepare(DynamicImage::new_rgba8(2000, 1000)).unwrap();
        assert_eq!(p.pixels.size, [1800, 900]);
        assert_eq!(p.pixels.pixels[0], eframe::egui::Color32::WHITE);
        assert!(image::load_from_memory(&p.jpeg).is_ok());
    }
}
