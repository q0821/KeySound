import SwiftUI

final class Delegate: NSObject, NSApplicationDelegate, NSWindowDelegate {
    private let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
    private let model = Model()
    private lazy var window: NSWindow = {
        let controller = NSHostingController(rootView: Panel(model: model).fixedSize())
        controller.sizingOptions = [.preferredContentSize, .intrinsicContentSize]
        let w = NSWindow(contentViewController: controller)
        w.styleMask = [.titled, .closable, .miniaturizable]
        w.title = "KeySound  " + (Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "")
        w.isReleasedWhenClosed = false
        w.collectionBehavior = [.moveToActiveSpace]
        w.delegate = self
        w.setContentSize(controller.view.fittingSize)
        w.center()
        return w
    }()

    func applicationDidFinishLaunching(_ notification: Notification) {
        item.button?.target = self
        item.button?.action = #selector(toggle)
        model.onChange = { [weak self] in self?.updateIcon() }
        installMenu()
        DispatchQueue.main.async { self.show() }
    }

    private func installMenu() {
        let menu = NSMenu()
        let app = NSMenu()
        let root = menu.addItem(withTitle: "KeySound", action: nil, keyEquivalent: "")
        root.submenu = app
        app.addItem(withTitle: localized("Close Window"), action: #selector(NSWindow.performClose(_:)), keyEquivalent: "w")
        app.addItem(.separator())
        app.addItem(withTitle: localized("Quit KeySound"), action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q")
        NSApp.mainMenu = menu
    }

    private func updateIcon() {
        let symbol = model.listening ? "keyboard.fill" : "keyboard"
        item.button?.image = NSImage(systemSymbolName: symbol, accessibilityDescription: "KeySound")
        item.button?.toolTip = model.listening ? localized("KeySound · Typing sounds on") : localized("KeySound · Typing sounds off")
        // Never poll TCC. Only refresh after user action or returning from Settings.
    }
    func applicationDidBecomeActive(_ notification: Notification) {
        if model.enabled { model.refresh() }
    }

    @objc private func toggle() {
        if window.isKeyWindow { window.performClose(nil) } else { show() }
    }
    private func show() {
        model.refresh()
        if NSApp.activationPolicy() != .regular { NSApp.setActivationPolicy(.regular) }
        if window.isMiniaturized { window.deminiaturize(nil) }
        window.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
    }
    func windowWillClose(_ notification: Notification) {
        NSApp.setActivationPolicy(.accessory)
    }
    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool { false }
    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
        show()
        return true
    }
}

if CommandLine.arguments.contains("--self-test") {
    selfTest()
} else {
    let app = NSApplication.shared
    let delegate = Delegate()
    app.setActivationPolicy(.regular)
    app.delegate = delegate
    withExtendedLifetime(delegate) { app.run() }
}
