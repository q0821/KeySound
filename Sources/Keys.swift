import Cocoa
import Carbon

// Never look up characters or keep any input history.
func classify(_ type: CGEventType, _ event: CGEvent) -> KeySize? {
    guard type == .keyDown || type == .keyUp,
          event.getIntegerValueField(.keyboardEventAutorepeat) == 0 else { return nil }
    return KeySize(code: event.getIntegerValueField(.keyboardEventKeycode))
}

final class Keys {
    private var tap: CFMachPort?
    private var source: CFRunLoopSource?
    var strike: ((KeySize, Bool) -> Void)?
    var active: Bool { tap.map { CGEvent.tapIsEnabled(tap: $0) } ?? false }

    func start() -> Bool {
        if active { return true }
        stop()
        let mask = (1 << CGEventType.keyDown.rawValue) | (1 << CGEventType.keyUp.rawValue)
        guard let port = CGEvent.tapCreate(tap: .cgSessionEventTap, place: .tailAppendEventTap,
            options: .listenOnly, eventsOfInterest: CGEventMask(mask), callback: { _, type, event, ptr in
                guard let ptr else { return Unmanaged.passUnretained(event) }
                let owner = Unmanaged<Keys>.fromOpaque(ptr).takeUnretainedValue()
                if type == .tapDisabledByTimeout, let tap = owner.tap {
                    CGEvent.tapEnable(tap: tap, enable: true)
                } else if !IsSecureEventInputEnabled(), let size = classify(type, event) {
                    owner.strike?(size, type == .keyUp)
                }
                return Unmanaged.passUnretained(event)
            }, userInfo: Unmanaged.passUnretained(self).toOpaque()),
            let src = CFMachPortCreateRunLoopSource(nil, port, 0) else { return false }
        tap = port
        source = src
        CFRunLoopAddSource(CFRunLoopGetMain(), src, .commonModes)
        CGEvent.tapEnable(tap: port, enable: true)
        return active
    }
    func stop() {
        if let source { CFRunLoopRemoveSource(CFRunLoopGetMain(), source, .commonModes) }
        if let tap { CFMachPortInvalidate(tap) }
        tap = nil
        source = nil
    }
    deinit { stop() }
}
