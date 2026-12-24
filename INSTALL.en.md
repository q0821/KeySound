# Install KeySound 1.2.3

[Back to README](README.en.md) · [繁體中文](INSTALL.md)

For Apple Silicon and Intel Macs running macOS 13 or later. You can preview sounds before granting access.

> This is the GitHub build from q0821, previously called KeyQuack. Quit the older version first. If a different app has the same name, avoid overwriting it or granting it access. Use **Show App** to confirm the path.

## 1. Download and install

1. Download [KeySound-1.2.3.zip](https://github.com/q0821/KeySound/raw/refs/heads/main/downloads/KeySound-1.2.3.zip). GitHub’s **Code → Download ZIP** contains the source tree.
2. If an older copy is running, click the keyboard icon in the menu bar and choose **Quit**. Keep the previous ZIP as a backup if needed. Avoid running two copies.
3. Double-click the ZIP and drag **KeySound.app** into **Applications** in Finder. Open it there and check that the title reads **KeySound 1.2.3**.

The 1.2.3 download is signed with Developer ID and notarized by Apple. macOS may ask you to confirm opening a downloaded app. If it cannot verify the developer, reports damage or the checksum differs, stop and check the download source. Leave system protections enabled.

<details>
<summary>Check the ZIP’s SHA-256</summary>

If the ZIP is in Downloads, run this command in Terminal.

```sh
shasum -a 256 ~/Downloads/KeySound-1.2.3.zip
```

Expected for 1.2.3 — `93e8b6c49104af5d6c43292bad083472d5f94c5cb8a33596b3bdfb96d0bd3aad`. A match confirms file integrity for this build.

</details>

## 2. Preview and enable typing sounds

1. Set the app volume to about 40%. Click **Brown** and **Letter**. You should hear a sound.
2. Turn on **Typing sounds** at the top right. If you see “Preview only”, click **Open Input Monitoring**.
3. In **System Settings → Privacy & Security → Input Monitoring**, enable **KeySound**. If missing, click **+** and select the copy in Applications. Leave Dev.app and other entries alone.
4. Authenticate directly in macOS with Touch ID or your password if prompted. Choose **Quit & Reopen** or quit and relaunch KeySound yourself.
5. Once you see **Connected**, open a blank TextEdit document, type `1234` and press Backspace. Confirm you hear sounds and see `123`. Close the KeySound window and try again to check background playback.

Input Monitoring allows the app to receive keyboard events while other apps are active. KeySound uses them to select sounds and never saves what you type. Leave the switch off for previews only.

## 3. Change language or stop playback

- **Language** — KeySound follows macOS preferences. In **System Settings → General → Language & Region → Applications**, click **+**, select KeySound, choose **English** or **繁體中文** and relaunch. If listed, change its existing entry.
- **Pause** — Click the menu bar keyboard icon and turn off **Typing sounds**. Setting volume to 0% only mutes the sound.
- **Uninstall** — Quit KeySound, turn off its Input Monitoring access, then move KeySound.app to the Trash.

## Troubleshooting

| Symptom | What to check |
| --- | --- |
| Even previews are silent | Check the app volume, Mac volume and **System Settings → Sound → Output**. Test with built-in speakers if available. |
| Previews work but typing is silent | Turn on **Typing sounds**, return to KeySound and click **Check Again**. Quit and reopen if “Preview only” persists. |
| Access looks enabled after an update but the app cannot use it | Click **Show App** to locate the running copy. Quit, remove only the stale KeySound entry from Input Monitoring, add the correct copy with **+**, enable it and relaunch. |
| Connected, but some fields or keys are silent | Try a regular text document. Secure Input, auto-repeat and some brightness or volume keys may produce no sound. |
| Sounds double up or lag | Check for another running copy or typing sound utility. Compare built-in speakers with Bluetooth headphones. |
| Only four sounds appear | The default source build includes three mechanical switches and piano. Use the full download above for animal sounds. |

[Apple’s Input Monitoring guide](https://support.apple.com/en-us/guide/mac-help/mchl4cedafb6/mac) · [App language settings](https://support.apple.com/en-us/guide/mac-help/mh26684/mac)
