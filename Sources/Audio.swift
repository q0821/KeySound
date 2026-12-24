import AVFoundation
import Carbon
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
                samples[j] += voice.samples[voice.index] * voice.gain
                voice.index += 1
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

// All engine operations run on one worker. The input callback only submits work.
final class Audio {
    private let queue = DispatchQueue(label: "KeyQuack.playback", qos: .userInteractive)
    private lazy var output = Output()
    var report: ((Bool) -> Void)?

    func setActive(_ active: Bool) {
        queue.async {
            self.output.active = active
            if active { self.prepare() } else { self.output.engine.pause() }
        }
    }
    private func prepare() {
        do {
            if !output.engine.isRunning { try output.engine.start() }
            report?(false)
        } catch { report?(true) }
    }
    func play(_ sound: Sound, key: KeySize, up: Bool, volume: Double, preview: Bool) {
        guard volume > 0, !(up && sound.animal) else { return }
        let time = DispatchTime.now().uptimeNanoseconds
        queue.async {
            let out = self.output
            guard preview || (out.active && !IsSecureEventInputEnabled()) else { return }
            if !out.engine.isRunning { self.prepare() }
            guard out.engine.isRunning else { return }
            // Discard stale strikes after a slow device change. Never play a backlog.
            if !preview && DispatchTime.now().uptimeNanoseconds - time > 45_000_000 { return }
            let samples = out.bank.clip(sound, key, up, variant: Int.random(in: 0..<4))
            guard !samples.isEmpty else { self.report?(true); return }
            out.mixer.add(Voice(samples: samples, gain: Float(volume) * .random(in: 0.9...1)))
            if !out.active {
                out.lastPreview = time
                self.queue.asyncAfter(deadline: .now() + 1) {
                    if !out.active && out.lastPreview == time { out.engine.pause() }
                }
            }
        }
    }

    private final class Output {
        let bank = Bank()
        let engine = AVAudioEngine()
        let mixer = Mixer()
        var active = false
        var lastPreview: UInt64 = 0
        init() {
            let format = AVAudioFormat(standardFormatWithSampleRate: 48000, channels: 1)!
            let node = AVAudioSourceNode(format: format) { [mixer] _, _, count, buffers in
                guard let data = buffers.pointee.mBuffers.mData else { return noErr }
                mixer.render(data.assumingMemoryBound(to: Float.self), frames: Int(count))
                return noErr
            }
            engine.attach(node)
            engine.connect(node, to: engine.mainMixerNode, format: format)
            engine.prepare()
        }
    }
}
