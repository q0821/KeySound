import SwiftUI

final class Model: ObservableObject {
    private let keys = Keys()
    private let audio = Audio()
    private let prefs = UserDefaults.standard
    @Published private(set) var listening = false
    @Published private(set) var failed = false
    @Published private(set) var audioError = false
    @Published var showCredits = false
    @Published var sound = Sound(rawValue: UserDefaults.standard.string(forKey: "sound") ?? "") ?? .brown {
        didSet { prefs.set(sound.rawValue, forKey: "sound") }
    }
    @Published var volume = UserDefaults.standard.object(forKey: "volume") as? Double ?? 0.42 {
        didSet { prefs.set(volume, forKey: "volume") }
    }
    @Published var enabled = UserDefaults.standard.bool(forKey: "enabled") {
        didSet {
            prefs.set(enabled, forKey: "enabled")
            refresh()
        }
    }
    var onChange: (() -> Void)?
    init() {
        if !Sound.available.contains(sound) { sound = .brown }
        audio.report = { [weak self] failed in
            DispatchQueue.main.async { self?.audioError = failed }
        }
        keys.strike = { [weak self] key, up in self?.play(key, up: up, preview: false) }
    }
    func refresh() {
        let allowed = enabled && CGPreflightListenEventAccess()
        if !allowed { keys.stop() }
        let next = allowed && keys.start()
        if next != listening { audio.setActive(next) }
        if listening != next { listening = next }
        let unavailable = allowed && !next
        if failed != unavailable { failed = unavailable }
        onChange?()
    }
    func request() {
        if !CGPreflightListenEventAccess() {
            _ = CGRequestListenEventAccess()
            if !CGPreflightListenEventAccess(),
               let page = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_ListenEvent") {
                NSWorkspace.shared.open(page)
            }
        }
        refresh()
    }
    func play(_ key: KeySize, up: Bool = false, preview: Bool = true) {
        audio.play(sound, key: key, up: up, volume: volume, preview: preview)
    }
    private var previewSlot = 0
    func previewSmall() {
        let codes: [Int64] = [0,11,8,2]
        preview(KeySize(code: codes[previewSlot]))
        previewSlot = (previewSlot + 1) % 4
    }
    func preview(_ key: KeySize = .normal) {
        play(key)
        let choice = sound
        if choice.mechanical {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.078) { [weak self] in
                if self?.sound == choice { self?.play(key, up: true) }
            }
        }
    }
}

struct Panel: View {
    @ObservedObject var model: Model
    var body: some View {
        VStack(alignment: .leading, spacing: 15) {
            HStack(spacing: 10) {
                Image(systemName: "keyboard.fill").font(.title2)
                Text("KeySound").font(.system(size: 20, weight: .bold, design: .rounded))
                Spacer()
                Toggle(localized("Typing sounds"), isOn: $model.enabled).toggleStyle(.switch)
                    .accessibilityLabel(Text(localized("Typing sounds")))
            }
            if model.enabled && !model.listening {
                VStack(alignment: .leading, spacing: 8) {
                    Label(model.failed ? localized("Couldn’t start listening. Quit and reopen KeySound.") : localized("Preview only · Input Monitoring required"), systemImage: "exclamationmark.triangle.fill")
                        .foregroundStyle(.orange).fixedSize(horizontal: false, vertical: true)
                    Text(localized("After granting access, quit and reopen KeySound. Use “Show App” to find the correct copy in Finder."))
                        .fixedSize(horizontal: false, vertical: true)
                    Text(localized("Sounds play locally. Keystrokes are never saved.")).foregroundStyle(.secondary)
                    HStack {
                        Button(localized("Open Input Monitoring")) { model.request() }.buttonStyle(.borderedProminent)
                        Button(localized("Check Again")) { model.refresh() }
                        Button(localized("Show App")) { NSWorkspace.shared.activateFileViewerSelecting([Bundle.main.bundleURL]) }
                    }
                }.font(.callout)
            } else {
                Text(model.listening ? (model.volume > 0 ? localized("Connected · Try typing in another app") : localized("Muted · Turn up the volume")) : localized("Pick a sound to preview. Use the switch to enable typing sounds."))
                    .font(.callout).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
            }
            VStack(spacing: 9) {
                HStack(spacing: 8) {
                    cap(.red, .red, localized("Soft"))
                    cap(.brown, .brown, localized("Warm"))
                    cap(.blue, .blue, localized("Clicky"))
                    cap(.piano, .indigo, localized("Grand"))
                }
                if Sound.available.contains(.dog) {
                    HStack(spacing: 8) {
                        cap(.dog, .orange, localized("Woof"))
                        cap(.cat, .purple, localized("Meow"))
                        cap(.duck, .yellow, localized("Quack"))
                        cap(.frog, .green, localized("Ribbit"))
                    }
                }
            }
            HStack {
                Image(systemName: model.volume == 0 ? "speaker.slash" : "speaker.wave.2")
                Slider(value: $model.volume, in: 0...1, onEditingChanged: { if !$0 { model.preview() } })
                    .accessibilityLabel(Text(localized("Volume")))
                Text(model.volume, format: .percent.precision(.fractionLength(0))).monospacedDigit().frame(width: 42)
            }
            if model.audioError { Text(localized("Can’t play sounds. Check your audio output device.")).foregroundStyle(.red) }
            Divider()
            HStack {
                Text(localized("Preview keys")).font(.headline)
                Spacer()
                Text(localized("No text is entered or deleted")).foregroundStyle(.secondary).font(.caption)
            }
            HStack {
                Button(localized("Letter")) { model.previewSmall() }
                Button(localized("Space")) { model.preview(.space) }
                Button("Enter") { model.preview(.enter) }
                Button("Backspace") { model.preview(.backspace) }
                Button("Del") { model.preview(.delete) }
            }.controlSize(.small)
            HStack {
                Menu(localized("Function Keys")) {
                    ForEach(Array(KeySize.codes[62...73].enumerated()), id: \.offset) { i, code in
                        Button("F" + String(i+1)) { model.preview(KeySize(code: Int64(code))) }
                    }
                    Divider()
                    ForEach(40..<51, id: \.self) { i in
                        Button(["Esc","Tab","Shift","Control","Option","Command","Caps Lock","←","→","↓","↑"][i-40]) {
                            model.preview(KeySize(code: Int64(KeySize.codes[i])))
                        }
                    }
                }.fixedSize()
                Spacer()
                Button(localized("Credits & Licenses")) { model.showCredits = true }
                    .sheet(isPresented: $model.showCredits) {
                        VStack(alignment: .leading, spacing: 12) {
                            ScrollView {
                                Text(verbatim: licenseText)
                                    .textSelection(.enabled).frame(maxWidth: .infinity, alignment: .leading)
                            }
                            Button(localized("Done")) { model.showCredits = false }.keyboardShortcut(.defaultAction)
                        }.padding(20).frame(width: 490, height: 460)
                    }
                Button(localized("Quit")) { NSApp.terminate(nil) }.keyboardShortcut("q")
            }.controlSize(.small)
        }.padding(20).frame(width: 430)
    }

    func cap(_ choice: Sound, _ color: Color, _ subtitle: String) -> some View {
        let selected = choice == model.sound
        return Button {
            model.sound = choice
            model.previewSmall()
        } label: {
            VStack(spacing: 5) {
                HStack(spacing: 5) {
                    Image(systemName: selected ? "checkmark.circle.fill" : "circle.fill")
                        .font(.system(size: selected ? 13 : 8)).foregroundStyle(color)
                    Text(choice.title).font(.headline)
                }
                Text(subtitle).font(.caption).foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity).frame(height: 56)
            .background(selected ? color.opacity(0.14) : Color.primary.opacity(0.045), in: RoundedRectangle(cornerRadius: 10))
            .overlay(RoundedRectangle(cornerRadius: 10).stroke(selected ? color : .secondary.opacity(0.22), lineWidth: selected ? 1.6 : 0.7))
            .contentShape(Rectangle())
        }.buttonStyle(.plain).accessibilityAddTraits(selected ? .isSelected : [])
    }
}
