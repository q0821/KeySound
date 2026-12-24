import SwiftUI

final class Delegate: NSObject, NSApplicationDelegate, NSWindowDelegate {
    private let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
    private let model = Model()
    private var check: Timer?
    private lazy var window: NSWindow = {
        let controller = NSHostingController(rootView: Panel(model: model).fixedSize())
        controller.sizingOptions = [.preferredContentSize, .intrinsicContentSize]
        let w = NSWindow(contentViewController: controller)
        w.styleMask = [.titled, .closable, .miniaturizable]
        w.title = "KeyQuack"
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
        let root = menu.addItem(withTitle: "KeyQuack", action: nil, keyEquivalent: "")
        root.submenu = app
        app.addItem(withTitle: "關閉視窗", action: #selector(NSWindow.performClose(_:)), keyEquivalent: "w")
        app.addItem(.separator())
        app.addItem(withTitle: "結束 KeyQuack", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q")
        NSApp.mainMenu = menu
    }

    private func updateIcon() {
        let symbol = model.listening ? "keyboard.fill" : "keyboard"
        item.button?.image = NSImage(systemSymbolName: symbol, accessibilityDescription: "KeyQuack")
        item.button?.toolTip = model.listening ? "KeyQuack · 打字音效已開啟" : "KeyQuack · 打字音效已關閉"
        if model.enabled && !model.listening {
            if check == nil {
                check = Timer.scheduledTimer(withTimeInterval: 2, repeats: true) { [weak self] _ in
                    self?.model.refresh()
                }
            }
        } else {
            check?.invalidate()
            check = nil
        }
        if window.isVisible { window.setContentSize(window.contentView?.fittingSize ?? window.frame.size) }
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
