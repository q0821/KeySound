import AVFoundation

enum Sound: String, CaseIterable {
    case red, brown, blue, piano, dog, cat, duck, frog
    var title: String {
        switch self {
        case .red: return localized("Red")
        case .brown: return localized("Brown")
        case .blue: return localized("Blue")
        case .piano: return localized("Piano")
        case .dog: return localized("Dog")
        case .cat: return localized("Cat")
        case .duck: return localized("Duck")
        case .frog: return localized("Frog")
        }
    }
    var mechanical: Bool { [Sound.red, .brown, .blue].contains(self) }
    var animal: Bool { !mechanical && self != .piano }
    static var available: [Sound] { allCases.filter { !$0.animal || !Embedded.data.isEmpty } }
}

// Physical positions index matching pairs in Tools/keys.py. No text conversion or input history.
struct KeySize: Equatable {
    let slot: Int
    static let codes = [
        0,11,8,2,14,3,5,4,34,38,40,37,46,45,31,35,12,15,1,17,32,9,13,7,16,6,
        29,18,19,20,21,23,22,26,28,25,49,36,51,117,53,48,56,59,58,55,57,
        123,124,125,126,43,47,44,27,24,41,39,33,30,42,50,
        122,120,99,118,96,97,98,100,101,109,103,111,115,119,116,121
    ]
    private static let map: [Int] = {
        var result = [Int](repeating: 0, count: 128)
        for (i,c) in codes.enumerated() { result[c] = i }
        for (c,mirror) in [76:36,60:56,62:59,61:58,54:55,65:47,75:44,78:27,81:24] {
            result[c] = result[mirror]
        }
        for (i,c) in [82,83,84,85,86,87,88,89,91,92].enumerated() { result[c] = 26+i }
        return result
    }()
    init(code: Int64) { slot = (0..<128).contains(code) ? Self.map[Int(code)] : 0 }
    static let normal = KeySize(code: 0), space = KeySize(code: 49), enter = KeySize(code: 36)
    static let backspace = KeySize(code: 51), delete = KeySize(code: 117)
    var modifier: Bool { (42...46).contains(slot) }
    var small: Bool { slot < 36 || (51...61).contains(slot) }
}

final class Bank {
    private var clips = [Sound: [[Float]]]()
    private var calls = [[Float]]()
    init() {
        if let data = Data(base64Encoded: Embedded.data), data.count == 24 * 8400 * 2 {
            calls = data.withUnsafeBytes { bytes in
                let pcm = bytes.bindMemory(to: Int16.self)
                return (0..<24).map { i in
                    var clip = pcm[i*8400..<(i+1)*8400].map { Float($0) / 32768 }
                    while clip.last == 0 { clip.removeLast() }
                    return clip
                }
            }
        }
        for sound in Sound.available {
            if sound == .piano {
                clips[sound] = Piano.prepare()
            } else if sound.animal {
                guard calls.count == 24 else { continue }
                clips[sound] = (0..<78).map { self.animal(sound, $0) }
            } else {
                guard let url = Bundle.main.url(forResource: sound.rawValue, withExtension: "deflate"),
                      let packed = try? NSData(contentsOf: url, options: []),
                      let raw = try? packed.decompressed(using: .zlib) as Data,
                      raw.count == 156 * 4608 * 2 else { continue }
                clips[sound] = raw.withUnsafeBytes { bytes in
                    let pcm = bytes.bindMemory(to: Int16.self)
                    return (0..<156).map { i in
                        pcm[i*4608..<(i+1)*4608].map { Float($0) / 32768 }
                    }
                }
            }
        }
        calls.removeAll()
    }

    private func animal(_ sound: Sound, _ slot: Int) -> [Float] {
        let offset = sound == .dog ? 0 : sound == .cat ? 8 : sound == .duck ? 16 : 20
        let expressive = offset < 16
        var index = slot % 4
        var speed = 1.0
        var limit = 0.18
        var gain = 0.53
        switch slot {
        case 36,37:
            index = expressive ? (slot == 36 ? 4 : (sound == .dog ? 4 : 3)) : (slot == 36 ? 1 : 2)
            speed = slot == 36 ? 0.85 : 1.03
            limit = 0.385
        case 38,39:
            index = expressive ? (slot == 38 ? 5 : 6) : (slot == 38 ? 3 : 0)
            speed = slot == 38 ? 1.05 : 0.91
            limit = 0.33
        case 40...50:
            let order = [7,2,1,0,3,2,4,1,2,0,3]
            index = order[slot-40] % (expressive ? 8 : 4)
            speed = [1.18,1.12,1.32,0.94,1.17,0.86,1.04,0.95,1.08,0.8,1.29][slot-40]
            if (42...46).contains(slot) { gain = 0.31 }
            limit = 0.145
        case 62...73:
            speed = 0.78 + 0.046 * Double(slot-62)
            index = (slot-62) % 4
            limit = 0.205
        case 74...77:
            speed = [1.24,0.88,1.15,0.76][slot-74]
        default:
            speed = [1.05,1.12,1.01,1.18,0.99,1.09,1.14][slot % 7]
        }
        let source = calls[offset+index]
        let step = speed/2
        let n = min(Int(48000*limit), Int(Double(source.count-1)/step))
        return (0..<n).map { j in
            let x = Double(j)*step
            let i = Int(x)
            let sample = source[i] + Float(x-Double(i))*(source[i+1]-source[i])
            return sample * Float(gain * min(1,Double(n-j)/790))
        }
    }
    func clip(_ sound: Sound, _ key: KeySize, _ up: Bool) -> [Float] {
        if !sound.mechanical && up { return [] }
        guard let bank = clips[sound], !bank.isEmpty else { return [] }
        return bank[sound.mechanical ? key.slot*2+(up ? 1 : 0) : key.slot]
    }
}

struct Voice {
    let samples: [Float]
    let gain: Float
    var animal = false
    var index = 0
    var fade = 0
    var finished: Bool { index >= samples.count }
}
