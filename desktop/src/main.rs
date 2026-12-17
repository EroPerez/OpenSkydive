#![cfg_attr(target_os = "windows", windows_subsystem = "windows")]
mod assistant;
mod control;
mod keys;
mod picture;
mod pilot;
mod tools;
mod voice;
#[cfg(target_os = "linux")]
mod wayland;
use assistant::{Answer, Mark};
use eframe::egui::{self, Color32, RichText, Vec2};
use std::sync::mpsc::{self, Receiver};

enum Update {
    Window(control::Target, picture::Picture),
    Checked(control::Target, picture::Picture),
    Voice(String),
    Models(Vec<String>),
    Image(picture::Picture),
    Guide(Answer),
}
type Task = Result<Update, String>;
struct App {
    tools: tools::Tools,
    port: u16,
    models: Vec<String>,
    model: String,
    question: String,
    status: String,
    preview: Option<(egui::TextureHandle, Vec<u8>)>,
    answer: Option<Answer>,
    pending: Option<Receiver<Task>>,
    practice: bool,
    bars: bool,
    right: bool,
    pinned: bool,
}
impl Default for App {
    fn default() -> Self {
        Self {
            tools: tools::Tools {
                delay: 4,
                checkpoint: 10,
                limit: 10,
                ..Default::default()
            },
            port: std::env::var("OPENSKYDIVE_PORT")
                .ok()
                .and_then(|s| s.parse().ok())
                .filter(|p| *p > 0)
                .unwrap_or(11434),
            models: vec![],
            model: std::env::var("OPENSKYDIVE_MODEL").unwrap_or_default(),
            question: String::new(),
            status: String::new(),
            preview: None,
            answer: None,
            pending: None,
            practice: false,
            bars: false,
            right: false,
            pinned: false,
        }
    }
}

const BLUE: Color32 = Color32::from_rgb(90, 224, 202);
const BG: Color32 = Color32::from_rgb(14, 20, 32);
const SURFACE: Color32 = Color32::from_rgb(24, 34, 51);
const LINE: Color32 = Color32::from_rgb(51, 67, 88);
const MUTED: Color32 = Color32::from_rgb(171, 188, 211);
const INK: Color32 = Color32::from_rgb(241, 246, 255);

fn card() -> egui::Frame {
    egui::Frame::new()
        .fill(SURFACE)
        .stroke((1., LINE))
        .corner_radius(16)
        .inner_margin(16)
}

fn canopy(p: &egui::Painter, c: egui::Pos2, r: f32) {
    let point = |x, y| c + Vec2::new(x, y) * r;
    for (i, col) in [BLUE, Color32::from_rgb(214, 255, 248), BLUE]
        .iter()
        .enumerate()
    {
        let left = i as f32 * 2. / 3. - 1.;
        let right = left + 2. / 3.;
        let mut pts = vec![];
        for j in 0..=20 {
            let x = left + (right - left) * j as f32 / 20.;
            pts.push(point(x, -(1. - x * x).max(0.).sqrt()));
        }
        pts.push(point(right, 0.));
        pts.push(point(left, 0.));
        p.add(egui::Shape::convex_polygon(pts, *col, egui::Stroke::NONE));
        if i > 0 {
            let x = left;
            p.line_segment([point(x, 0.), point(x, -(1. - x * x).sqrt())], (1., BG));
        }
    }
    for x in [-1., -0.33, 0.33, 1.] {
        p.line_segment([point(x, 0.08), point(0., 0.88)], (1.3, BLUE));
    }
    p.circle_filled(point(0., 0.91), r * 0.12, INK);
}

fn landscape(ui: &egui::Ui) {
    let rect = ui.available_rect_before_wrap();
    if rect.width() < 450. {
        return;
    }
    let origin = rect.right_top() + Vec2::new(-70., 43.);
    let p = ui.painter();
    for (x, y, r) in [
        (-73., -23., 1.),
        (-55., -8., 1.6),
        (47., -28., 1.3),
        (58., 3., 1.),
        (-88., 7., 1.2),
        (32., -34., 1.),
    ] {
        p.circle_filled(origin + Vec2::new(x, y), r, MUTED);
    }
    for (x, y, w, h, col) in [
        (-40., 44., 54., 32., 0x304c67),
        (21., 44., 50., 43., 0x396080),
        (-4., 44., 52., 25., 0x26767c),
        (43., 44., 30., 18., 0x319c99),
    ] {
        let q = origin + Vec2::new(x, y);
        p.add(egui::Shape::convex_polygon(
            vec![
                q - Vec2::new(w, 0.),
                q - Vec2::new(0., h),
                q + Vec2::new(w, 0.),
            ],
            Color32::from_rgb((col >> 16) as u8, (col >> 8) as u8, col as u8),
            egui::Stroke::NONE,
        ));
    }
    canopy(p, origin + Vec2::new(-9., -13.), 21.);
}

fn tab(ui: &mut egui::Ui, name: &str, active: bool) -> bool {
    let response = ui.add(
        egui::Button::new(RichText::new(name).color(if active { BLUE } else { MUTED }))
            .frame(false),
    );
    if active || response.hovered() {
        let r = response.rect;
        ui.painter().line_segment(
            [r.left_bottom(), r.right_bottom()],
            (2., if active { BLUE } else { MUTED }),
        );
    }
    response.clicked()
}

fn ring(ui: &egui::Ui, position: egui::Pos2) {
    let painter = ui.painter();
    painter.circle_stroke(position, 17., (7., Color32::WHITE));
    painter.circle_stroke(position, 17., (4., Color32::from_rgb(229, 52, 89)));
}
impl App {
    fn run(&mut self, ctx: &egui::Context, job: impl FnOnce() -> Task + Send + 'static) {
        let (tx, rx) = mpsc::channel();
        self.pending = Some(rx);
        self.answer = None;
        self.status.clear();
        let ctx = ctx.clone();
        std::thread::spawn(move || {
            let _ = tx.send(job());
            ctx.request_repaint();
        });
    }
    fn poll(&mut self, ctx: &egui::Context) {
        let Some(rx) = &self.pending else { return };
        let result = match rx.try_recv() {
            Ok(r) => r,
            Err(mpsc::TryRecvError::Empty) => return,
            Err(_) => Err("La tarea se interrumpió.".into()),
        };
        self.pending = None;
        let result = match result {
            Ok(Update::Checked(t, p)) => {
                self.tools.awaiting_check = self
                    .preview
                    .as_ref()
                    .is_some_and(|(_, data)| *data != p.jpeg);
                self.status = if self
                    .preview
                    .as_ref()
                    .is_some_and(|(_, data)| *data == p.jpeg)
                {
                    "No se detectó cambio visual. Revisa antes de repetir."
                } else {
                    "Cambio visual detectado. Comprueba el resultado."
                }
                .into();
                self.tools.point = None;
                Ok(Update::Window(t, p))
            }
            other => other,
        };
        match result {
            Ok(Update::Checked(..)) => unreachable!(),
            Ok(Update::Voice(text)) => {
                if self.tools.commands {
                    self.question.clear();
                }
                if !self.question.is_empty() {
                    self.question.push(' ');
                }
                self.question.push_str(&text);
                self.question = self.question.chars().take(4000).collect();
            }
            Ok(Update::Window(t, p)) => {
                self.tools.target = Some(t);
                self.tools.captured = Some(std::time::Instant::now());
                self.preview = Some((
                    ctx.load_texture("window", p.pixels, Default::default()),
                    p.jpeg,
                ));
                ctx.send_viewport_cmd(egui::ViewportCommand::Minimized(false));
                ctx.send_viewport_cmd(egui::ViewportCommand::Focus);
            }
            Ok(Update::Image(p)) => {
                self.preview = Some((
                    ctx.load_texture("preview", p.pixels, Default::default()),
                    p.jpeg,
                ))
            }
            Ok(Update::Models(list)) => {
                self.model = list[0].clone();
                self.models = list;
                self.status = format!("Se detectaron {} modelos.", self.models.len());
            }
            Ok(Update::Guide(a)) => {
                self.tools.text = a.draft.clone().unwrap_or_default();
                self.answer = Some(a)
            }
            Err(e) => self.status = e,
        }
    }
    fn load(
        &mut self,
        ctx: &egui::Context,
        f: impl FnOnce() -> Result<picture::Picture, String> + Send + 'static,
    ) {
        self.tools.target = None;
        self.tools.point = None;
        self.preview = None;
        self.run(ctx, move || f().map(Update::Image));
    }
    fn chart(&mut self, ui: &mut egui::Ui) {
        ui.heading("Práctica local · Ventas trimestrales");
        ui.label(if !self.bars {
            "1 / 2   Cambia el gráfico a barras."
        } else if !self.right {
            "2 / 2   Mueve la leyenda a la derecha."
        } else {
            "¡Hecho! El gráfico conserva los dos cambios."
        });
        ui.add_space(10.);
        ui.horizontal_wrapped(|ui| {
            let b = ui.selectable_label(self.bars, "Barras");
            if b.clicked() {
                self.bars = true;
            }
            let l = ui.selectable_label(self.right, "Leyenda derecha");
            if self.bars && l.clicked() {
                self.right = true;
            }
            if ui.button("Reiniciar").clicked() {
                self.bars = false;
                self.right = false;
            }
            if !self.bars {
                ui.painter().rect_stroke(
                    b.rect.expand(2.),
                    8.,
                    (2., BLUE),
                    egui::StrokeKind::Outside,
                );
            } else if !self.right {
                ui.painter().rect_stroke(
                    l.rect.expand(2.),
                    8.,
                    (2., BLUE),
                    egui::StrokeKind::Outside,
                );
            }
        });
        let (r, _) =
            ui.allocate_exact_size(Vec2::new(ui.available_width(), 205.), egui::Sense::hover());
        let p = ui.painter();
        let mut points = vec![];
        for (i, h) in [54., 90., 64., 120.].into_iter().enumerate() {
            let x = r.left() + (i as f32 + 0.5) * (r.width() - 82.) / 4.;
            let y = r.bottom() - 30.;
            points.push(egui::pos2(x, y - h));
            if self.bars {
                p.rect_filled(
                    egui::Rect::from_center_size(egui::pos2(x, y - h / 2.), Vec2::new(26., h)),
                    4.,
                    BLUE,
                );
            }
            p.text(
                egui::pos2(x, y + 12.),
                egui::Align2::CENTER_CENTER,
                format!("T{}", i + 1),
                egui::FontId::proportional(14.),
                ui.visuals().text_color(),
            );
        }
        if !self.bars {
            p.add(egui::Shape::line(points, (4., BLUE)));
        }
        p.text(
            if self.right {
                r.right_center()
            } else {
                r.center_top() + Vec2::new(25., 14.)
            },
            egui::Align2::RIGHT_CENTER,
            "Ventas",
            egui::FontId::proportional(16.),
            BLUE,
        );
    }
    fn controls(&mut self, ui: &mut egui::Ui) {
        let ctx = ui.ctx().clone();

        if !self.tools.compact || self.preview.is_some() {
            card().show(ui, |ui| {
                ui.set_width(ui.available_width());
                if self.preview.is_none() {
                    landscape(ui);
                }
                ui.heading("Contexto visual");
                ui.label(
                    RichText::new("Arrastra una imagen o añade una captura.")
                        .size(14.)
                        .color(MUTED),
                );
                ui.horizontal_wrapped(|ui| {
                    if ui.button("Capturar").clicked() {
                        self.load(&ctx, picture::capture);
                    }
                    if ui.button("Pegar imagen").clicked() {
                        self.load(&ctx, picture::paste);
                    }
                    if self.preview.is_some() && ui.button("Quitar imagen").clicked() {
                        self.tools.target = None;
                        self.tools.point = None;
                        self.preview = None;
                        self.answer = None;
                    }
                });
                if let Some((texture, _)) = &self.preview {
                    let size = texture.size_vec2();
                    let scale = (ui.available_width() / size.x).min(310. / size.y).min(1.);
                    let resp = ui.add(
                        egui::Image::new((texture.id(), size * scale)).sense(egui::Sense::click()),
                    );
                    let r = resp.rect;
                    if self.tools.target.is_some() && self.tools.enabled && resp.clicked() {
                        if let Some(q) = resp.interact_pointer_pos() {
                            self.tools.point = Some(Mark {
                                x: (q.x - r.left()) / r.width() * 1000.,
                                y: (q.y - r.top()) / r.height() * 1000.,
                            });
                        }
                    }
                    if let Some(Mark { x, y }) = self
                        .tools
                        .point
                        .as_ref()
                        .or_else(|| self.answer.as_ref().and_then(|a| a.mark.as_ref()))
                    {
                        ring(
                            ui,
                            r.min + Vec2::new(r.width() * x / 1000., r.height() * y / 1000.),
                        );
                    }
                }
            });
        }
        self.actions(ui);
        if !self.tools.compact || self.model.is_empty() {
            ui.add_space(4.);
            ui.horizontal_wrapped(|ui| {
                ui.heading("Modelo local");
                ui.label(
                    RichText::new(format!("127.0.0.1:{}", self.port))
                        .monospace()
                        .size(13.)
                        .color(MUTED),
                );
            });
            egui::CollapsingHeader::new("Configurar servidor").show(ui, |ui| {
                ui.horizontal_wrapped(|ui| {
                    if ui
                        .add(
                            egui::DragValue::new(&mut self.port)
                                .range(1..=65535)
                                .prefix("Puerto "),
                        )
                        .changed()
                    {
                        self.model.clear();
                        self.models.clear();
                    }
                });
                ui.small("Ollama 11434    ·    LM Studio 1234    ·    llama.cpp 8080");
            });
            ui.horizontal(|ui| {
                let width = (ui.available_width() - 108.).max(90.);
                ui.add(
                    egui::TextEdit::singleline(&mut self.model)
                        .hint_text(RichText::new("Nombre del modelo").color(MUTED))
                        .margin(egui::Margin::symmetric(10, 9))
                        .desired_width(width - 20.),
                );
                if ui
                    .button("Detectar")
                    .on_hover_text("Buscar modelos en el servidor local")
                    .clicked()
                {
                    let port = self.port;
                    self.run(&ctx, move || assistant::models(port).map(Update::Models));
                }
            });
            if !self.models.is_empty() {
                egui::ComboBox::from_id_salt("models")
                    .selected_text(&self.model)
                    .show_ui(ui, |ui| {
                        for id in &self.models {
                            ui.selectable_value(&mut self.model, id.clone(), id);
                        }
                    });
            }
        }
        self.command(ui);
        if self.tools.calls >= self.tools.limit {
            ui.label(format!("Has realizado {} consultas.", self.tools.calls));
            if ui
                .button(format!("Permitir otras {}", self.tools.checkpoint))
                .clicked()
            {
                self.tools.limit += self.tools.checkpoint;
            }
            return;
        }
        ui.add_space(6.);
        card().show(ui, |ui| {
            ui.set_width(ui.available_width());
            ui.heading("Tu pregunta");
            let edit = ui.add(
                egui::TextEdit::multiline(&mut self.question)
                    .frame(false)
                    .hint_text(RichText::new("¿Qué quieres hacer en esta pantalla?").color(MUTED))
                    .desired_width(f32::INFINITY)
                    .desired_rows(3)
                    .char_limit(4000),
            );
            let shortcut = ui.is_enabled()
                && edit.has_focus()
                && ui.input(|i| i.modifiers.command && i.key_pressed(egui::Key::Enter));
            ui.separator();
            ui.horizontal_wrapped(|ui| {
                ui.label(
                    RichText::new(if self.preview.is_some() {
                        "Imagen adjunta"
                    } else {
                        "Solo texto"
                    })
                    .size(14.)
                    .color(MUTED),
                );
                ui.with_layout(egui::Layout::right_to_left(egui::Align::Center), |ui| {
                    if ui
                        .add(
                            egui::Button::new(RichText::new("Enviar").strong().color(BG))
                                .fill(BLUE)
                                .stroke(egui::Stroke::NONE)
                                .corner_radius(10)
                                .min_size(Vec2::new(110., 38.)),
                        )
                        .on_hover_text("Ctrl / Cmd + Enter")
                        .clicked()
                        || shortcut
                    {
                        if [&self.model, &self.question]
                            .iter()
                            .any(|s| s.trim().is_empty())
                        {
                            self.status = "Completa el modelo y la pregunta.".into();
                        } else {
                            self.tools.point = None;
                            self.tools.calls += 1;
                            let mut prompt = self.question.clone();
                            if !self.tools.previous.is_empty() {
                                prompt = format!(
                                    "Previous request: {}. Correction: {}",
                                    self.tools.previous, prompt
                                );
                            }
                            self.tools.previous = self.question.clone();
                            self.tools.goal = prompt.clone();
                            self.tools.history.clear();
                            self.tools.awaiting_check = false;
                            if self.tools.enabled && self.tools.target.is_some() {
                                prompt = format!("Supervised desktop task. {prompt}");
                            }
                            if !self.tools.instructions.is_empty() {
                                prompt = format!("{}\n{}", self.tools.instructions, prompt);
                            }
                            let (port, model, q, photo) = (
                                self.port,
                                self.model.clone(),
                                prompt,
                                self.preview.as_ref().map(|p| p.1.clone()),
                            );
                            self.run(&ctx, move || {
                                assistant::ask(port, model, q, photo).map(Update::Guide)
                            });
                        }
                    }
                });
            });
        });
        ui.vertical_centered(|ui| {
            ui.label(
                RichText::new("Las consultas se envían únicamente al servidor local.")
                    .size(13.)
                    .color(MUTED),
            );
        });
    }
    fn panel(&mut self, ui: &mut egui::Ui) {
        let ctx = ui.ctx().clone();
        ui.horizontal_wrapped(|ui| {
            let (logo, _) = ui.allocate_exact_size(Vec2::splat(32.), egui::Sense::hover());
            canopy(ui.painter(), logo.center(), 15.);
            let compact = ui.available_width() < 340.;
            ui.heading(
                RichText::new("OpenSkydive")
                    .strong()
                    .size(if compact { 19. } else { 24. }),
            );
            let gap = ui.available_size_before_wrap().x - 176.;
            if gap > 0. {
                ui.add_space(gap);
            }
            if ui
                .checkbox(&mut self.pinned, "Fijar")
                .on_hover_text("Siempre visible")
                .changed()
            {
                ctx.send_viewport_cmd(egui::ViewportCommand::WindowLevel(if self.pinned {
                    egui::WindowLevel::AlwaysOnTop
                } else {
                    egui::WindowLevel::Normal
                }));
            }
            if ui
                .button("Nueva sesión")
                .on_hover_text("Limpiar consulta y captura")
                .clicked()
            {
                self.reset_session();
            }
        });
        ui.horizontal_wrapped(|ui| {
            if tab(ui, "Asistente", !self.practice) {
                self.practice = false;
            }
            if tab(ui, "Práctica sin conexión", self.practice) {
                self.practice = true;
            }
        });
        ui.add_space(10.);
        self.toolbar(ui);
        #[cfg(target_os = "linux")]
        if self.tools.action.is_none() {
            if !self.tools.pilot.running && !self.tools.paused {
                self.tools
                    .portal
                    .panel(ui, self.tools.enabled, self.tools.delay);
                if self.tools.portal.busy() {
                    return;
                }
            }
            if !self.tools.portal.sharing() {
                self.auto_panel(ui);
            }
            if self.tools.pilot.running {
                return;
            }
        }
        #[cfg(not(target_os = "linux"))]
        if self.tools.action.is_none() {
            self.auto_panel(ui);
            if self.tools.pilot.running {
                return;
            }
        }
        if self.tools.action.is_some() {
            return;
        }
        if self.tools.paused {
            ui.label("En pausa · Reanuda para continuar.");
            return;
        }
        if self.practice {
            self.practice_panel(ui);
            return;
        }
        if self.pending.is_none() && self.tools.mic.is_none() {
            if let Some(path) =
                ctx.input(|i| i.raw.dropped_files.first().and_then(|f| f.path.clone()))
            {
                self.load(&ctx, move || picture::open(&path));
            }
        }
        ui.add_enabled_ui(self.pending.is_none() && self.tools.mic.is_none(), |ui| {
            self.controls(ui)
        });
        if self.pending.is_some() {
            ui.horizontal(|ui| {
                ui.spinner();
                ui.label("Procesando…");
            });
        }
        if !self.status.is_empty() {
            ui.colored_label(
                if self.status.starts_with("Se detectaron") {
                    BLUE
                } else {
                    ui.visuals().error_fg_color
                },
                &self.status,
            );
        }
        if let Some(a) = self.answer.as_mut() {
            ui.separator();
            if !self.tools.enabled
                || self.tools.target.is_none()
                || self
                    .tools
                    .captured
                    .is_none_or(|t| t.elapsed().as_secs() > 90)
            {
                ui.heading("Siguiente paso");
                ui.label(&a.reply);
            }
            if let Some(t) = &mut a.draft {
                ui.label("Borrador editable");
                ui.text_edit_multiline(t);
                if ui.button("Editar como correo").clicked() {
                    self.tools.body = t.clone();
                    self.tools.practice_tab = 2;
                    self.practice = true;
                }
                if ui.button("Copiar borrador").clicked() {
                    ctx.copy_text(t.clone());
                }
            }
        }
    }
}
impl eframe::App for App {
    fn clear_color(&self, _: &egui::Visuals) -> [f32; 4] {
        [0.; 4]
    }
    fn update(&mut self, ctx: &egui::Context, _: &mut eframe::Frame) {
        self.tick(ctx);
        self.poll(ctx);
        if std::env::args_os().nth(1).as_deref() == Some(std::ffi::OsStr::new("--screenshot")) {
            if let Some(path) = std::env::args_os().nth(2) {
                ctx.request_repaint();
                if ctx.cumulative_pass_nr() == 120 {
                    ctx.send_viewport_cmd(egui::ViewportCommand::Screenshot(Default::default()));
                }
                if let Some(pic) = ctx.input(|i| {
                    i.events.iter().find_map(|e| match e {
                        egui::Event::Screenshot { image, .. } => Some(image.clone()),
                        _ => None,
                    })
                }) {
                    let bytes: Vec<u8> = pic.pixels.iter().flat_map(|p| p.to_array()).collect();
                    image::save_buffer_with_format(
                        path,
                        &bytes,
                        pic.width() as u32,
                        pic.height() as u32,
                        image::ColorType::Rgba8,
                        image::ImageFormat::Png,
                    )
                    .expect("PNG");
                    ctx.send_viewport_cmd(egui::ViewportCommand::Close);
                }
            }
        }
        egui::CentralPanel::default()
            .frame(egui::Frame::central_panel(&ctx.style()).inner_margin(20))
            .show(ctx, |ui| {
                ui.spacing_mut().item_spacing = Vec2::new(8., 9.);
                ui.spacing_mut().button_padding = Vec2::new(9., 6.);
                egui::ScrollArea::vertical().show(ui, |ui| self.panel(ui));
            });
    }
}
fn main() -> eframe::Result {
    let options = eframe::NativeOptions {
        viewport: egui::ViewportBuilder::default()
            .with_inner_size([550., 740.])
            .with_min_inner_size([365., 360.]),
        ..Default::default()
    };
    eframe::run_native(
        "OpenSkydive",
        options,
        Box::new(|cc| {
            cc.egui_ctx.set_theme(egui::Theme::Dark);
            cc.egui_ctx.style_mut(|s| {
                s.visuals.panel_fill = BG;
                s.visuals.window_fill = SURFACE;
                s.visuals.extreme_bg_color = SURFACE;
                s.visuals.override_text_color = Some(INK);

                for w in [
                    &mut s.visuals.widgets.inactive,
                    &mut s.visuals.widgets.hovered,
                    &mut s.visuals.widgets.active,
                ] {
                    w.corner_radius = egui::CornerRadius::same(9);
                    w.bg_stroke = egui::Stroke::new(1_f32, LINE);
                    w.weak_bg_fill = LINE;
                    w.fg_stroke.color = INK;
                }
                s.visuals.widgets.hovered.weak_bg_fill = Color32::from_rgb(64, 91, 117);
                s.visuals.widgets.hovered.bg_stroke = egui::Stroke::new(1_f32, BLUE);
                s.visuals.widgets.noninteractive.bg_stroke = egui::Stroke::new(1_f32, LINE);

                for (style, font) in &mut s.text_styles {
                    font.size = match style {
                        egui::TextStyle::Small => 13.,
                        egui::TextStyle::Heading => 18.,
                        _ => 16.,
                    };
                }
                s.spacing.interact_size.y = 30.;
                s.visuals.selection.bg_fill = Color32::from_rgb(24, 99, 106);
            });
            let mut app = Box::<App>::default();
            app.tools.keys = keys::Keys::start(&cc.egui_ctx);
            Ok(app)
        }),
    )
}
