import SwiftUI

@main
@MainActor
final class App: NSObject, NSApplicationDelegate, NSWindowDelegate {
    private let session = Session()
    private lazy var overlay = Overlay(session: session)
    private let status = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
    private var window: NSWindow?
    private var monitors: [Any] = []

    static func main() {
        let application = NSApplication.shared
        let delegate = App()
        application.setActivationPolicy(.regular)
        application.delegate = delegate
        withExtendedLifetime(delegate) { application.run() }
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        menus()
        session.hotKey.toggle = { [weak self] in self?.toggle() }
        session.hotKey.beginHold = { [weak self] in
            guard let self, self.window == nil || self.session.sample else { return }
            if !self.overlay.visible { self.show() }
            if self.overlay.visible { self.session.beginHold() }
        }
        session.hotKey.endHold = { [weak self] in self?.session.voice.release() }
        session.showSettings = { [weak self] in self?.settings() }
        session.openSample = { [weak self] in self?.practice() }
        session.hide = { [weak self] in self?.hide() }
        session.load()
        installObservers()
        if session.configured { show() } else { settings() }
    }

    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
        if let window, window.isVisible {
            window.makeKeyAndOrderFront(nil)
        } else if session.configured {
            show()
        } else {
            settings()
        }
        return false
    }

    func applicationWillTerminate(_ notification: Notification) {
        session.reset()
        monitors.forEach(NSEvent.removeMonitor)
    }

    private func menus() {
        let menu = NSMenu()
        let appMenu = NSMenu()
        appMenu.addItem(withTitle: t("Show or hide", "显示或隐藏"), action: #selector(toggle), keyEquivalent: "j")
        appMenu.addItem(withTitle: t("Type a request", "输入指令"), action: #selector(typeRequest), keyEquivalent: "l")
        appMenu.addItem(withTitle: t("Stop task", "停止任务"), action: #selector(stop), keyEquivalent: ".")
        appMenu.addItem(.separator())
        appMenu.addItem(withTitle: t("Try offline", "离线体验"), action: #selector(practice), keyEquivalent: "")
        appMenu.addItem(withTitle: t("Settings…", "设置…"), action: #selector(settings), keyEquivalent: ",")
        appMenu.addItem(.separator())
        appMenu.addItem(
            withTitle: t("Quit OpenSkydive", "退出 OpenSkydive"), action: #selector(NSApplication.terminate(_:)),
            keyEquivalent: "q")
        for item in appMenu.items where item.action != #selector(NSApplication.terminate(_:)) { item.target = self }
        menu.addItem(withTitle: "", action: nil, keyEquivalent: "").submenu = appMenu
        let edit = NSMenu(title: t("Edit", "编辑"))
        edit.addItem(withTitle: t("Cut", "剪切"), action: #selector(NSText.cut(_:)), keyEquivalent: "x")
        edit.addItem(withTitle: t("Copy", "复制"), action: #selector(NSText.copy(_:)), keyEquivalent: "c")
        edit.addItem(withTitle: t("Paste", "粘贴"), action: #selector(NSText.paste(_:)), keyEquivalent: "v")
        edit.addItem(withTitle: t("Select All", "全选"), action: #selector(NSText.selectAll(_:)), keyEquivalent: "a")
        menu.addItem(withTitle: "", action: nil, keyEquivalent: "").submenu = edit
        NSApp.mainMenu = menu
        status.button?.image = NSImage(systemSymbolName: "wind", accessibilityDescription: "OpenSkydive")
        status.button?.toolTip = "OpenSkydive"
        status.menu = appMenu.copy() as? NSMenu
    }

    private func present(_ view: some View, title: String) {
        window?.delegate = nil
        window?.close()
        let next = NSWindow(contentViewController: NSHostingController(rootView: view))
        next.styleMask = [.titled, .closable, .miniaturizable]
        next.title = title
        next.isReleasedWhenClosed = false
        next.isRestorable = false
        next.delegate = self
        next.center()
        next.makeKeyAndOrderFront(nil)
        NSApp.activate()
        window = next
    }

    func windowWillClose(_ notification: Notification) {
        guard let closing = notification.object as? NSWindow, closing == window else { return }
        window = nil
        if session.sample {
            session.reset()
            overlay.hide()
        }
    }

    func windowDidMiniaturize(_ notification: Notification) {
        if session.sample { hide() }
    }

    func windowDidDeminiaturize(_ notification: Notification) {
        if session.sample { overlay.show() }
    }

    @objc private func practice() {
        overlay.hide()
        session.reset()
        session.sample = true
        session.compact = false
        present(Practice(session: session), title: t("Offline practice", "离线练习"))
        overlay.show()
        session.submit("where")
    }

    @objc private func settings() {
        overlay.hide()
        session.reset()
        present(
            Settings(session: session) { [weak self] in
                self?.window?.close()
                self?.show()
            }, title: t("OpenSkydive Settings", "OpenSkydive 设置"))
    }

    private func show() {
        if !session.sample {
            guard session.configured else { return settings() }
            window?.close()
            if NSApp.isActive { NSApp.deactivate() }
        }
        overlay.show()
    }

    private func hide() {
        session.hotKey.cancel()
        session.disconnect()
        session.pause()
        if session.phase == .result || session.phase == .access { session.stop() }
        overlay.hide()
    }

    @objc private func stop() { session.stop() }
    @objc private func toggle() { if overlay.visible { hide() } else { show() } }
    @objc private func typeRequest() {
        if !overlay.visible { show() }
        if overlay.visible { session.focus() }
    }

    @objc private func lock() {
        session.reset()
        overlay.hide()
        window?.close()
    }

    @objc private func screensChanged() {
        guard overlay.visible else { return }
        session.stop()
        overlay.show()
    }

    private func installObservers() {
        for name in [
            NSWorkspace.sessionDidResignActiveNotification, NSWorkspace.willSleepNotification,
            NSWorkspace.screensDidSleepNotification,
        ] {
            NSWorkspace.shared.notificationCenter.addObserver(self, selector: #selector(lock), name: name, object: nil)
        }
        DistributedNotificationCenter.default().addObserver(
            self, selector: #selector(lock),
            name: Notification.Name("com.apple.screenIsLocked"), object: nil)
        NotificationCenter.default.addObserver(
            self, selector: #selector(screensChanged),
            name: NSApplication.didChangeScreenParametersNotification, object: nil)
        Timer.scheduledTimer(withTimeInterval: 0.45, repeats: true) { [weak self] _ in
            MainActor.assumeIsolated {
                guard let self, self.overlay.visible else { return }
                self.session.monitorTarget()
            }
        }
        let local = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { [weak self] event in
            guard let self, self.overlay.visible else { return event }
            if event.type == .keyDown {
                if event.keyCode == 53 && !event.isARepeat {
                    self.session.escape(at: event.timestamp)
                    return nil
                }
                if event.modifierFlags.intersection(.deviceIndependentFlagsMask) == .command
                    && event.charactersIgnoringModifiers == "d"
                {
                    self.session.toggleVoice()
                    return nil
                }
            }
            return event
        }
        if let local { monitors.append(local) }
        let global = NSEvent.addGlobalMonitorForEvents(matching: [
            .keyDown, .leftMouseDown, .rightMouseDown, .scrollWheel, .mouseMoved,
        ]) { [weak self] event in
            guard let self, self.overlay.visible else { return }
            if event.type == .keyDown, event.keyCode == 53, !event.isARepeat {
                self.session.escape(at: event.timestamp)
                return
            }
            if event.type == .mouseMoved {
                guard self.session.phase == .working, let frame = self.session.target?.frame,
                    let primary = NSScreen.screens.first
                else { return }
                let mouse = NSEvent.mouseLocation
                guard !self.overlay.frame.contains(mouse),
                    frame.contains(CGPoint(x: mouse.x, y: primary.frame.maxY - mouse.y))
                else { return }
            }
            if self.session.phase == .result { self.session.draw(nil) } else { self.session.pause() }
        }
        if let global { monitors.append(global) }
    }
}
