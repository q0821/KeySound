# Install KeyQuack 1.2.1

[Back to README](README.en.md) · [繁體中文](INSTALL.md)

For Apple Silicon and Intel Macs running macOS 13 or later. You can preview sounds before granting access.

## 1. Download and install

1. Download [KeyQuack-1.2.1.zip](https://github.com/q0821/KeyQuack/raw/refs/heads/main/downloads/KeyQuack-1.2.1.zip). GitHub’s **Code → Download ZIP** contains the source tree.
2. If an older copy is running, click the keyboard icon in the menu bar and choose **Quit**. Keep the previous ZIP as a backup if needed. Avoid running two copies.
3. Double-click the ZIP and drag **KeyQuack.app** into **Applications** in Finder. Open it there and check that the title reads **KeyQuack 1.2.1**.

**If macOS cannot verify the developer**, this build is ad hoc signed and has not been notarized by Apple. Check the source and file integrity first. Only if you trust this download, follow [Apple’s guidance](https://support.apple.com/en-us/102445) to review **Open Anyway** in **System Settings → Privacy & Security**. Stop if macOS reports malware or damage, or if the checksum differs. Leave system protections enabled.

<details>
<summary>Check the ZIP’s SHA-256</summary>

If the ZIP is in Downloads, run this command in Terminal.

```sh
shasum -a 256 ~/Downloads/KeyQuack-1.2.1.zip
```

Expected for 1.2.1 — `6dd3340060a846115d836f34bf3b8731841bc8b757d83d0e6d3b34c518896361`. A match confirms file integrity for this build. It does not replace Apple notarization.

</details>

## 2. Preview and enable typing sounds

1. Set the app volume to about 40%. Click **Brown** and **Letter**. You should hear a sound.
2. Turn on **Typing sounds** at the top right. If you see “Preview only”, click **Open Input Monitoring**.
3. In **System Settings → Privacy & Security → Input Monitoring**, enable **KeyQuack**. If missing, click **+** and select the copy in Applications. Leave Dev.app and other entries alone.
4. Authenticate directly in macOS with Touch ID or your password if prompted. Choose **Quit & Reopen** or quit and relaunch KeyQuack yourself.
5. Once you see **Connected**, open a blank TextEdit document, type `1234` and press Backspace. Confirm you hear sounds and see `123`. Close the KeyQuack window and try again to check background playback.

Input Monitoring allows the app to receive keyboard events while other apps are active. KeyQuack uses them to select sounds and never saves what you type. Leave the switch off for previews only.

## 3. Change language or stop playback

- **Language** — KeyQuack follows macOS preferences. In **System Settings → General → Language & Region → Applications**, click **+**, select KeyQuack, choose **English** or **繁體中文** and relaunch. If listed, change its existing entry.
- **Pause** — Click the menu bar keyboard icon and turn off **Typing sounds**. Setting volume to 0% only mutes the sound.
- **Uninstall** — Quit KeyQuack, turn off its Input Monitoring access, then move KeyQuack.app to the Trash.

## Troubleshooting

| Symptom | What to check |
| --- | --- |
| Even previews are silent | Check the app volume, Mac volume and **System Settings → Sound → Output**. Test with built-in speakers if available. |
| Previews work but typing is silent | Turn on **Typing sounds**, return to KeyQuack and click **Check Again**. Quit and reopen if “Preview only” persists. |
| Access looks enabled after an update but the app cannot use it | Click **Show App** to locate the running copy. Quit, remove only the stale KeyQuack entry from Input Monitoring, add the correct copy with **+**, enable it and relaunch. |
| Connected, but some fields or keys are silent | Try a regular text document. Secure Input, auto-repeat and some brightness or volume keys may produce no sound. |
| Sounds double up or lag | Check for another running copy or typing sound utility. Compare built-in speakers with Bluetooth headphones. |
| Only four sounds appear | The default source build includes three mechanical switches and piano. Use the full download above for animal sounds. |

[Apple’s Input Monitoring guide](https://support.apple.com/en-us/guide/mac-help/mchl4cedafb6/mac) · [App language settings](https://support.apple.com/en-us/guide/mac-help/mh26684/mac)
