import Cocoa


// Never look up characters or keep any input history.
func classify(_ type: CGEventType, _ event: CGEvent) -> KeySize? {
    let code = event.getIntegerValueField(.keyboardEventKeycode)
    if type == .flagsChanged {
        let flag: CGEventFlags
        switch code {
        case 56,60: flag = .maskShift
        case 59,62: flag = .maskControl
        case 58,61: flag = .maskAlternate
        case 55,54: flag = .maskCommand
        case 57: return KeySize(code: code)
        default: return nil
        }
        return event.flags.contains(flag) ? KeySize(code: code) : nil
    }
    guard type == .keyDown || type == .keyUp,
          event.getIntegerValueField(.keyboardEventAutorepeat) == 0 else { return nil }
    if code == 51 && event.flags.contains(.maskSecondaryFn) { return .delete }
    return KeySize(code: code)
}

final class Keys {
    private var tap: CFMachPort?
    private var source: CFRunLoopSource?
    var strike: ((KeySize, Bool) -> Void)?
    var active: Bool { tap.map { CGEvent.tapIsEnabled(tap: $0) } ?? false }

    func start() -> Bool {
        if active { return true }
        stop()
        let mask = (1 << CGEventType.flagsChanged.rawValue) | (1 << CGEventType.keyDown.rawValue) | (1 << CGEventType.keyUp.rawValue)
        guard let port = CGEvent.tapCreate(tap: .cgSessionEventTap, place: .tailAppendEventTap,
            options: .listenOnly, eventsOfInterest: CGEventMask(mask), callback: { _, type, event, ptr in
                guard let ptr else { return Unmanaged.passUnretained(event) }
                let owner = Unmanaged<Keys>.fromOpaque(ptr).takeUnretainedValue()
                if type == .tapDisabledByTimeout, let tap = owner.tap {
                    CGEvent.tapEnable(tap: tap, enable: true)
                } else if let size = classify(type, event) {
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
