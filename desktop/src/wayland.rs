//! Wayland sessions are user initiated and never persist grants between launches.
use super::*;
use ashpd::desktop::{
    PersistMode,
    global_shortcuts::{GlobalShortcuts, NewShortcut},
    remote_desktop::{Axis, DeviceType, KeyState, RemoteDesktop},
    screencast::{CursorMode, Screencast, SourceType},
};
use futures_util::{StreamExt, stream};
use global_hotkey::hotkey::Code;
use std::{
    process::{Command, Stdio},
    sync::mpsc::{Sender, TryRecvError},
    time::{Duration, Instant},
};
type Error = Box<dyn std::error::Error>;
type Key = (Code, bool);
enum Message {
    Key(Key),
    Info(String),
    Frame(picture::Picture),
}
#[derive(Clone, Copy)]
enum Input {
    Snap,
    Move(f64, f64),
    Click(f64, f64),
    Scroll(f64, f64, i32),
}

struct Link<T> {
    send: Sender<T>,
    events: Receiver<Message>,
}
impl<T> Link<T> {
    fn spawn(
        ctx: egui::Context,
        job: impl FnOnce(Receiver<T>, Sender<Message>, egui::Context) -> Result<(), Error>
        + Send
        + 'static,
    ) -> Self
    where
        T: Send + 'static,
    {
        let (send, rx) = mpsc::channel();
        let (tx, events) = mpsc::channel();
        std::thread::spawn(move || {
            if let Err(e) = job(rx, tx.clone(), ctx.clone()) {
                let _ = tx.send(Message::Info(format!("Portal: {e}")));
            }
            drop(tx);
            ctx.request_repaint();
        });
        Self { send, events }
    }
    fn drain(link: &mut Option<Self>, out: &mut Vec<Message>) {
        if let Some(active) = link {
            loop {
                match active.events.try_recv() {
                    Ok(msg) => out.push(msg),
                    Err(TryRecvError::Disconnected) => {
                        *link = None;
                        break;
                    }
                    Err(TryRecvError::Empty) => break,
                }
            }
        }
    }
}
#[derive(Default)]
pub struct Portal {
    keys: Option<Link<()>>,
    screen: Option<Link<Input>>,
    info: String,
    preview: Option<egui::TextureHandle>,
    position: Option<(f64, f64)>,
    pending: Option<(Input, Instant)>,
    stamp: Option<Instant>,
}
pub fn active() -> bool {
    std::env::var("XDG_SESSION_TYPE").as_deref() == Ok("wayland")
        || std::env::var_os("WAYLAND_DISPLAY").is_some()
}
fn runtime() -> std::io::Result<tokio::runtime::Runtime> {
    tokio::runtime::Builder::new_current_thread()
        .enable_all()
        .build()
}

fn shortcuts(rx: Receiver<()>, tx: Sender<Message>, ctx: egui::Context) -> Result<(), Error> {
    runtime()?.block_on(async {
        let portal = GlobalShortcuts::new().await?;
        let session = portal.create_session().await?;
        let list = [
            ("voice", "Dictar", "CTRL+SHIFT+space"),
            ("capture", "Capturar", "CTRL+SHIFT+k"),
            ("pause", "Pausa", "CTRL+SHIFT+p"),
            ("show", "Mostrar", "CTRL+SHIFT+j"),
        ]
        .map(|(id, name, key)| NewShortcut::new(id, name).preferred_trigger(key));
        let down = portal
            .receive_activated()
            .await?
            .map(|e| (e.shortcut_id().to_owned(), true));
        let up = portal
            .receive_deactivated()
            .await?
            .map(|e| (e.shortcut_id().to_owned(), false));
        let mut events = stream::select(down, up);
        let bound = portal
            .bind_shortcuts(&session, &list, None)
            .await?
            .response()?;
        tx.send(Message::Info(
            bound
                .shortcuts()
                .iter()
                .map(|s| format!("{} · {}", s.description(), s.trigger_description()))
                .collect::<Vec<_>>()
                .join("   "),
        ))?;
        ctx.request_repaint();
        while matches!(rx.try_recv(), Err(TryRecvError::Empty)) {
            match tokio::time::timeout(Duration::from_millis(250), events.next()).await {
                Ok(Some((id, down))) => {
                    let code = match id.as_str() {
                        "voice" => Code::Space,
                        "capture" => Code::KeyK,
                        "pause" => Code::KeyP,
                        "show" => Code::KeyJ,
                        _ => continue,
                    };
                    tx.send(Message::Key((code, down)))?;
                    ctx.request_repaint();
                }
                Ok(None) => break,
                Err(_) => {}
            }
        }
        session.close().await?;
        Ok(())
    })
}

fn capture(fd: std::os::fd::OwnedFd, node: u32) -> Result<picture::Picture, Error> {
    // Pass the portal's PipeWire socket as stdin, never connect to the default graph.
    let out = Command::new("/usr/bin/timeout")
        .args([
            "10",
            "/usr/bin/gst-launch-1.0",
            "-q",
            "pipewiresrc",
            "fd=0",
            &format!("path={node}"),
            "num-buffers=1",
            "!",
            "videoconvert",
            "!",
            "pngenc",
            "!",
            "fdsink",
            "fd=1",
        ])
        .stdin(Stdio::from(fd))
        .output()?;
    if !out.status.success() {
        return Err(
            "No se pudo leer PipeWire. Comprueba GStreamer y gstreamer1.0-pipewire.".into(),
        );
    }
    Ok(picture::prepare(image::load_from_memory_with_format(
        &out.stdout,
        image::ImageFormat::Png,
    )?)?)
}

fn coords(x: f64, y: f64, w: i32, h: i32) -> Result<(f64, f64), Error> {
    if w <= 0 || h <= 0 || !(0.0..=1.0).contains(&x) || !(0.0..=1.0).contains(&y) {
        return Err("Posición inválida.".into());
    }
    Ok((x * (w - 1) as f64, y * (h - 1) as f64))
}

fn share(rx: Receiver<Input>, tx: Sender<Message>, ctx: egui::Context) -> Result<(), Error> {
    if !std::path::Path::new("/usr/bin/gst-launch-1.0").exists() {
        return Err("Instala gstreamer1.0-tools, gstreamer1.0-plugins-base, gstreamer1.0-plugins-good y gstreamer1.0-pipewire.".into());
    }
    runtime()?.block_on(async {
        let remote = RemoteDesktop::new().await?;
        let cast = Screencast::new().await?;
        let session = remote.create_session().await?;
        remote
            .select_devices(
                &session,
                DeviceType::Pointer.into(),
                None,
                PersistMode::DoNot,
            )
            .await?
            .response()?;
        cast.select_sources(
            &session,
            CursorMode::Hidden,
            SourceType::Monitor.into(),
            false,
            None,
            PersistMode::DoNot,
        )
        .await?
        .response()?;
        let grant = remote.start(&session, None).await?.response()?;
        if !grant.devices().contains(DeviceType::Pointer) {
            return Err("Falta permiso del puntero.".into());
        }
        let monitor = grant
            .streams()
            .and_then(|s| s.first())
            .ok_or("No se compartió ningún monitor.")?;
        let node = monitor.pipe_wire_node_id();
        let (w, h) = monitor
            .size()
            .ok_or("El portal no informó las dimensiones lógicas.".to_string())?;
        let mut closed = session.receive_closed().await?;
        let mut next = Some(Input::Snap);
        let mut last = Instant::now();
        loop {
            if last.elapsed() > Duration::from_secs(90) {
                break;
            }
            if let Some(input) = next.take() {
                last = Instant::now();
                match input {
                    Input::Snap => {
                        let fd = cast.open_pipe_wire_remote(&session).await?;
                        let pic = capture(fd, node)?;
                        tx.send(Message::Frame(pic))?;
                    }
                    Input::Move(x, y) | Input::Click(x, y) | Input::Scroll(x, y, _) => {
                        let (x, y) = coords(x, y, w, h)?;
                        remote
                            .notify_pointer_motion_absolute(&session, node, x, y)
                            .await?;
                        match input {
                            Input::Click(..) => {
                                remote
                                    .notify_pointer_button(&session, 0x110, KeyState::Pressed)
                                    .await?;
                                remote
                                    .notify_pointer_button(&session, 0x110, KeyState::Released)
                                    .await?;
                            }
                            Input::Scroll(_, _, n) => {
                                remote
                                    .notify_pointer_axis_discrete(&session, Axis::Vertical, n)
                                    .await?
                            }
                            _ => {}
                        }
                        tx.send(Message::Info(
                            "Acción enviada. Actualiza la vista para continuar.".into(),
                        ))?;
                    }
                }
                ctx.request_repaint();
            }
            if tokio::time::timeout(Duration::from_millis(60), closed.next())
                .await
                .is_ok()
            {
                break;
            }
            match rx.try_recv() {
                Ok(i) => next = Some(i),
                Err(TryRecvError::Empty) => {}
                Err(_) => break,
            }
        }
        let _ = session.close().await;
        Ok(())
    })
}

impl Portal {
    pub fn busy(&self) -> bool {
        self.pending.is_some()
    }
    pub fn sharing(&self) -> bool {
        self.screen.is_some()
    }
    pub fn stop(&mut self) {
        self.screen = None;
        self.preview = None;
        self.position = None;
        self.pending = None;
        self.stamp = None;
    }
    pub fn events(&mut self, ctx: &egui::Context) -> Vec<Key> {
        let mut messages = vec![];
        Link::drain(&mut self.keys, &mut messages);
        Link::drain(&mut self.screen, &mut messages);
        let mut keys = vec![];
        for msg in messages {
            match msg {
                Message::Key(k) => keys.push(k),
                Message::Info(t) => self.info = t,
                Message::Frame(p) => {
                    self.preview = Some(ctx.load_texture("wayland", p.pixels, Default::default()));
                    self.position = None;
                    self.stamp = Some(Instant::now());
                    self.info = "Selecciona el punto en la vista compartida.".into();
                }
            }
        }
        if self.screen.is_none() {
            self.stop();
        }
        keys
    }
    pub fn panel(&mut self, ui: &mut egui::Ui, enabled: bool, delay: u32) {
        if !active() {
            return;
        }
        if !enabled {
            self.stop()
        }
        let ctx = ui.ctx().clone();
        if let Some((action, time)) = self.pending {
            ctx.request_repaint_after(Duration::from_millis(100));
            ui.label(format!(
                "Vuelve al monitor compartido · {:.1} s",
                time.saturating_duration_since(Instant::now()).as_secs_f32()
            ));
            if ui.button("Cancelar").clicked() {
                self.pending = None;
            } else if Instant::now() >= time {
                if time.elapsed() < Duration::from_secs(1)
                    && self
                        .stamp
                        .is_some_and(|s| s.elapsed() < Duration::from_secs(45))
                {
                    if let Some(session) = &self.screen {
                        let _ = session.send.send(action);
                    }
                } else {
                    self.info = "Captura caducada. Actualiza la vista.".into();
                }
                self.pending = None;
                self.preview = None;
                self.position = None;
            }
            return;
        }
        if self.screen.is_some() && ui.button("Dejar de compartir pantalla").clicked() {
            self.stop();
            self.info.clear();
        }
        egui::CollapsingHeader::new("Wayland · permisos del escritorio")
            .show(ui, |ui| self.controls(ui, enabled, delay));
    }
    fn controls(&mut self, ui: &mut egui::Ui, enabled: bool, delay: u32) {
        let ctx = ui.ctx().clone();
        if self.keys.is_none() {
            if ui.button("Solicitar atajos globales").clicked() {
                self.keys = Some(Link::spawn(ctx.clone(), shortcuts));
            }
        } else if ui.button("Desactivar atajos").clicked() {
            self.keys = None;
            self.info.clear();
        }
        if enabled {
            ui.small("Comparte un monitor completo para mover el puntero, hacer clic o desplazar. No se filtran aplicaciones. Las imágenes de este panel no se envían al modelo.");
            if let Some(link) = &self.screen {
                if ui.button("Actualizar vista").clicked() {
                    let _ = link.send.send(Input::Snap);
                    self.preview = None;
                    self.position = None;
                }
            } else if ui.button("Autorizar pantalla y puntero").clicked() {
                self.info = "Selecciona un monitor en el portal.".into();
                self.screen = Some(Link::spawn(ctx.clone(), share));
            }
            if let Some(tex) = &self.preview {
                let size = tex.size_vec2();
                let scale = (ui.available_width() / size.x).min(300. / size.y);
                let r =
                    ui.add(egui::Image::new((tex.id(), size * scale)).sense(egui::Sense::click()));
                if let Some(p) = r.interact_pointer_pos().filter(|_| r.clicked()) {
                    let v = (p - r.rect.min) / r.rect.size();
                    self.position = Some((v.x as f64, v.y as f64));
                }
                if let Some((x, y)) = self.position {
                    ring(
                        ui,
                        r.rect.min + r.rect.size() * Vec2::new(x as f32, y as f32),
                    );
                    ui.horizontal_wrapped(|ui| {
                        for (label, op) in [
                            ("Señalar", Input::Move(x, y)),
                            ("Confirmar clic", Input::Click(x, y)),
                            ("Subir", Input::Scroll(x, y, -3)),
                            ("Bajar", Input::Scroll(x, y, 3)),
                        ] {
                            if ui.button(label).clicked() {
                                self.pending = Some((
                                    op,
                                    Instant::now() + Duration::from_secs(delay.max(3) as u64),
                                ));
                            }
                        }
                    });
                }
            }
        }
        if !self.info.is_empty() {
            ui.label(&self.info);
        }
    }
}
#[test]
fn logical_coordinates() {
    assert_eq!(coords(1., 0., 1920, 1080).unwrap(), (1919., 0.));
    assert!(coords(-0.2, 0., 10, 10).is_err());
    assert!(coords(0., 0., 0, 1).is_err());
}
