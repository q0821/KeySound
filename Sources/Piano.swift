import Foundation

enum Piano {
    // C major pentatonic. Positions in each typing row rise from left to right.
    static let notes: [Int] = {
        var result = [Int](repeating: 60, count: KeySize.codes.count)
        let scale = [0,2,4,7,9]
        func row(_ slots: [Int], _ root: Int) {
            for (i, slot) in slots.enumerated() {
                result[slot] = root + 12*(i/5) + scale[i%5]
            }
        }
        row([25,23,2,21,1,13,12,51,52,53],48) // ZXCVBNM,./
        row([0,18,3,5,6,7,9,10,11,56,57],55) // ASDFGHJKL;'
        row([16,22,4,17,19,24,20,8,14,15,58,59,60],55) // QWERTYUIOP[]\
        row([61,27,28,29,30,31,32,33,34,35,26,54,55],55)
        result[36...50] = [48,55,64,57,84,67,52,50,55,57,60,60,67,55,72]
        for i in 0..<12 { result[62+i] = 60+i }
        result[74...77] = [48,84,79,52]
        return result
    }()

    static func prepare() -> [[Float]] {
        guard let url = Bundle.main.url(forResource: "piano", withExtension: "deflate"),
              let packed = try? NSData(contentsOf: url, options: []),
              let data = try? packed.decompressed(using: .zlib) as Data,
              data.count == 13*10800*2 else { return [] }
        let samples = data.withUnsafeBytes { $0.bindMemory(to: Int16.self).map { Float($0)/32768 } }
        var cache = [Int:[Float]]()
        return notes.map { note in
            if let existing = cache[note] { return existing }
            let source = (note-48+1)/3
            let base = source*10800
            let step = 0.5 * pow(2.0,Double(note-48-source*3)/12)
            let clip: [Float] = (0..<19200).map { j in
                let x = Double(j)*step
                let i = base+Int(x)
                let value = samples[i] + Float(x-Double(Int(x)))*(samples[i+1]-samples[i])
                let tail = min(1, Float(19200-j)/16000)
                return value*tail*tail
            }
            cache[note] = clip
            return clip
        }
    }
}
