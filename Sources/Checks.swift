import Cocoa

// No event is posted and no device or permission is needed for these checks.
func selfTest() {
    precondition(KeySize(code: 49) == .space && KeySize(code: 76) == .enter)
    precondition(KeySize(code: 36) == .enter && KeySize(code: 51) == .delete)
    let event = CGEvent(keyboardEventSource: nil, virtualKey: 0, keyDown: true)!
    precondition(classify(.keyDown, event) == .normal)
    event.setIntegerValueField(.keyboardEventAutorepeat, value: 1)
    precondition(classify(.keyDown, event) == nil)
    let bank = Bank()
    var waveforms = Set<[Float]>()
    for sound in Sound.allCases {
        for key in [KeySize.normal, .space, .enter, .delete] {
            let mixer = Mixer()
            var samples = [Float](repeating: 0, count: 18000)
            mixer.add(Voice(samples: bank.clip(sound, key, false, variant: 0), gain: 0.42))
            mixer.render(&samples, frames: 18000)
            let peak = samples.map(abs).max()!
            precondition(peak > 0.015 && peak < 1 && samples.suffix(1000).allSatisfy { $0 == 0 })
            if key == .normal {
                let rms = sqrt(samples.reduce(0) { $0 + $1 * $1 } / 18000)
                print(sound.rawValue, "peak", peak, "rms", rms)
                waveforms.insert(Array(samples.prefix(3840)))
            }
            for i in 0..<100 {
                mixer.add(Voice(samples: bank.clip(sound, key, i % 2 == 0, variant: i), gain: 1))
            }
            mixer.render(&samples, frames: 18000)
            precondition(samples.allSatisfy { $0.isFinite && abs($0) < 1 })
            mixer.add(Voice(samples: bank.clip(sound, key, false, variant: 0), gain: 0))
            mixer.render(&samples, frames: 18000)
            precondition(samples.allSatisfy { $0 == 0 })
        }
    }
    precondition(waveforms.count == 5)
    for name in [Sound.red, .brown, .blue] {
        for i in 0..<7 {
            let key: KeySize = [.normal, .normal, .normal, .normal, .space, .enter, .delete][i]
            for up in [false, true] {
                let hit = bank.clip(name, key, up, variant: i)
                precondition(hit.count == 3840 && hit.prefix(96).contains { abs($0) > 0.005 })
            }
        }
    }
    let queue = DispatchQueue(label: "KeyQuack.test", qos: .userInteractive)
    let start = DispatchTime.now().uptimeNanoseconds
    event.setIntegerValueField(.keyboardEventAutorepeat, value: 0)
    for _ in 0..<10000 {
        if let key = classify(.keyDown, event) {
            queue.async { _ = bank.clip(.blue, key, false, variant: 0) }
        }
    }
    print("Mean classify + enqueue (ns):", (DispatchTime.now().uptimeNanoseconds - start) / 10000)
    queue.sync {}

    print("PASS · 5 sounds, 4 key sizes, repeat suppression, overload, silence")
}
