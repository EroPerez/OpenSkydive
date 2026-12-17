"""One observation or one named action. No shell, coordinate or keyboard input."""
import json
import os
import sys
import time

# Some desktop distributions install the typelib per user.
local = os.path.expanduser("~/.local/lib/girepository-1.0")
if os.path.isfile(os.path.join(local,"Atspi-2.0.typelib")):
    os.environ.setdefault("GI_TYPELIB_PATH",local)
import gi
gi.require_version("Atspi","2.0")
from gi.repository import Atspi as A

CALC = set("0123456789+-−*/×÷=.,%()") | {"plus","minus","multiply","divide","equals","decimal","más","menos","igual","multiplicar","dividir"}
FORMAT = {"bold","italic","underline","negrita","cursiva","subrayado","new note","nueva nota","search","buscar","format","formato"}
CHART = {"chart","chart type","legend","bar","column","line","bottom","right","position","style","axis","series","gráfico","tipo de gráfico","leyenda","barras","columna","línea","abajo","derecha","posición","estilo","eje","series"}
VIEW = {"next page","previous page","zoom in","zoom out","show sidebar","hide sidebar","página siguiente","página anterior","acercar","alejar","mostrar barra lateral","ocultar barra lateral"}
APPS = {}
for names, allowed in [
    ("galculator gnome-calculator kcalc deepin-calculator mate-calc", CALC),
    ("gedit kate mousepad deepin-editor gnome-text-editor xed gnote", FORMAT),
    ("soffice.bin", FORMAT | CHART),
    ("evince okular atril papers eog", VIEW),
    ("gnome-control-center systemsettings systemsettings5 dde-control-center", {"dark","light","auto","oscuro","claro","automático"}),
]:
    for name in names.split():
        APPS[name] = allowed
ROLES = {"button","push button","toggle button","radio button","check box","menu item","page tab","push button menu"}
BLOCK = ["password","contraseña","keepass","bitwarden","lastpass","1password","keychain","pinentry","dashlane","credential","authenticator"]


def require(ok, msg):
    if not ok:
        raise ValueError(msg)


def children(node):
    for i in range(min(180, node.get_child_count())):
        child = node.get_child_at_index(i)
        if child is not None:
            yield child


def state(node, flag):
    return node.get_state_set().contains(flag)


def active(excluded):
    matches = []
    for app in children(A.get_desktop(0)):
        for win in children(app):
            if state(win, A.StateType.ACTIVE):
                matches.append(win)
    require(len(matches) == 1, "Selecciona una sola ventana activa con accesibilidad.")
    win = matches[0]
    pid = win.get_process_id()
    proc = os.readlink(f"/proc/{pid}/exe")
    exe = os.path.basename(proc)
    require(exe in APPS and win.get_role_name() in ("frame","window"), "Aplicación o diálogo fuera de la lista permitida.")
    title = win.get_name() or ""
    label = (exe + " " + title).casefold()
    require(not any(x in label for x in BLOCK + excluded), "Ventana excluida.")
    return win, [pid, win.path, exe, title]


def inspect(win, app):
    queue = [win]
    found, values = {}, []
    seen = set()
    for node in queue:
        if node.path in seen:
            continue
        seen.add(node.path)
        require(len(seen) <= 1200, "Ventana demasiado compleja.")
        role = node.get_role_name()
        if role in ("password text","terminal","document web","web view"):
            raise ValueError("Contenido protegido o web.")
        visible = state(node, A.StateType.SHOWING)
        if visible and role in ROLES and state(node,A.StateType.SENSITIVE):
            name = (node.get_name() or "").strip().casefold()
            if name in APPS[app]:
                for i in range(node.get_n_actions()):
                    if node.get_action_name(i).lower() in ("click","press","activate","toggle"):
                        found.setdefault(name, []).append((node,i))
                        break
        if visible and APPS[app] is CALC and role in ("text","label") and node.is_text():
            value = A.Text.get_text(node, 0, 100).strip()
            if value and all(c in "0123456789.,-+−×÷*/()%= " for c in value):
                values.append(value)
        if role not in ("text","label","table","tree table","list","paragraph"):
            queue.extend(children(node))
    return {k:v[0] for k,v in found.items() if len(v)==1}, values


def run(req):
    A.set_timeout(800, 1200)
    excluded = [s.strip().casefold() for s in req["exclude"].split(",") if s.strip()]
    win, identity = active(excluded)
    expected = req.get("identity")
    require(expected is None or expected == identity, "Cambió la ventana. Tarea cancelada.")
    if "insert" in req:
        text = req["insert"]
        require(0 < len(text.encode()) <= 2000 and text.isprintable(), "Usa una sola línea de texto.")
        require(APPS[identity[2]] is FORMAT, "Selecciona un editor de texto compatible.")
        queue = [win]
        for node in queue:
            require(len(queue) < 1200, "Ventana demasiado compleja.")
            role = node.get_role_name()
            require(role not in ("password text","terminal","document web"), "Campo protegido.")
            if role in ("text","paragraph") and state(node, A.StateType.FOCUSED):
                require(state(node,A.StateType.MULTI_LINE) and state(node,A.StateType.EDITABLE)
                        and state(node,A.StateType.SHOWING) and node.is_editable_text(),
                        "Selecciona el cuerpo del editor.")
                offset = A.Text.get_caret_offset(node)
                require(offset >= 0 and A.Text.get_n_selections(node)==0, "Coloca el cursor sin seleccionar texto.")
                win.clear_cache()
                node.clear_cache()
                require(state(win,A.StateType.ACTIVE) and state(node,A.StateType.FOCUSED), "Cambió el foco.")
                require(A.EditableText.insert_text(node,offset,text,len(text.encode())), "No se insertó el texto.")
                return {"inserted": True}
            if role not in ("text","table","list","paragraph"):
                queue.extend(children(node))
        raise ValueError("No se encontró un campo de edición compatible.")
    controls, values = inspect(win, identity[2])
    require(controls, "No hay controles compatibles visibles.")
    key = req.get("press")
    if key is not None:
        require(expected == identity and key in controls, "El control no está disponible.")
        node, index = controls[key]
        require(node.path == req["path"], "El control cambió.")
        win.clear_cache()
        node.clear_cache()
        require(state(win,A.StateType.ACTIVE) and state(node,A.StateType.SHOWING)
                and state(node,A.StateType.SENSITIVE) and node.get_name().strip().casefold()==key,
                "Se perdió el foco o cambió el control.")
        require(node.do_action(index), "La aplicación rechazó la acción.")
        time.sleep(.28)
        win, after = active(excluded)
        require(after == identity, "Acción enviada. Cambió la ventana, revisa el resultado.")
        win.clear_cache()
        controls, values = inspect(win, identity[2])
    return {"identity":identity, "buttons":{k:v[0].path for k,v in controls.items()},
            "checked":sorted(k for k,(n,_) in controls.items() if state(n,A.StateType.CHECKED) or state(n,A.StateType.SELECTED)),
            "values":values}


if __name__ == "__main__":
    try:
        print(json.dumps(run(json.load(sys.stdin))))
    except Exception as error:
        print(json.dumps({"error":str(error)}))
