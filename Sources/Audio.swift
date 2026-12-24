import AVFoundation
import os

// The audio thread owns the voices. The UI can enqueue a small batch of strikes.
// Never make the render callback wait for the UI.
final class Mixer {
    private let pending = OSAllocatedUnfairLock(initialState: [Voice]())
    private var voices = [Voice]()
    private let limit = 20
    init() { voices.reserveCapacity(limit) }

    func add(_ voice: Voice) {
        pending.withLock {
            if $0.count < limit { $0.append(voice) }
        }
    }

    func render(_ samples: UnsafeMutablePointer<Float>, frames: Int) {
        _ = pending.withLockIfAvailable { batch in
            for v in batch {
                if voices.count == limit { voices.removeFirst() }
                voices.append(v)
            }
            batch.removeAll(keepingCapacity: true)
        }
        samples.update(repeating: 0, count: frames)
        for i in voices.indices {
            var voice = voices[i]
            for j in 0..<frames {
                if voice.finished { break }
                samples[j] += Float(voice.next())
            }
            voices[i] = voice
        }
        voices.removeAll(where: { $0.finished })
        for i in 0..<frames {
            let x = samples[i]
            samples[i] = x / (1 + abs(x))
        }
    }
}

final class Audio {
    private let engine = AVAudioEngine()
    private let mixer = Mixer()
    private var idle: Timer?
    private var change: NSObjectProtocol?
    init() {
        let format = AVAudioFormat(standardFormatWithSampleRate: Voice.rate, channels: 1)!
        let node = AVAudioSourceNode(format: format) { [mixer] _, _, count, buffers in
            guard let data = buffers.pointee.mBuffers.mData else { return noErr }
            mixer.render(data.assumingMemoryBound(to: Float.self), frames: Int(count))
            return noErr
        }
        engine.attach(node)
        engine.connect(node, to: engine.mainMixerNode, format: format)
        engine.prepare()
        change = NotificationCenter.default.addObserver(forName: .AVAudioEngineConfigurationChange,
                                                       object: engine, queue: .main) { [weak self] _ in
            self?.engine.stop()
        }
    }
    deinit {
        idle?.invalidate()
        if let change { NotificationCenter.default.removeObserver(change) }
    }
    func play(_ sound: Sound, key: KeySize, up: Bool, volume: Double) throws {
        guard volume > 0, !(up && sound.animal) else { return }
        if !engine.isRunning { try engine.start() }
        let variation = sound.animal ? 0.88...1.13 : 0.965...1.035
        mixer.add(Voice(sound, key: key, up: up, tuning: .random(in: variation),
                        gain: volume * .random(in: 0.83...1), seed: .random(in: .min ... .max)))
        idle?.invalidate()
        let timer = Timer(timeInterval: 6, repeats: false) { [weak self] _ in self?.engine.pause() }
        idle = timer
        RunLoop.main.add(timer, forMode: .common)
    }
}
