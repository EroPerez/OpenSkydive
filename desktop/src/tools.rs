use super::*;
use control::{Action, Pending};
use global_hotkey::hotkey::Code;
use std::time::{Duration, Instant};

#[derive(Default)]
pub struct Tools {
    #[cfg(target_os = "linux")]
    pub portal: crate::wayland::Portal,
    pub pilot: crate::pilot::Pilot,
    pub keys: Option<keys::Keys>,
    pub mic: Option<voice::Mic>,
    pub target: Option<control::Target>,
    pub exclude: String,
    pub enabled: bool,
    pub paused: bool,
    pub action: Option<Pending>,
    pub point: Option<Mark>,
    pub text: String,
    pub calls: usize,
    pub previous: String,
    pub instructions: String,
    pub delay: u32,
    pub last_escape: Option<Instant>,
    pub hold: bool,
    pub commands: bool,
    pub practice_tab: u8,
    pub dark: bool,
    pub recipient: String,
    pub subject: String,
    pub body: String,
    pub compact: bool,
    pub overlay: Option<(i32, i32, Instant)>,
    pub captured: Option<Instant>,
    pub checkpoint: usize,
    pub limit: usize,
    pub verify: bool,
    pub history: Vec<String>,
    pub awaiting_check: bool,
    pub goal: String,
    pub draft_path: String,
    pub result: String,
}
impl App {
    pub fn speak(&mut self, ctx: &egui::Context) {
        if let Some(mic) = self.tools.mic.take() {
            let (samples, rate) = mic.finish();
            let commands = self.tools.commands;
            self.run(ctx, move || {
                voice::decode(samples, rate, commands).map(Update::Voice)
            });
        } else if self.pending.is_none() && !self.tools.paused && self.tools.action.is_none() {
            match voice::Mic::start() {
                Ok(m) => {
                    self.tools.mic = Some(m);
                    self.status.clear();
                    self.practice = false;
                }
                Err(e) => self.status = e,
            }
        }
    }
    fn pause(&mut self) {
        #[cfg(target_os = "linux")]
        self.tools.portal.stop();
        if self.tools.pilot.running {
            self.tools.pilot.pause();
        }
        self.pending = None;
        self.tools.action = None;
        self.tools.mic = None;
        self.tools.hold = false;
        self.tools.paused = true;
        self.tools.overlay = None;
        self.status = "En pausa. Las acciones pendientes se descartaron.".into();
    }
    pub(crate) fn resume(&mut self) {
        if self.tools.pilot.running {
            self.tools.pilot.resume(self.tools.delay);
            self.tools.pilot.report = "Vuelve a la ventana original.".into();
        }
        self.tools.paused = false;
        self.status.clear();
    }
    fn focus(ctx: &egui::Context) {
        ctx.send_viewport_cmd(egui::ViewportCommand::Minimized(false));
        ctx.send_viewport_cmd(egui::ViewportCommand::Focus);
    }
    pub fn tick(&mut self, ctx: &egui::Context) {
        self.tools.pilot.poll(&mut self.tools.calls);
        if ctx.input(|i| i.key_pressed(egui::Key::Escape)) {
            if self
                .tools
                .last_escape
                .is_some_and(|t| t.elapsed() < Duration::from_millis(650))
            {
                self.reset_session()
            } else {
                self.pause();
                self.tools.last_escape = Some(Instant::now());
            }
        }
        let events = self
            .tools
            .keys
            .as_ref()
            .map(|k| k.events())
            .unwrap_or_default();
        #[cfg(target_os = "linux")]
        let events = events.into_iter().chain(self.tools.portal.events(ctx));
        for (code, down) in events {
            match (code, down) {
                (c, _) if self.tools.pilot.running && c != Code::KeyP => continue,
                #[cfg(target_os = "linux")]
                (c, _) if self.tools.portal.busy() && c != Code::KeyP => {
                    continue;
                }
                (Code::KeyJ, true) => Self::focus(ctx),
                (Code::KeyP, true) => {
                    if self.tools.paused {
                        self.resume()
                    } else {
                        self.pause()
                    }
                }
                (Code::Space, true) if self.tools.mic.is_none() => {
                    self.speak(ctx);
                    self.tools.hold = self.tools.mic.is_some();
                    Self::focus(ctx);
                }
                (Code::Space, false) if self.tools.hold => {
                    self.tools.hold = false;
                    if self.tools.mic.is_some() {
                        self.speak(ctx);
                    }
                }
                (Code::KeyK, true)
                    if self.pending.is_none() && !self.tools.paused && self.tools.mic.is_none() =>
                {
                    self.practice = false;
                    self.tools.action = None;
                    self.tools.target = None;
                    self.tools.awaiting_check = false;
                    self.preview = None;
                    self.tools.point = None;
                    let exclude = self.tools.exclude.clone();
                    self.run(ctx, move || {
                        if control::supported() {
                            control::grab(&exclude).map(|(t, p)| Update::Window(t, p))
                        } else {
                            picture::capture().map(Update::Image)
                        }
                    });
                }
                _ => {}
            }
        }
        if let Some((x, y, at)) = self.tools.overlay {
            if at.elapsed().as_secs() < 3 {
                let scale = ctx.pixels_per_point();
                let pos = egui::pos2(x as f32 / scale - 29., y as f32 / scale - 29.);
                ctx.show_viewport_immediate(
                    egui::ViewportId::from_hash_of("guide"),
                    egui::ViewportBuilder::default()
                        .with_title("OpenSkydive · Guía")
                        .with_active(false)
                        .with_always_on_top()
                        .with_decorations(false)
                        .with_transparent(true)
                        .with_mouse_passthrough(true)
                        .with_position(pos)
                        .with_inner_size([58., 58.]),
                    |ctx, _| {
                        let p = ctx.layer_painter(egui::LayerId::background());
                        let center = ctx.screen_rect().center();
                        p.circle_stroke(center, 20., (7., BG));
                        p.circle_stroke(center, 20., (4., BLUE));
                    },
                );
                ctx.request_repaint_after(Duration::from_millis(100));
            } else {
                self.tools.overlay = None;
            }
        }
        if let Some(mic) = &self.tools.mic {
            ctx.request_repaint_after(Duration::from_millis(150));
            if mic.started.elapsed().as_secs() >= 30 {
                self.tools.hold = false;
                self.speak(ctx);
            }
        }
        if let Some(p) = &self.tools.action {
            ctx.request_repaint_after(Duration::from_millis(100));
            if Instant::now() >= p.when {
                let p = self.tools.action.take().unwrap();
                let point = match &p.action {
                    Action::Point(x, y) => Some((*x, *y)),
                    _ => None,
                };
                let target = p.target.clone();
                let attempted = match &p.action {
                    Action::Click(x, y) => format!("Click at {x},{y}"),
                    Action::Point(_, _) => "Point".into(),
                    Action::Scroll(n) => format!("Scroll {n}"),
                    Action::Insert(_) => "Insert text".into(),
                };
                match control::perform(p, &self.tools.exclude) {
                    Ok(()) => {
                        if let Some((x, y)) = point {
                            self.tools.overlay = Some((x, y, Instant::now()));
                            self.status = "Punto señalado.".into();
                        } else if self.tools.verify {
                            let previous = self
                                .answer
                                .as_ref()
                                .map(|a| a.reply.as_str())
                                .unwrap_or_default();
                            self.tools.history.push(format!(
                                "{} / expected: {}",
                                attempted,
                                previous.chars().take(400).collect::<String>()
                            ));
                            let exclude = self.tools.exclude.clone();
                            self.run(ctx,move||{
 std::thread::sleep(Duration::from_millis(450));
 if !control::still_active(&target,&exclude){return Err("Acción enviada. Cambió la ventana y no se volvió a capturar.".into())}
 let (t,pic)=control::grab(&exclude)?;
 if t!=target{return Err("La ventana cambió durante la comprobación.".into())}
 Ok(Update::Checked(t,pic))
 });
                        } else {
                            self.status =
                                "Acción enviada. Comprueba el resultado y vuelve a capturar."
                                    .into();
                        }
                    }
                    Err(e) => self.status = e,
                }
                self.tools.target = None;
                self.tools.awaiting_check = false;
            }
        }
    }
    pub fn reset_session(&mut self) {
        let keys = self.tools.keys.take();
        let tools = Tools {
            keys,
            #[cfg(target_os = "linux")]
            portal: {
                self.tools.portal.stop();
                std::mem::take(&mut self.tools.portal)
            },
            exclude: self.tools.exclude.clone(),
            instructions: self.tools.instructions.clone(),
            delay: self.tools.delay,
            checkpoint: self.tools.checkpoint,
            limit: self.tools.checkpoint,
            commands: self.tools.commands,
            verify: self.tools.verify,
            ..Default::default()
        };
        *self = Self {
            tools,
            pinned: self.pinned,
            port: self.port,
            model: self.model.clone(),
            models: self.models.clone(),
            ..Default::default()
        };
    }
    pub fn toolbar(&mut self, ui: &mut egui::Ui) {
        if self.tools.pilot.running {
            if self.tools.paused {
                if ui.button("Reanudar").clicked() {
                    self.resume()
                }
            } else if ui.button("Pausa").clicked() {
                self.pause()
            }
            return;
        }
        let ctx = ui.ctx().clone();
        if let Some(p) = &self.tools.action {
            ui.colored_label(
                BLUE,
                format!(
                    "Vuelve a {} · {:.1} s",
                    p.target.name,
                    p.when
                        .saturating_duration_since(Instant::now())
                        .as_secs_f32()
                ),
            );
            if ui.button("Cancelar acción").clicked() {
                self.tools.action = None;
            }
            return;
        }
        ui.horizontal_wrapped(|ui| {
            let voice = match &self.tools.mic {
                Some(m) => format!("Detener · {} s", m.started.elapsed().as_secs()),
                None => "Dictar".into(),
            };
            if ui
                .add_enabled(
                    !self.tools.paused && self.pending.is_none(),
                    egui::Button::new(voice),
                )
                .on_hover_text("Pulsa para iniciar o terminar el dictado")
                .clicked()
            {
                self.speak(&ctx);
            }
            if ui
                .button(if self.tools.paused {
                    "Reanudar"
                } else {
                    "Pausa"
                })
                .clicked()
            {
                if self.tools.paused {
                    self.resume()
                } else {
                    self.pause()
                }
            }
            ui.checkbox(&mut self.tools.enabled, "Permitir control");
            ui.checkbox(&mut self.tools.compact, "Compacto");
        });
        egui::CollapsingHeader::new("Atajos, privacidad y aplicaciones")
            .show(ui, |ui| self.settings(ui));
    }
    fn settings(&mut self, ui: &mut egui::Ui) {
        if let Some(keys) = &mut self.tools.keys {
            let mut simple = keys.simple;
            if ui
                .add_enabled(
                    self.tools.mic.is_none(),
                    egui::Checkbox::new(&mut simple, "Dictar con Ctrl + Espacio"),
                )
                .changed()
            {
                if let Err(e) = keys.change_voice(simple) {
                    self.status = e;
                }
            }
            if !keys.simple {
                ui.label("Ctrl + Mayús + Espacio · mantener para dictar");
            }
            ui.label("Ctrl + Mayús + J · mostrar asistente\nCtrl + Mayús + K · capturar ventana activa\nCtrl + Mayús + P · pausa o reanudación");
            if !keys.conflicts.is_empty() {
                ui.label(format!("Atajos ocupados: {:?}", keys.conflicts));
            }
        } else {
            ui.label("Solicita los atajos al portal de Wayland si está disponible.");
        }
        ui.checkbox(
            &mut self.tools.commands,
            "Voz limitada a órdenes en español",
        );
        ui.small("Abre la calculadora, abre las notas, abre el editor, abre el correo, subir, bajar, señalar o hacer clic.");
        ui.label("Excluir de la captura activa por nombre o título");
        if ui
            .add(egui::TextEdit::singleline(&mut self.tools.exclude).hint_text("Banco, correo…"))
            .changed()
        {
            self.tools.target = None;
            self.tools.awaiting_check = false;
            self.preview = None;
            self.pending = None;
            self.answer = None;
        }
        ui.label("Instrucciones para el modelo");
        ui.text_edit_multiline(&mut self.tools.instructions);
        ui.add(egui::Slider::new(&mut self.tools.delay, 3..=10).text("Segundos para volver"));
        if ui
            .add(egui::Slider::new(&mut self.tools.checkpoint, 1..=25).text("Consultas por bloque"))
            .changed()
        {
            self.tools.limit = self.tools.calls + self.tools.checkpoint;
        }
        ui.label(format!("Consultas locales: {}", self.tools.calls));
        ui.checkbox(
            &mut self.tools.verify,
            "Recapturar para comparar tras cada acción",
        );
        if self.tools.enabled && !self.tools.paused {
            ui.horizontal_wrapped(|ui| {
                for (i, label) in [
                    "Calculadora",
                    "Notas",
                    "Editor",
                    "Apariencia",
                    "Hoja de cálculo",
                    "Presentaciones",
                    "Correo",
                ]
                .iter()
                .enumerate()
                {
                    if ui.button(*label).clicked() {
                        if let Err(e) = launch(i) {
                            self.status = e;
                        }
                    }
                }
            });
        }
    }
    pub fn command(&mut self, ui: &mut egui::Ui) {
        if !self.tools.enabled || self.tools.paused || self.pending.is_some() {
            return;
        }
        let text = self.question.trim().to_lowercase();
        let dest = match text.as_str() {
            "abre la calculadora" => Some(0),
            "abre las notas" => Some(1),
            "abre el editor" => Some(2),
            "abre el correo" => Some(6),
            _ => None,
        };
        if matches!(text.as_str(), "subir" | "bajar" | "hacer clic" | "señalar") {
            ui.label(
                "Confirma la acción en el panel de la ventana capturada con Ctrl + Mayús + K.",
            );
        }
        if let Some(i) = dest {
            if ui.button(format!("Confirmar · {text}")).clicked() {
                self.status = launch(i).err().unwrap_or_default();
                self.question.clear();
            }
        }
    }
    pub fn practice_panel(&mut self, ui: &mut egui::Ui) {
        ui.horizontal_wrapped(|ui| {
            for (id, name) in ["Gráfico", "Apariencia", "Correo"].iter().enumerate() {
                ui.selectable_value(&mut self.tools.practice_tab, id as u8, *name);
            }
        });
        card().show(ui, |ui| match self.tools.practice_tab {
            0 => self.chart(ui),
            1 => {
                ui.heading("Apariencia");
                ui.label("Activa el modo oscuro en la vista de ejemplo.");
                ui.checkbox(&mut self.tools.dark, "Modo oscuro");
                let (bg, fg) = if self.tools.dark {
                    (BG, INK)
                } else {
                    (INK, BG)
                };
                egui::Frame::new()
                    .fill(bg)
                    .inner_margin(20)
                    .corner_radius(10)
                    .show(ui, |ui| {
                        ui.colored_label(
                            fg,
                            if self.tools.dark {
                                "Modo oscuro activado"
                            } else {
                                "Vista previa · Modo claro"
                            },
                        );
                    });
            }
            _ => {
                ui.heading("Borrador de correo");
                ui.label("Prepara un mensaje. Nada se envía.");
                ui.add(
                    egui::TextEdit::singleline(&mut self.tools.draft_path)
                        .hint_text("Ruta local para guardar el archivo .eml"),
                );
                if ui.button("Guardar borrador local").clicked() {
                    self.tools.result = save_mail(&self.tools)
                        .err()
                        .unwrap_or_else(|| "Borrador guardado.".into());
                }
                if !self.tools.result.is_empty() {
                    ui.label(&self.tools.result);
                }
                for (label, text) in [
                    ("Para", &mut self.tools.recipient),
                    ("Asunto", &mut self.tools.subject),
                ] {
                    ui.label(label);
                    ui.text_edit_singleline(text);
                }
                ui.label("Mensaje");
                ui.text_edit_multiline(&mut self.tools.body);
                if ui.button("Copiar borrador").clicked() {
                    ui.ctx().copy_text(format!(
                        "Para: {}\nAsunto: {}\n\n{}",
                        self.tools.recipient, self.tools.subject, self.tools.body
                    ));
                }
            }
        });
    }
    pub fn actions(&mut self, ui: &mut egui::Ui) {
        let Some(t) = self.tools.target.clone() else {
            return;
        };
        ui.label(format!("Ventana · {}", t.name));
        if self
            .tools
            .captured
            .is_none_or(|t| t.elapsed().as_secs() > 90)
        {
            ui.label("Captura caducada. Usa Ctrl + Mayús + K.");
            return;
        }
        if !self.tools.enabled {
            return;
        }
        if let Some(a) = self.answer.as_ref() {
            ui.colored_label(BLUE, &a.reply);
            if let Some(action) = a.action {
                ui.label(format!("Propuesta · {}", action.label()));
            }
        }
        if self.tools.verify && !self.tools.goal.is_empty() {
            ui.label(format!(
                "Pasos ejecutados: {} / 12",
                self.tools.history.len()
            ));
            if self.tools.history.len() >= 12 {
                ui.label("Límite alcanzado. Envía una nueva consulta para continuar.");
                return;
            }
            if self.tools.awaiting_check && self.tools.calls < self.tools.limit {
                if ui
                    .button("Verificar y proponer el siguiente paso")
                    .clicked()
                {
                    let prompt = format!(
                        "Verification request. Goal: {}. History: {}. Verify the last expected change in this new image. If verified, give the next step or done. Preferences: {}",
                        self.tools.goal,
                        self.tools.history.join("; "),
                        self.tools.instructions
                    );
                    let photo = self.preview.as_ref().map(|p| p.1.clone());
                    let model = self.model.clone();
                    let port = self.port;
                    self.tools.calls += 1;
                    self.tools.awaiting_check = false;
                    self.run(ui.ctx(), move || {
                        assistant::ask(port, model, prompt, photo)
                            .and_then(assistant::checked)
                            .map(Update::Guide)
                    });
                    return;
                }
            }
        }
        ui.label("Marca un punto en la vista previa. Elige una acción y vuelve a esa ventana. Ctrl + Mayús + P cancela.");
        let mut next = None;
        ui.horizontal_wrapped(|ui| {
            if let Some(mark) = self
                .tools
                .point
                .as_ref()
                .or_else(|| self.answer.as_ref().and_then(|a| a.mark.as_ref()))
            {
                let (x, y) = t.point(mark);
                if ui.button("Señalar").clicked() {
                    next = Some(Action::Point(x, y))
                }
                if ui.button("Confirmar clic").clicked() {
                    next = Some(Action::Click(x, y))
                }
            }
            if ui.button("Subir").clicked() {
                next = Some(Action::Scroll(-4))
            }
            if ui.button("Bajar").clicked() {
                next = Some(Action::Scroll(4))
            }
        });
        ui.horizontal_wrapped(|ui| {
            ui.add(
                egui::TextEdit::singleline(&mut self.tools.text).hint_text("Texto para insertar"),
            );
            if ui.button("Confirmar inserción").clicked() {
                next = Some(Action::Insert(self.tools.text.clone()))
            }
        });
        if let Some(action) = next {
            self.tools.action = Some(Pending {
                action,
                target: t,
                when: Instant::now() + Duration::from_secs(self.tools.delay.max(3) as u64),
            });
            ui.scroll_to_cursor(Some(egui::Align::Max));
        }
    }
}

fn launch(index: usize) -> Result<(), String> {
    #[cfg(target_os = "linux")]
    let commands: &[&[&str]] = &[
        &["deepin-calculator", "gnome-calculator", "kcalc"],
        &["deepin-voice-note", "gnote"],
        &["deepin-editor", "gedit", "kate"],
        &[
            "dde-control-center",
            "gnome-control-center",
            "systemsettings",
        ],
        &["localc"],
        &["loimpress"],
        &["thunderbird", "evolution"],
    ];
    #[cfg(target_os = "windows")]
    let commands: &[&[&str]] = &[
        &["calc.exe"],
        &["notepad.exe"],
        &["notepad.exe"],
        &["explorer.exe ms-settings:personalization"],
        &["excel.exe"],
        &["powerpnt.exe"],
        &["outlook.exe"],
    ];
    #[cfg(target_os = "macos")]
    let commands: &[&[&str]] = &[
        &["/usr/bin/open -a Calculator"],
        &["/usr/bin/open -a Notes"],
        &["/usr/bin/open -a TextEdit"],
        &["/usr/bin/open x-apple.systempreferences:com.apple.Appearance-Settings.extension"],
        &["/usr/bin/open -a Numbers"],
        &["/usr/bin/open -a Keynote"],
        &["/usr/bin/open -a Mail"],
    ];
    for command in commands[index] {
        let mut words = command.split_whitespace();
        if std::process::Command::new(words.next().unwrap())
            .args(words)
            .spawn()
            .is_ok()
        {
            return Ok(());
        }
    }
    Err("No se encontró la aplicación en este equipo.".into())
}

fn save_mail(t: &Tools) -> Result<(), String> {
    use base64::{Engine, engine::general_purpose::STANDARD};
    use std::io::Write;
    let path = std::path::Path::new(t.draft_path.trim());
    if !path.is_absolute()
        || path.extension().and_then(|s| s.to_str()) != Some("eml")
        || t.draft_path.starts_with(r"\\")
    {
        return Err("Indica una ruta absoluta local con extensión .eml.".into());
    }
    if t.recipient
        .chars()
        .chain(t.subject.chars())
        .any(char::is_control)
    {
        return Err("Revisa los datos del correo.".into());
    }
    let mut opts = std::fs::OpenOptions::new();
    opts.create_new(true).write(true);
    #[cfg(unix)]
    {
        use std::os::unix::fs::OpenOptionsExt;
        opts.mode(0o600);
    }
    let mut file = opts.open(path).map_err(|e| e.to_string())?;
    let body = STANDARD.encode(t.body.as_bytes());
    let lines = body
        .as_bytes()
        .chunks(76)
        .map(|p| std::str::from_utf8(p).unwrap())
        .collect::<Vec<_>>()
        .join("\r\n");
    write!(file,"X-Unsent: 1\r\nTo: {}\r\nSubject: =?UTF-8?B?{}?=\r\nMIME-Version: 1.0\r\nContent-Type: text/plain; charset=UTF-8\r\nContent-Transfer-Encoding: base64\r\n\r\n{}\r\n",t.recipient,STANDARD.encode(t.subject.as_bytes()),lines).map_err(|e|e.to_string())
}

#[cfg(test)]
mod tests {
    use super::*;
    #[test]
    fn pause_discards_actions_and_session_clears_text() {
        let mut a = App::default();
        a.question = "mensaje".into();
        a.tools.enabled = true;
        a.tools.previous = "anterior".into();
        a.tools.body = "privado".into();
        a.pause();
        assert!(a.tools.paused);
        a.resume();
        assert!(!a.tools.paused);
        a.reset_session();
        assert!(
            !a.tools.enabled
                && a.tools.body.is_empty()
                && a.tools.previous.is_empty()
                && a.question.is_empty()
        );
    }
    #[test]
    fn draft_stays_local() {
        let path = std::env::temp_dir().join(format!(
            "openskydive-test-{}-{}.eml",
            std::process::id(),
            std::time::SystemTime::now()
                .duration_since(std::time::UNIX_EPOCH)
                .unwrap()
                .as_nanos()
        ));
        let mut t = Tools {
            draft_path: path.to_string_lossy().into(),
            subject: "asunto\nextra".into(),
            body: "hola".into(),
            ..Default::default()
        };
        assert!(save_mail(&t).is_err());
        t.subject = "hola".into();
        save_mail(&t).unwrap();
        assert!(save_mail(&t).is_err());
        let raw = std::fs::read_to_string(&path).unwrap();
        std::fs::remove_file(path).unwrap();
        assert!(raw.contains("X-Unsent: 1") && raw.contains("aG9sYQ=="));
    }
}
