use global_hotkey::{
    GlobalHotKeyEvent, GlobalHotKeyManager, HotKeyState,
    hotkey::{Code, HotKey, Modifiers},
};
pub struct Keys {
    manager: GlobalHotKeyManager,
    pub simple: bool,
    receiver: std::sync::mpsc::Receiver<GlobalHotKeyEvent>,
    keys: Vec<(Code, u32)>,
    pub conflicts: Vec<Code>,
}
impl Keys {
    pub fn start(ctx: &eframe::egui::Context) -> Option<Self> {
        if !crate::control::supported() {
            return None;
        }
        let manager = GlobalHotKeyManager::new().ok()?;
        let mut keys = vec![];
        let mut conflicts = vec![];
        let ctx = ctx.clone();
        let (tx, receiver) = std::sync::mpsc::channel();
        GlobalHotKeyEvent::set_event_handler(Some(move |e: GlobalHotKeyEvent| {
            let _ = tx.send(e);
            ctx.request_repaint();
        }));
        for code in [Code::Space, Code::KeyJ, Code::KeyK, Code::KeyP] {
            let k = HotKey::new(Some(Modifiers::CONTROL | Modifiers::SHIFT), code);
            if manager.register(k).is_ok() {
                keys.push((code, k.id()))
            } else {
                conflicts.push(code)
            }
        }
        Some(Self {
            manager,
            simple: false,
            receiver,
            keys,
            conflicts,
        })
    }
    pub fn change_voice(&mut self, simple: bool) -> Result<(), String> {
        let make = |s| {
            HotKey::new(
                Some(if s {
                    Modifiers::CONTROL
                } else {
                    Modifiers::CONTROL | Modifiers::SHIFT
                }),
                Code::Space,
            )
        };
        let new = make(simple);
        self.manager
            .register(new)
            .map_err(|_| "Ese atajo ya está en uso.")?;
        if self.keys.iter().any(|k| k.0 == Code::Space) {
            if self.manager.unregister(make(self.simple)).is_err() {
                let _ = self.manager.unregister(new);
                return Err("No se pudo liberar el atajo anterior.".into());
            }
        }
        self.simple = simple;
        self.conflicts.retain(|c| *c != Code::Space);
        self.keys.retain(|k| k.0 != Code::Space);
        self.keys.push((Code::Space, new.id()));
        Ok(())
    }
    pub fn events(&self) -> Vec<(Code, bool)> {
        self.receiver
            .try_iter()
            .filter_map(|e| {
                self.keys
                    .iter()
                    .find(|k| k.1 == e.id())
                    .map(|k| (k.0, e.state() == HotKeyState::Pressed))
            })
            .collect()
    }
}
