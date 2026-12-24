import Cocoa

// These synthetic events are only inspected here and are never posted.
func selfTest() {
    precondition(Bundle.main.url(forResource: "AppIcon", withExtension: "icns") != nil)
    let lang = Bundle.main.preferredLocalizations.first
    precondition(lang == "en" || lang == "zh-Hant")
    let isChinese = lang == "zh-Hant"
    precondition(Sound.brown.title == (isChinese ? "茶軸" : "Brown"))
    precondition(licenseText.contains(isChinese ? "機械鍵盤實錄" : "Mechanical switches"))
    precondition(licenseText.contains("MIT License") && licenseText.contains("CC BY 4.0"))
    print("PASS", lang ?? "unknown", Sound.brown.title, localized("Open Input Monitoring"), localized("Credits & Licenses"))
    precondition(KeySize.codes.count == 78)
    for (i, code) in KeySize.codes.enumerated() {
        precondition(KeySize(code: Int64(code)).slot == i)
    }
    let event = CGEvent(keyboardEventSource: nil, virtualKey: 51, keyDown: true)!
    event.flags = []
    precondition(classify(.keyDown, event) == .backspace)
    event.flags = .maskSecondaryFn
    precondition(classify(.keyDown, event) == .delete)
    event.setIntegerValueField(.keyboardEventAutorepeat, value: 1)
    precondition(classify(.keyDown, event) == nil)
    let shift = CGEvent(keyboardEventSource: nil, virtualKey: 56, keyDown: true)!
    shift.flags = .maskShift
    precondition(classify(.flagsChanged, shift)?.modifier == true)
    shift.flags = []
    precondition(classify(.flagsChanged, shift) == nil)
    precondition(Piano.notes.allSatisfy { (48...84).contains($0) })
    precondition(Array(Piano.notes[62...73]) == Array(60...71))
    precondition(Piano.notes[0] < Piano.notes[18] && Piano.notes[18] < Piano.notes[3])
    let bank = Bank()
    for sound in Sound.available {
        let mixer = Mixer()
        var samples = [Float](repeating: 0, count: 22000)
        var functions = Set<[Float]>()
        for (slot,code) in KeySize.codes.enumerated() {
            let key = KeySize(code: Int64(code))
            let down = bank.clip(sound, key, false)
            let up = bank.clip(sound, key, true)
            precondition(!down.isEmpty && down.count < 20000)
            precondition(down.prefix(600).contains { abs($0) > 0.0001 })
            if !sound.mechanical {
                precondition(up.isEmpty)
                if (62...73).contains(slot) { functions.insert(down) }
            } else {
                precondition(up.count == 4608 && down.count == 4608)
                precondition(up.contains { abs($0) > 0.001 })
            }
            mixer.add(Voice(samples: down, gain: 1, animal: sound.animal))
            mixer.render(&samples, frames: 22000)
            precondition(samples.allSatisfy { $0.isFinite && abs($0)<1 })
            precondition(samples.suffix(1000).allSatisfy { $0 == 0 })
        }
        precondition(bank.clip(sound, .backspace, false) != bank.clip(sound, .delete, false))
        if !sound.mechanical { precondition(functions.count == 12) }
        for _ in 0..<100 {
            mixer.add(Voice(samples: bank.clip(sound,.enter,false),gain:1,animal:sound.animal))
        }
        mixer.render(&samples, frames: 22000)
        precondition(samples.allSatisfy { $0.isFinite && abs($0) < 1 })
        mixer.render(&samples, frames: 22000)
        precondition(samples.allSatisfy { $0 == 0 })
        print("PASS", sound.rawValue, "78 positions, key pairs, rapid input, silence")
    }
}
