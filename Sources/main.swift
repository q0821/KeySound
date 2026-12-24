import SwiftUI

final class Delegate: NSObject, NSApplicationDelegate {
    private let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
    private let panel = NSPopover()
    private let model = Model()
    private var check: Timer?

    func applicationDidFinishLaunching(_ notification: Notification) {
        item.button?.target = self
        item.button?.action = #selector(toggle)
        panel.behavior = .transient
        panel.contentViewController = NSHostingController(rootView: Panel(model: model))
        model.onChange = { [weak self] in self?.updateIcon() }
        model.refresh()
        if !model.listening { DispatchQueue.main.async { self.show() } }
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
    }
    @objc private func toggle() {
        if panel.isShown { panel.performClose(nil) } else { show() }
    }
    private func show() {
        model.refresh()
        guard let button = item.button else { return }
        NSApp.activate(ignoringOtherApps: true)
        panel.show(relativeTo: button.bounds, of: button, preferredEdge: .minY)
        panel.contentViewController?.view.window?.makeKey()
    }
    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
        if !panel.isShown { show() }
        return true
    }
}

if CommandLine.arguments.contains("--self-test") {
    selfTest()
} else {
    let app = NSApplication.shared
    let delegate = Delegate()
    app.setActivationPolicy(.accessory)
    app.delegate = delegate
    withExtendedLifetime(delegate) { app.run() }
}
