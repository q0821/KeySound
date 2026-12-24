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
    var tuning: Double {
        switch self {
        case .normal: return 1
        case .space: return 0.76
        case .enter: return 0.86
        case .delete: return 1.13
        }
    }
}

// A second-order resonator. Its coefficients are prepared outside the render callback.
private struct Mode {
    let a, b, gain: Double
    var y1 = 0.0, y2 = 0.0
    init(_ hz: Double, _ decay: Double, _ gain: Double) {
        let r = exp(-1 / (Voice.rate * decay))
        let w = 2 * Double.pi * hz / Voice.rate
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

struct Voice {
    static let rate = 48000.0
    let sound: Sound
    private let pitch, level: Double
    private let duration, secondHit: Int
    private var body, shell, stem, spring: Mode
    private var tick = 0, phase = 0.0, puff = 0.0
    private var seed: UInt32
    var finished: Bool { tick >= duration }

    init(_ sound: Sound, key: KeySize, up: Bool, tuning: Double, gain: Double, seed: UInt32) {
        self.sound = sound
        self.seed = seed
        let p = key.tuning * tuning * (up ? 1.23 : 1)
        pitch = p
        let d: Double
        switch sound {
        case .red: d = 0.079
        case .brown: d = 0.085
        case .blue: d = 0.092
        case .duck: d = key == .enter ? 0.26 : 0.145
        case .frog: d = key == .enter ? 0.31 : 0.181
        }
        duration = Int(Self.rate * d)
        secondHit = Int(Self.rate * (sound == .blue ? 0.011 : 0.005))
        level = gain * (up ? 0.39 : 1) * (key == .space ? 1.1 : 1)
        if sound.animal {
            let f = (sound == .duck ? 1040.0 : 510.0) * p
            body = Mode(f, 0.0014, 0.38)
            shell = Mode(f * 1.57, 0.0012, 0.28)
            stem = Mode(f * 2.42, 0.0008, 0.18)
            spring = Mode(f * 0.62, 0.001, 0.13)
        } else {
            let f = (sound == .red ? 465.0 : sound == .brown ? 610 : 795) * p
            body = Mode(f, 0.009, 0.62)
            shell = Mode(1.73 * f, 0.006, 0.43)
            stem = Mode(3.24 * f, 0.0036, 0.33)
            spring = Mode(4260 * p, 0.0022, sound == .blue ? 0.69 : 0.14)
        }
    }

    mutating func next() -> Double {
        if finished { return 0 }
        defer { tick += 1 }
        seed = seed &* 1664525 &+ 1013904223
        let noise = Double(Int32(bitPattern: seed)) / 2147483648
        let end = min(1, Double(duration - tick) / 260)
        if sound.animal {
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
        let hit: Double
        if tick == 0 {
            hit = sound == .blue ? 0.63 : 1
        } else if tick == secondHit {
            hit = sound == .blue ? 1 : sound == .brown ? 0.52 : 0.13
        } else {
            hit = 0
        }
        puff = puff * 0.982 + hit
        let force = hit + noise * puff * (sound == .red ? 0.074 : 0.15)
        let v = body.step(force) + shell.step(force) + stem.step(force) + spring.step(force)
        return level * end * (v + noise * puff * 0.18) * 0.54
    }
}
