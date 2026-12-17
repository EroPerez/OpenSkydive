#![cfg_attr(target_os = "windows", windows_subsystem = "windows")]
mod assistant;
mod picture;
use assistant::{Answer, Mark};
use eframe::egui::{self, Color32, RichText, Vec2};
use std::sync::mpsc::{self, Receiver};

enum Update {
    Models(Vec<String>),
    Image(picture::Picture),
    Guide(Answer),
}
type Task = Result<Update, String>;
struct App {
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

const BLUE: Color32 = Color32::from_rgb(39, 93, 211);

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
        match result {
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
            Ok(Update::Guide(a)) => self.answer = Some(a),
            Err(e) => self.status = e,
        }
    }
    fn load(
        &mut self,
        ctx: &egui::Context,
        f: impl FnOnce() -> Result<picture::Picture, String> + Send + 'static,
    ) {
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
                ring(ui, b.rect.center());
            } else if !self.right {
                ring(ui, l.rect.center());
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

        ui.horizontal_wrapped(|ui| {
            if ui.button("Capturar").clicked() {
                self.load(&ctx, picture::capture);
            }
            if ui.button("Pegar imagen").clicked() {
                self.load(&ctx, picture::paste);
            }
            if self.preview.is_some() && ui.button("Quitar imagen").clicked() {
                self.preview = None;
                self.answer = None;
            }
        });
        if let Some((texture, _)) = &self.preview {
            let size = texture.size_vec2();
            let scale = (ui.available_width() / size.x).min(310. / size.y).min(1.);
            let r = ui.image((texture.id(), size * scale)).rect;
            if let Some(Mark { x, y }) = self.answer.as_ref().and_then(|a| a.mark.as_ref()) {
                ring(
                    ui,
                    r.min + Vec2::new(r.width() * x / 1000., r.height() * y / 1000.),
                );
            }
        } else {
            ui.label("Arrastra una imagen aquí o pregunta solo por texto.");
        }
        ui.add_space(6.);
        ui.separator();
        ui.heading("Modelo local");
        ui.horizontal_wrapped(|ui| {
            ui.label("127.0.0.1");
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
            if ui.button("Detectar modelos").clicked() {
                let port = self.port;
                self.run(&ctx, move || assistant::models(port).map(Update::Models));
            }
        });
        ui.small("Ollama 11434    ·    LM Studio 1234    ·    llama.cpp 8080");
        if !self.models.is_empty() {
            egui::ComboBox::from_id_salt("models")
                .selected_text(&self.model)
                .show_ui(ui, |ui| {
                    for id in &self.models {
                        ui.selectable_value(&mut self.model, id.clone(), id);
                    }
                });
        }
        ui.add(
            egui::TextEdit::singleline(&mut self.model)
                .hint_text("Nombre del modelo instalado")
                .desired_width(f32::INFINITY),
        );
        ui.add_space(8.);
        ui.heading("Pregunta");
        ui.add(
            egui::TextEdit::multiline(&mut self.question)
                .hint_text("¿Qué quieres hacer?")
                .char_limit(4000)
                .desired_rows(3)
                .desired_width(f32::INFINITY),
        );
        ui.small("Solo se contacta con el servidor local. Para analizar imágenes selecciona un modelo con visión.");
        if ui
            .add(
                egui::Button::new(RichText::new("Enviar").color(Color32::WHITE))
                    .fill(BLUE)
                    .min_size(Vec2::new(ui.available_width(), 40.)),
            )
            .clicked()
        {
            if [&self.model, &self.question]
                .iter()
                .any(|s| s.trim().is_empty())
            {
                self.status = "Completa el modelo y la pregunta.".into();
            } else {
                let (port, model, q, photo) = (
                    self.port,
                    self.model.clone(),
                    self.question.clone(),
                    self.preview.as_ref().map(|p| p.1.clone()),
                );
                self.run(&ctx, move || {
                    assistant::ask(port, model, q, photo).map(Update::Guide)
                });
            }
        }
    }
    fn panel(&mut self, ui: &mut egui::Ui) {
        let ctx = ui.ctx().clone();
        ui.horizontal_wrapped(|ui| {
            ui.heading(RichText::new("OpenSkydive").strong().size(24.));
            if ui.checkbox(&mut self.pinned, "Siempre visible").changed() {
                ctx.send_viewport_cmd(egui::ViewportCommand::WindowLevel(if self.pinned {
                    egui::WindowLevel::AlwaysOnTop
                } else {
                    egui::WindowLevel::Normal
                }));
            }
            if ui.button("Borrar sesión").clicked() {
                let pinned = self.pinned;
                *self = Self {
                    pinned,
                    ..Default::default()
                };
            }
        });
        ui.separator();
        ui.horizontal_wrapped(|ui| {
            ui.selectable_value(&mut self.practice, false, "Asistente");
            ui.selectable_value(&mut self.practice, true, "Práctica sin conexión");
        });
        ui.add_space(10.);
        if self.practice {
            self.chart(ui);
            return;
        }
        if self.pending.is_none() {
            if let Some(path) =
                ctx.input(|i| i.raw.dropped_files.first().and_then(|f| f.path.clone()))
            {
                self.load(&ctx, move || picture::open(&path));
            }
        }
        ui.add_enabled_ui(self.pending.is_none(), |ui| self.controls(ui));
        if self.pending.is_some() {
            ui.horizontal(|ui| {
                ui.spinner();
                ui.label("Procesando…");
            });
        }
        if !self.status.is_empty() {
            ui.colored_label(ui.visuals().error_fg_color, &self.status);
        }
        if let Some(a) = self.answer.as_mut() {
            ui.separator();
            ui.heading("Siguiente paso");
            ui.label(&a.reply);
            if let Some(t) = &mut a.draft {
                ui.label("Borrador editable");
                ui.text_edit_multiline(t);
                if ui.button("Copiar borrador").clicked() {
                    ctx.copy_text(t.clone());
                }
            }
        }
    }
}
impl eframe::App for App {
    fn update(&mut self, ctx: &egui::Context, _: &mut eframe::Frame) {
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
            .with_inner_size([540., 615.])
            .with_min_inner_size([365., 360.]),
        ..Default::default()
    };
    eframe::run_native(
        "OpenSkydive",
        options,
        Box::new(|cc| {
            cc.egui_ctx.style_mut(|s| {
                for (style, font) in &mut s.text_styles {
                    font.size = match style {
                        egui::TextStyle::Small => 13.,
                        egui::TextStyle::Heading => 20.,
                        _ => 16.,
                    };
                }
                s.spacing.interact_size.y = 30.;
                s.visuals.selection.bg_fill = BLUE;
            });
            Ok(Box::<App>::default())
        }),
    )
}
