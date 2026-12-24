import Cocoa

// No event is posted and no device or permission is needed for these checks.
func selfTest() {
    precondition(KeySize(code: 49) == .space && KeySize(code: 76) == .enter)
    precondition(KeySize(code: 36) == .enter && KeySize(code: 51) == .delete)
    let event = CGEvent(keyboardEventSource: nil, virtualKey: 0, keyDown: true)!
    precondition(classify(.keyDown, event) == .normal)
    event.setIntegerValueField(.keyboardEventAutorepeat, value: 1)
    precondition(classify(.keyDown, event) == nil)
    var peaks = Set<Float>()
    for sound in Sound.allCases {
        for key in [KeySize.normal, .space, .enter, .delete] {
            let mixer = Mixer()
            var samples = [Float](repeating: 0, count: 18000)
            mixer.add(Voice(sound, key: key, up: false, tuning: 1, gain: 0.42, seed: 1))
            mixer.render(&samples, frames: 18000)
            let peak = samples.map(abs).max()!
            precondition(peak > 0.015 && peak < 1 && samples.suffix(1000).allSatisfy { $0 == 0 })
            if key == .normal {
                let rms = sqrt(samples.reduce(0) { $0 + $1 * $1 } / 18000)
                print(sound.rawValue, "peak", peak, "rms", rms)
                peaks.insert(peak)
            }
            for i in 0..<100 {
                mixer.add(Voice(sound, key: key, up: i % 2 == 0, tuning: 1, gain: 1, seed: UInt32(i)))
            }
            mixer.render(&samples, frames: 18000)
            precondition(samples.allSatisfy { $0.isFinite && abs($0) < 1 })
            mixer.add(Voice(sound, key: key, up: false, tuning: 1, gain: 0, seed: 1))
            mixer.render(&samples, frames: 18000)
            precondition(samples.allSatisfy { $0 == 0 })
        }
    }
    precondition(peaks.count == 5)
    print("PASS · 5 sounds, 4 key sizes, repeat suppression, overload, silence")
}
