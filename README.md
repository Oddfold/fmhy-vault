<div align="center">
  <img src="assets/icon.png" alt="FMHY" width="156">
  <h1>FMHY Vault</h1>
  <p>Browse the <a href="https://fmhy.net/">Free Media Heck Yeah</a> directory on Android.<br>Find a resource, save it to a collection and keep the directory available offline.</p>
  <p><a href="https://www.thevault.nexus/#project=fmhy-vault"><strong>Download the Android APK</strong></a> · <a href="https://www.thevault.nexus/#project=fmhy-vault">Release notes &amp; checksum</a> · <a href="#install-or-upgrade">Upgrade guide</a></p>
</div>

> **Coming from an earlier FMHY Vault installation?** The Oddfold build has a new Android package ID. Export your backup JSON first; install the new app alongside the old one and import the backup before deciding whether to uninstall the old app.

<p align="center">
  <img src="screenshots/browse.png" alt="Browse nine categories on the black Vault theme" width="31%">
  <img src="screenshots/music.png" alt="Searchable Music subcategories with resource counts" width="31%">
  <img src="screenshots/appearance.png" alt="Midnight theme with a rose accent and glow header" width="31%">
</p>

## What’s new in 2.0

**Find things faster.** Browse nine categories, search subcategories by name and sort results alphabetically. Switch between All, Recommended and Saved. Resource cards now have cleaner descriptions, recognisable logos and expandable alternate links.

**Build your own library.** Long-press a card or tap its three dots to share a link, pin it to Home or file it in a collection. Export bookmarks, pins and collections as JSON in Settings → Backup & restore.

**Make it yours.** Try Vault for a true black background, Midnight for deep blue or Material for softer colours. Mix seven accents with Wave, Glow or Plain headers. Adjust density, text size, motion and optional haptics in Settings → Appearance.

**Catch up after a sync.** Settings → What’s new compares unique links with your previous download. It shows additions, updates and removals alongside a selection of changed resources. Bookmarks survive directory removals.

**Use the tools offline.** The Base64 utility encodes and decodes on your device. Base64 is not encryption. You can browse the cached directory offline, but opening external sites needs a connection.

## Install or upgrade

1. Download the current Oddfold Android APK from [The Vault](https://www.thevault.nexus/#project=fmhy-vault). Verify the checksum when provided.
2. **Earlier installations:** export Essentials or Vault backup to a safe location and verify it. The Oddfold app installs separately from earlier versions; only uninstall the old app after confirming the imported backup.
3. Open the APK on Android and approve the installation. If prompted, allow installation from your browser or file manager for this install.
4. Connect to the internet for the first sync. Restore any Essentials or Vault backup under **Settings → Backup & restore → Import JSON**.

## Privacy

Bookmarks, settings and cached directory data stay on your device. Recently visited is off by default. Enable it in Settings → Privacy to keep the last 30 resources you open. Turning it off clears the list. Backups exclude visit history.

Sync downloads directory files from [fmhy/edit](https://github.com/fmhy/edit) on GitHub. Local icons are bundled. Choosing Online icons sends additional site domains to DuckDuckGo. Opening a resource connects to its destination.

## Development

Use Node.js 20, JDK 17, Android SDK 34 and ImageMagick. From a clean checkout run the following commands.

```sh
npm install
npx cap add android
npx cap sync android
bash scripts/prepare-android.sh
cd android
./gradlew assembleDebug
```

For browser development run `python -m http.server 8080 --directory www` from the repository root. Run `python tests/smoke.py` with Python Playwright and Chromium installed. For distribution, build with `assembleRelease` and sign the resulting APK with the same private signing identity as the previous release. Keep signing material outside the repository.

## Credits

FMHY Vault is an independent, unofficial project built with [Capacitor](https://capacitorjs.com/) and assistance from AI coding tools. It is unaffiliated with FMHY. Thanks to the FMHY community for maintaining the directory, [Lucide](www/lucide-license.txt) for interface icons and [Simple Icons](www/brands/LICENSE.md) for brand artwork. Third-party sites and trademarks belong to their owners. Follow applicable laws and service terms when using external resources.

## Oddfold Android release identity

The Android package is now `com.oddfold.fmhyvault`, with a dedicated Oddfold release signing identity. The old Android package remains separate. Export and import backups rather than uninstalling the old app before verifying the new installation.

For local Windows builds, the `.private-signing` directory holds the PKCS#12 signer and a password encrypted with Windows DPAPI. Never commit or upload either file. Keep a secure offline backup of the private key and its password; the encrypted password file is tied to this Windows account. Do not regenerate the signer for a routine update, since that would block in-place installs.

After preparing and building an unsigned Android release, run `scripts/sign-release.ps1 -UnsignedApk android/app/build/outputs/apk/release/app-release-unsigned.apk -OutputApk <new-output-file.apk>` with JDK 17 and the Android SDK available. The script aligns, signs, verifies and reports the checksum. Publish only approved, verified APKs.
