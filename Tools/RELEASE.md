# macOS direct distribution

The ordinary build is a local test build. The following steps prepare a separate universal archive and keep the existing public ZIP unchanged.

## Prepare the archive

Use a Mac with Xcode, XcodeGen, the intended source revision and the appropriate audio rights. For the eight-sound edition, stage the licensed private audio as described in the README. Keep signing identities, private keys and audio outside Git. Run from the project root.

```sh
./Tools/archive.sh
```

Confirm both languages, the expected sound list and the Hardened Runtime flag in the test output. The archive is in `.build/`. Set `ARCHIVE_PATH` to a new absolute path for a second build. The initial archive has a local signature only. A private backup ending in .xcarchive.zip is produced alongside it. If a synced folder adds Finder metadata, extract that backup outside the synced folder before importing into Xcode. Never publish the archive or its debugging symbols.

## Choose one signing and submission route

### Xcode Organizer

Open the generated `.xcarchive` in Xcode Organizer. The local archive has no assigned team. Choose **Distribute App → Custom → Direct Distribution → Upload** so Xcode lets you select a team at distribution time. Select the correct personal or organization account, then choose **Manually manage signing** to use an existing Developer ID Application certificate. Check the app name, version, certificate, team and both architectures before uploading.

Wait for Apple to accept the submission. An upload confirmation or an “In Progress” status does not mean the build is notarized. In Organizer, select **Export Notarized App** when available. To check the exported app and create a ZIP, run the command below with the actual export path.

```sh
./Tools/notarize.sh --export "/absolute/path/to/KeySound.app"
```

### Developer ID and notarytool

Use a valid **Developer ID Application** identity with its private key in the login keychain, plus a notarytool keychain profile for the same team. To create a profile, run `xcrun notarytool store-credentials "KeySound"` and follow its interactive prompts. Never paste credentials into a script, GitHub or a chat.

```sh
security find-identity -v -p codesigning
export CODE_SIGN_IDENTITY="Developer ID Application: Your Name (TEAMID)"
export NOTARY_PROFILE="KeySound"
./Tools/notarize.sh --submit
```

This signs a temporary copy with Hardened Runtime and a secure timestamp, uploads the ZIP to Apple, waits for acceptance and staples the ticket to the app. Check the private receipt and any rejection log in `.build/distribution/` before retrying. If interrupted after upload, look up the submission in `xcrun notarytool history --keychain-profile "$NOTARY_PROFILE"` before uploading again.

## Verify before publishing

Both paths check the signing authority, timestamp and architectures. The final ZIP is extracted to a temporary location for signature, ticket, Gatekeeper and bilingual self-tests. Only a successful run moves the verified ZIP to `.build/distribution/` and prints its SHA-256. Test the downloaded copy on a separate Mac, including Input Monitoring, before announcing the new release. Update both READMEs, installation guides and checksums to match the new file. Keep the existing test download clearly labelled.

[Apple notarization guide](https://developer.apple.com/documentation/security/notarizing-macos-software-before-distribution) · [Developer ID certificates](https://developer.apple.com/help/account/certificates/create-developer-id-certificates/)
