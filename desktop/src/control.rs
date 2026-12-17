use crate::{assistant::Mark, picture};
use enigo::{Axis, Button, Coordinate, Direction, Enigo, Keyboard, Mouse, Settings};
use std::time::Instant;

#[derive(Clone, Debug, PartialEq)]
pub struct Target {
    id: u32,
    pub name: String,
    title: String,
    x: i32,
    y: i32,
    w: u32,
    h: u32,
}
pub enum Action {
    Point(i32, i32),
    Click(i32, i32),
    Scroll(i32),
    Insert(String),
}
pub struct Pending {
    pub action: Action,
    pub when: Instant,
    pub target: Target,
}
impl Target {
    fn check(&self, exclude: &str) -> Result<(), String> {
        let label = format!("{} {}", self.name, self.title).to_lowercase();
        if self.name.trim().is_empty()
            || self.w == 0
            || self.h == 0
            || self.w as u64 * self.h as u64 > 32_000_000
            || [
                "openskydive",
                "1password",
                "keepass",
                "bitwarden",
                "lastpass",
                "dashlane",
                "password",
                "keychain",
                "contraseña",
                "terminal",
                "powershell",
                "cmd.exe",
                "konsole",
                "xterm",
                "alacritty",
                "kitty",
                "wezterm",
                "iterm",
                "credential",
                "pinentry",
                "authenticator",
            ]
            .iter()
            .any(|k| label.contains(k))
            || exclude
                .split(',')
                .map(str::trim)
                .any(|s| !s.is_empty() && label.contains(&s.to_lowercase()))
        {
            return Err("Ventana protegida, excluida o incompatible.".into());
        }
        Ok(())
    }
    pub fn point(&self, m: &Mark) -> (i32, i32) {
        (
            self.x + ((m.x * self.w as f32 / 1000.) as i32).min(self.w as i32 - 1),
            self.y + ((m.y * self.h as f32 / 1000.) as i32).min(self.h as i32 - 1),
        )
    }
}

pub fn supported() -> bool {
    !cfg!(target_os = "linux")
        || (std::env::var_os("DISPLAY").is_some()
            && std::env::var("XDG_SESSION_TYPE").as_deref() != Ok("wayland")
            && std::env::var_os("WAYLAND_DISPLAY").is_none())
}

#[cfg(target_os = "linux")]
fn window(
    exclude: &str,
    capture: bool,
) -> Result<(Target, Option<image::RgbaImage>), Box<dyn std::error::Error>> {
    use x11rb::{
        connection::Connection,
        protocol::xproto::{AtomEnum, ConnectionExt, ImageFormat},
    };
    let (c, n) = x11rb::connect(None)?;
    let root = c.setup().roots[n].root;
    let atom = |s: &[u8]| -> Result<u32, Box<dyn std::error::Error>> {
        Ok(c.intern_atom(false, s)?.reply()?.atom)
    };
    let id = c
        .get_property(
            false,
            root,
            atom(b"_NET_ACTIVE_WINDOW")?,
            AtomEnum::WINDOW,
            0,
            1,
        )?
        .reply()?
        .value32()
        .and_then(|mut i| i.next())
        .ok_or("Falta ventana activa.")?;
    let mut focus = c.get_input_focus()?.reply()?.focus;
    for _ in 0..24 {
        if focus == id {
            break;
        }
        if focus <= 1 || focus == root {
            return Err("El foco cambió.".into());
        }
        focus = c.query_tree(focus)?.reply()?.parent;
    }
    if focus != id {
        return Err("El foco cambió.".into());
    }
    let prop = |a: u32| -> Result<String, Box<dyn std::error::Error>> {
        let data = c
            .get_property(false, id, a, AtomEnum::ANY, 0, 1024)?
            .reply()?
            .value;
        Ok(String::from_utf8_lossy(&data)
            .replace('\0', " ")
            .trim()
            .to_owned())
    };
    let name = prop(AtomEnum::WM_CLASS.into())?;
    let title = prop(atom(b"_NET_WM_NAME")?)?;
    let g = c.get_geometry(id)?.reply()?;
    let pos = c.translate_coordinates(id, root, 0, 0)?.reply()?;
    let target = Target {
        id,
        name,
        title,
        x: pos.dst_x.into(),
        y: pos.dst_y.into(),
        w: g.width.into(),
        h: g.height.into(),
    };
    target.check(exclude)?;
    if !capture {
        return Ok((target, None));
    }
    let mut data = c
        .get_image(ImageFormat::Z_PIXMAP, id, 0, 0, g.width, g.height, u32::MAX)?
        .reply()?
        .data;
    if !matches!(g.depth, 24 | 32) || data.len() != target.w as usize * target.h as usize * 4 {
        return Err("Formato de pantalla incompatible.".into());
    }
    for px in data.chunks_exact_mut(4) {
        px.swap(0, 2);
        px[3] = 255;
    }
    let img = image::RgbaImage::from_raw(target.w, target.h, data).ok_or("Captura no válida.")?;
    Ok((target, Some(img)))
}

#[cfg(not(target_os = "linux"))]
fn window(
    exclude: &str,
    capture: bool,
) -> Result<(Target, Option<image::RgbaImage>), Box<dyn std::error::Error>> {
    let win = xcap::Window::all()?
        .into_iter()
        .find(|w| w.is_focused().unwrap_or(false))
        .ok_or("No hay ventana activa.")?;
    let t = Target {
        id: win.id()?,
        name: win.app_name()?,
        title: win.title()?,
        x: win.x()?,
        y: win.y()?,
        w: win.width()?,
        h: win.height()?,
    };
    t.check(exclude)?;
    Ok((
        t,
        if capture {
            Some(win.capture_image()?)
        } else {
            None
        },
    ))
}

pub fn grab(exclude: &str) -> Result<(Target, picture::Picture), String> {
    if !supported() {
        return Err("La captura activa requiere X11 en Linux.".into());
    }
    let (t, img) = window(exclude, true).map_err(|e| e.to_string())?;
    if window(exclude, false).map_err(|e| e.to_string())?.0 != t {
        return Err("Cambió la ventana durante la captura.".into());
    }
    Ok((t, picture::prepare(img.ok_or("Sin captura.")?.into())?))
}

pub fn still_active(target: &Target, exclude: &str) -> bool {
    window(exclude, false).is_ok_and(|(t, _)| t == *target)
}

fn check_pointer(target: &Target, mouse: &Enigo) -> Result<(), String> {
    let (x, y) = mouse.location().map_err(|e| e.to_string())?;
    if !(target.x..target.x + target.w as i32).contains(&x)
        || !(target.y..target.y + target.h as i32).contains(&y)
    {
        return Err("El cursor no está en la ventana elegida.".into());
    }
    #[cfg(target_os = "linux")]
    {
        use x11rb::protocol::xproto::ConnectionExt;
        let (c, _) = x11rb::connect(None).map_err(|e| e.to_string())?;
        let mut id = target.id;
        for _ in 0..24 {
            let tree = c
                .query_tree(id)
                .map_err(|e| e.to_string())?
                .reply()
                .map_err(|e| e.to_string())?;
            if tree.parent == tree.root {
                let pointer = c
                    .query_pointer(tree.root)
                    .map_err(|e| e.to_string())?
                    .reply()
                    .map_err(|e| e.to_string())?;
                if pointer.child == id {
                    return Ok(());
                }
                break;
            }
            id = tree.parent;
        }
        Err("Otra ventana cubre el punto de destino.".into())
    }
    #[cfg(not(target_os = "linux"))]
    Ok(())
}

pub fn perform(p: Pending, exclude: &str) -> Result<(), String> {
    if !supported() || p.when.elapsed().as_secs() > 2 {
        return Err("Confirmación caducada.".into());
    }
    let mut input = Enigo::new(&Settings::default()).map_err(|e| e.to_string())?;
    let verify = || -> Result<(), String> {
        if window(exclude, false).map_err(|e| e.to_string())?.0 != p.target {
            return Err("La ventana cambió. Vuelve a capturarla.".into());
        }
        Ok(())
    };
    verify()?;
    match p.action {
        Action::Point(x, y) => input.move_mouse(x, y, Coordinate::Abs),
        Action::Click(x, y) => {
            input
                .move_mouse(x, y, Coordinate::Abs)
                .map_err(|e| e.to_string())?;
            verify()?;
            if input.location().ok() != Some((x, y)) {
                return Err("Posición incorrecta.".into());
            }
            check_pointer(&p.target, &input)?;
            input.button(Button::Left, Direction::Click)
        }
        Action::Scroll(n) => {
            check_pointer(&p.target, &input)?;
            input.scroll(n, Axis::Vertical)
        }
        Action::Insert(text) => {
            if text.is_empty() || text.len() > 2000 || text.chars().any(char::is_control) {
                return Err("Usa una sola línea sin teclas de control (máx. 2000 bytes).".into());
            }
            input.text(&text)
        }
    }
    .map_err(|e| e.to_string())
}

#[cfg(test)]
mod tests {
    use super::*;
    #[test]
    fn target_rules() {
        let mut t = Target {
            id: 1,
            name: "Editor".into(),
            title: "Doc".into(),
            x: -100,
            y: 10,
            w: 400,
            h: 200,
        };
        assert!(t.check("").is_ok());
        assert!(t.check(" editor ,Banco").is_err());
        assert_eq!(t.point(&Mark { x: 1000., y: 500. }), (299, 110));
        t.name = "KeePassXC".into();
        assert!(t.check("").is_err());
    }
}

#[cfg(all(test, target_os = "linux"))]
#[test]
#[ignore = "Run only under a dedicated Xvfb server"]
fn isolated_desktop() {
    use x11rb::{connection::Connection, protocol::xproto::*, wrapper::ConnectionExt as _};
    assert_eq!(
        std::env::var("DISPLAY").unwrap(),
        std::env::var("TEST_XVFB_DISPLAY").unwrap()
    );
    let (c, n) = x11rb::connect(None).unwrap();
    let root = c.setup().roots[n].root;
    let id = c.generate_id().unwrap();
    c.create_window(
        0,
        id,
        root,
        20,
        20,
        400,
        300,
        0,
        WindowClass::INPUT_OUTPUT,
        0,
        &CreateWindowAux::new()
            .background_pixel(0xffffff)
            .event_mask(EventMask::BUTTON_PRESS | EventMask::KEY_PRESS),
    )
    .unwrap()
    .check()
    .unwrap();
    c.change_property8(
        PropMode::REPLACE,
        id,
        AtomEnum::WM_CLASS,
        AtomEnum::STRING,
        b"TestEditor",
    )
    .unwrap();
    let atom = c
        .intern_atom(false, b"_NET_ACTIVE_WINDOW")
        .unwrap()
        .reply()
        .unwrap()
        .atom;
    c.change_property32(PropMode::REPLACE, root, atom, AtomEnum::WINDOW, &[id])
        .unwrap();
    c.map_window(id).unwrap();
    c.set_input_focus(InputFocus::PARENT, id, 0u32)
        .unwrap()
        .check()
        .unwrap();
    let (t, _) = grab("").unwrap();
    assert!(grab("TestEditor").is_err());
    let run = |action| {
        perform(
            Pending {
                action,
                target: t.clone(),
                when: Instant::now(),
            },
            "",
        )
    };
    run(Action::Point(60, 70)).unwrap();
    run(Action::Click(60, 70)).unwrap();
    run(Action::Insert("abc".into())).unwrap();
    run(Action::Scroll(2)).unwrap();
    assert!(run(Action::Insert("abc\n".into())).is_err());
    c.get_input_focus().unwrap().reply().unwrap();
    let mut events = vec![];
    while let Some(event) = c.poll_for_event().unwrap() {
        events.push(event)
    }
    use x11rb::protocol::Event;
    assert!(
        events
            .iter()
            .any(|e| matches!(e,Event::ButtonPress(b) if b.detail==1))
    );
    assert!(
        events
            .iter()
            .any(|e| matches!(e,Event::ButtonPress(b) if b.detail==5))
    );
    assert!(events.iter().any(|e| matches!(e, Event::KeyPress(_))));
    c.set_input_focus(InputFocus::PARENT, root, 0u32)
        .unwrap()
        .check()
        .unwrap();
    assert!(run(Action::Click(60, 70)).is_err());
    let mut keys = crate::keys::Keys::start(&Default::default()).unwrap();
    assert!(keys.conflicts.is_empty());
    keys.change_voice(true).unwrap();
    keys.change_voice(false).unwrap();
    assert!(
        std::process::Command::new("xdotool")
            .args(["key", "ctrl+shift+k"])
            .status()
            .unwrap()
            .success()
    );
    std::thread::sleep(std::time::Duration::from_millis(250));
    let events = keys.events();
    assert!(events.contains(&(global_hotkey::hotkey::Code::KeyK, true)));
    assert!(events.contains(&(global_hotkey::hotkey::Code::KeyK, false)));
}
