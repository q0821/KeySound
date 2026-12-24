<img src="Artwork/KeySound.png" width="104" alt="KeySound">

# KeySound by q0821

[繁體中文](README.md) · **English**

**KeySound. Type for the fun of it.**

Tap a letter and a little dog yaps. Hit Space and a bigger dog answers. Switch to Cat and hear a complaint every time you hit Backspace.

This free Mac menu bar app also lets you type along with ducks and frogs, play piano on A, S, D, F and G, or enjoy the recorded clicks of Red, Brown and Blue switches.

**[Download KeySound 1.2.3](https://github.com/q0821/KeySound/raw/refs/heads/main/downloads/KeySound-1.2.3.zip)** · [Installation and troubleshooting](INSTALL.en.md) · [Audio credits](Resources/en.lproj/CREDITS.txt)

macOS 13 or later · Apple Silicon and Intel · Traditional Chinese and English · Free · Offline

> The 1.2.3 download includes eight sound modes, a Developer ID signature and Apple notarization. This project by q0821 was previously called KeyQuack. It is independent of the similarly named Mac App Store app. macOS may ask for Input Monitoring access again after an update.

## Get started

1. Unzip the download, move **KeySound.app** to Applications and open it.
2. Choose **Dog**, then compare **Letter** and **Space** to hear both dogs. Previews require no permissions.
3. Turn on **Typing sounds**. Click **Open Input Monitoring** and enable **KeySound** only. Quit and reopen the app if prompted.
4. Once you see **Connected**, try typing in a blank TextEdit document. Close the window to keep KeySound in the background. Click the keyboard icon in the menu bar to return.

Stuck on “Preview only” or silent after updating? See the [installation guide](INSTALL.en.md). To stop listening, switch off **Typing sounds** or click **Quit**.

## Eight sounds

| Sound | Try this |
| --- | --- |
| Dog, Cat | Eight calls each. Compare letters with larger keys, then try Backspace (⌫) and forward delete (Fn + ⌫) for different reactions. |
| Duck, Frog | Four calls each, with variations in speed, pitch and duration. During fast typing the previous animal call fades out over 12 ms. |
| Piano | Play A, S, D, F, G. Each letter row rises from left to right. Space plays C3 and Enter plays G3. Standard F1–F12 events play C4 through B4 in semitones. |
| Red, Brown, Blue | Soft, warm or clicky. Each switch has 78 recorded press and release pairs. Slowly press and release Space to hear both. |

The **Preview keys** buttons never enter or delete text. If the top row controls brightness or volume, use **Function Keys** to preview the notes. Holding a key skips auto-repeat.

## Privacy and performance

Input Monitoring lets KeySound receive keyboard events while other apps are active. It uses physical key codes, modifier flags and press or release events to select sounds. It never decodes characters, logs keystrokes or sends your input anywhere. Preferences stay on your Mac. No account, microphone or Accessibility permission is required.

KeySound preloads sounds and sends playback requests from a listen-only event tap to a background queue. It skips stale requests older than 45 ms and suppresses typing sounds during Secure Input. Setting the volume to zero only mutes playback.

## Code and audio licenses

**The [MIT License](LICENSE) covers original KeySound code and documentation only.** Keep the copyright and license notices when redistributing the software. All audio, including sounds embedded in the download, has separate terms.

- Keyboard sounds from [Mechvibes](https://mechvibes.com) · © Hai Nguyen · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). [Recordings](https://github.com/hainguyents13/mechvibes/tree/HEAD/soundpacks/keyboard) were trimmed, paired, resampled, levelled, faded and losslessly compressed.
- [Salamander Grand Piano V2](https://github.com/Tonejs/audio/tree/master/salamander) · Alexander Holm · [CC BY 3.0](https://creativecommons.org/licenses/by/3.0/). Thirteen samples were trimmed, resampled, transposed, levelled, faded and losslessly compressed.
- Animal calls were generated with [ElevenLabs](https://elevenlabs.io), edited and mixed into the free noncommercial download. No separate redistribution rights are granted. Do not extract the calls for a sound pack. Before commercial use, check [Exhibit 4](https://elevenlabs.io/creative-terms) and the plan in effect at generation, or use your own licensed sounds.

See **Credits & Licenses** in the app for [sources and modifications](Resources/en.lproj/CREDITS.txt). Each license applies to its respective material.

## Build from source

Install recent Xcode or Command Line Tools. The public source builds the three mechanical switches and piano without extra packages.

```sh
git clone https://github.com/q0821/KeySound.git
cd KeySound
./build.sh
open .build/KeySound.app
```

The script builds for your Mac, signs, tests and exports `.build/KeySound.zip`. Use `ARCHS="arm64 x86_64" ./build.sh` for a universal build. Set `CODE_SIGN_IDENTITY` if you have a signing identity. Run `.build/KeySound.app/Contents/MacOS/KeySound --self-test` without Input Monitoring access.

To include your own licensed animal calls, supply `.build/creatures.wav` before building. Use mono 24 kHz 16-bit PCM with 8 dog, 8 cat, 4 duck and 4 frog clips in that order, each padded to 8,400 frames. Update both localized credit files to match your material.
