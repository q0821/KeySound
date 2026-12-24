import Foundation

enum Sound: String, CaseIterable {
    case red, brown, blue, duck, frog
    var title: String {
        switch self {
        case .red: return "紅軸"
        case .brown: return "茶軸"
        case .blue: return "青軸"
        case .duck: return "鴨子"
        case .frog: return "青蛙"
        }
    }
    var animal: Bool { self == .duck || self == .frog }
}

enum KeySize {
    case normal, space, enter, delete
    init(code: Int64) {
        switch code {
        case 49: self = .space
        case 36, 76: self = .enter
        case 51, 117: self = .delete
        default: self = .normal
        }
    }
}

// A second-order resonator. Its coefficients are prepared outside the render callback.
private struct Mode {
    let a, b, gain: Double
    var y1 = 0.0, y2 = 0.0
    init(_ hz: Double, _ decay: Double, _ gain: Double) {
        let r = exp(-1 / (Animal.rate * decay))
        let w = 2 * Double.pi * hz / Animal.rate
        a = 2 * r * cos(w)
        b = -r * r
        self.gain = gain * sin(w)
    }
    mutating func step(_ input: Double) -> Double {
        let y = gain * input + a * y1 + b * y2
        y2 = y1
        y1 = y
        return y
    }
}

private struct Animal {
    static let rate = 48000.0
    let sound: Sound
    private let pitch, level: Double
    private let duration: Int
    private var body, shell, stem, spring: Mode
    private var tick = 0, phase = 0.0
    private var seed: UInt32
    var finished: Bool { tick >= duration }

    init(_ sound: Sound, key: KeySize, tuning: Double) {
        self.sound = sound
        seed = 11977
        let p = tuning * (key == .space ? 0.79 : key == .delete ? 1.1 : 1.0)
        pitch = p
        duration = Int(Self.rate * (key == .enter ? 0.235 : sound == .duck ? 0.115 : 0.155))
        level = 0.75
        let f = (sound == .duck ? 1040.0 : 510.0) * p
        body = Mode(f, 0.0014, 0.38)
        shell = Mode(f * 1.57, 0.0012, 0.28)
        stem = Mode(f * 2.42, 0.0008, 0.18)
        spring = Mode(f * 0.62, 0.001, 0.13)
    }

    mutating func next() -> Double {
        if finished { return 0 }
        defer { tick += 1 }
        seed = seed &* 1664525 &+ 1013904223
        let noise = Double(Int32(bitPattern: seed)) / 2147483648
        let end = min(1, Double(duration - tick) / 260)
        let x = Double(tick) / Double(duration)
        let duck = sound == .duck
        let bend = duck ? (1.0 + 0.32 * sin(5.4 * x) - 0.23 * x) : (1.32 - 0.65 * x)
        phase += pitch * (duck ? 295.0 : 113.0) * bend * (1 + 0.06 * noise) / Self.rate
        if phase >= 1 { phase -= 1 }
        let buzz = max(0, 1 - phase * 8) + noise * 0.047
        let pulse = duck ? 1.0 : 0.59 + 0.41 * sin(x * 48)
        let env = min(1, x * 18) * min(1, (1 - x) * 3.3) * pulse
        let v = body.step(buzz) + shell.step(buzz) + stem.step(buzz) + spring.step(buzz)
        return level * end * env * v * (duck ? 0.105 : 0.117)
    }
}

// Each PCM bank stores 7 pairs of 80 ms mono signed 16-bit samples.
// Keep all buffers alive for the lifetime of the mixer.
final class Bank {
    private var clips = [Sound: [[Float]]]()
    init() {
        for sound in Sound.allCases {
            if sound.animal {
                clips[sound] = [KeySize.normal, .normal, .normal, .normal, .space, .enter, .delete]
                    .enumerated().map { i, key in
                        var animal = Animal(sound, key: key, tuning: [0.91, 0.97, 1.04, 1.1, 1, 1, 1][i])
                        var clip = [Float]()
                        while !animal.finished { clip.append(Float(animal.next())) }
                        return clip
                    }
            } else {
                guard let url = Bundle.main.url(forResource: sound.rawValue, withExtension: "pcm"),
                      let data = try? Data(contentsOf: url), data.count == 14 * 3840 * 2 else { continue }
                clips[sound] = data.withUnsafeBytes { bytes in
                    let pcm = bytes.bindMemory(to: Int16.self)
                    return (0..<14).map { i in
                        pcm[(i * 3840)..<((i + 1) * 3840)].map { Float($0) / 32768 }
                    }
                }
            }
        }
    }

    func clip(_ sound: Sound, _ key: KeySize, _ up: Bool, variant: Int) -> [Float] {
        let index: Int
        switch key {
        case .normal: index = variant % 4
        case .space: index = 4
        case .enter: index = 5
        case .delete: index = 6
        }
        let slot = sound.animal ? index : index * 2 + (up ? 1 : 0)
        return clips[sound]?[slot] ?? []
    }
}

struct Voice {
    let samples: [Float]
    let gain: Float
    var index = 0
    var finished: Bool { index >= samples.count }
}
