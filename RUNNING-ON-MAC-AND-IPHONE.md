# Running the app from a Mac and installing it on an iPhone

How to get **Lama School** (the Flutter parent/student/teacher app, package
`lamaerp_mobile_parent`) running from source on a Mac and installed on a physical iPhone for
testing — a debug/dev install, not a TestFlight or App Store release. (For the separate .NET
MAUI app in `C:\Projects\mobile`, see that project's own `DEPLOYMENT-TestFlight.md` instead —
different codebase, different process.)

> **iOS builds require a Mac** — Xcode only runs on macOS, and Flutter's iOS toolchain needs it
> to build, sign, and install anything on an iPhone or the iOS Simulator.

---

## App identifiers (reference)

| Thing | Value |
|---|---|
| iOS bundle ID | `np.com.softwaresharktech.lamaerpMobileParent` |
| Android application ID | `np.com.softwaresharktech.lamaerp_mobile_parent` |
| Debug API host | `https://api.softwaresharktech.com.np` (dev gateway, see `lib/core/network/api_config.dart`) |
| Release API host | `https://lamaerp.com` |
| Flutter SDK constraint | `^3.14.2` (`pubspec.yaml`) — install a Flutter `stable` channel new enough to satisfy this |

Debug builds already point at the real dev gateway over HTTPS (not `localhost`), so an iPhone
needs nothing beyond a normal internet connection (Wi-Fi or cellular) to reach the backend —
no local-network setup, no IP address to configure.

---

## One-time Mac setup

### 1. Get the project onto the Mac

This repo currently has no `git remote` configured, so `git clone` won't work yet. Transfer the
project folder itself (AirDrop, a USB drive, `scp`, or set up a remote first and push/pull
normally).

> ⚠️ **Do not put the project under `~/Desktop`, `~/Documents`, or anywhere else iCloud Drive
> syncs.** iCloud continuously re-stamps build output with extended attributes
> (`com.apple.provenance`, `com.apple.FinderInfo`, …) that `codesign` rejects with
> `resource fork, Finder information, or similar detritus not allowed`. Stripping them doesn't
> help — iCloud just re-adds them mid-build. Put the project in a plain local folder instead,
> e.g. `~/dev/lamaerp-mobile-parent`.

### 2. Install Flutter

```bash
brew install --cask flutter    # or follow https://docs.flutter.dev/get-started/install/macos
flutter doctor
```

Resolve anything `flutter doctor` flags under the **Xcode** and **iOS toolchain** sections before
continuing (it will tell you exactly what's missing).

### 3. Install Xcode and accept its license

Install **Xcode** from the Mac App Store (not just the Command Line Tools — a full Xcode install
is required for device signing and installs). Then:

```bash
sudo xcode-select --switch /Applications/Xcode.app/Contents/Developer
sudo xcodebuild -license accept
sudo xcodebuild -runFirstLaunch
```

### 4. Add your Apple ID to Xcode

Xcode → Settings → **Accounts** → `+` → sign in with any Apple ID. A free personal Apple ID is
enough to install and run the app on your own iPhone for testing — no paid developer account
needed for this (see the limitations note further down). If you already have access to the
org's paid team (**SOFTWARE SHARK TECH PVT LTD**, team ID `4LGLWD23W8` — the same team the MAUI
app signs with), you can sign in with that instead for a build that doesn't expire after 7 days.

### 5. Fetch Flutter packages

```bash
cd ~/dev/lamaerp-mobile-parent
flutter pub get
```

This also generates/updates `ios/Podfile` (CocoaPods) or the Swift Package Manager manifest,
whichever this Flutter version uses — either way, nothing manual is needed here.

---

## Prepare the iPhone

1. **Enable Developer Mode** (iOS 16+, required before any locally-built app will run):
   Settings → **Privacy & Security** → scroll to **Developer Mode** → toggle on → the phone
   prompts to restart → after restart, confirm **Turn On** in the dialog that appears.
2. **Connect the iPhone to the Mac** with a data-capable USB cable (a charge-only cable won't
   show up as a device) — or see **Wireless install**, below, once you've done this at least
   once.
3. **Unlock the phone** and tap **Trust This Computer** when prompted; enter the passcode if
   asked.

---

## Run it on the iPhone

From the project folder:

```bash
flutter devices            # confirm the iPhone shows up, note its device id
flutter run -d <device-id> # builds, signs, installs, and launches with a live debug session
```

The first time you build for a physical device, Xcode needs a signing team selected — if
`flutter run` stops with a signing error, open the iOS project in Xcode and set it up there once
(subsequent `flutter run`s will reuse it):

```bash
open ios/Runner.xcworkspace   # if Podfile exists — otherwise: open ios/Runner.xcodeproj
```

In Xcode: select the **Runner** target → **Signing & Capabilities** tab → check
**Automatically manage signing** → pick your Apple ID's team from the **Team** dropdown. Then
either press **▶ Run** in Xcode (with the iPhone picked as the destination, top toolbar), or
go back to `flutter run -d <device-id>` in the terminal.

### First launch: "Untrusted Developer"

The very first time the app opens on the iPhone, iOS blocks it with an **Untrusted Developer**
alert. On the iPhone: **Settings → General → VPN & Device Management** → tap the developer
profile (your Apple ID / the org's team) → **Trust**. Reopen the app — it now launches normally.

### Making changes and re-testing

With `flutter run` still attached in the terminal:
- `r` — hot reload (fast, keeps app state)
- `R` — hot restart (slower, resets app state)
- `q` — stop

To just (re)install the latest build on the phone without attaching a debugger:

```bash
flutter install -d <device-id>
```

### Wireless install (no cable)

Once the iPhone has been connected by cable at least once: Xcode → **Window → Devices and
Simulators** → select the iPhone → check **Connect via network**. After that, `flutter devices`
and `flutter run` can find it over Wi-Fi as long as both devices are on the same network — no
cable needed for subsequent runs.

---

## Limitations of a free (non-paid) Apple ID

Installing this way with a personal, non-paid Apple ID is fine for day-to-day testing, but:

- The installed app **expires after 7 days** — reopening it after that shows "Unable to Verify
  App"; just re-run `flutter run`/`flutter install` to refresh it.
- A free account can have at most **3 apps** signed this way on a device in a rolling 7-day
  window — if you hit that limit, remove an old test app first (press-and-hold the icon → Remove
  App) or sign in with the org's paid team instead (see step 4 above), which has neither limit.

---

## Troubleshooting

| Error | Cause | Fix |
|---|---|---|
| `resource fork, Finder information, or similar detritus not allowed` | Project folder is inside an iCloud-synced location (Desktop/Documents) | Move the project to a plain local folder, e.g. `~/dev/lamaerp-mobile-parent` |
| iPhone doesn't appear in `flutter devices` / Xcode | Cable is charge-only, phone is locked, or "Trust This Computer" wasn't accepted | Use a data cable, unlock the phone, accept the trust prompt |
| "Untrusted Developer" alert on first open | Normal first-run behavior for a locally signed app | Settings → General → VPN & Device Management → Trust the developer profile |
| "Unable to Verify App" after it worked before | Free Apple ID signature expired after 7 days | Re-run `flutter run -d <device-id>` or `flutter install -d <device-id>` |
| "Maximum number of apps for free development certificates reached" | Free account's 3-app/7-day limit hit | Remove an old test app from the phone, or sign with the org's paid team instead |
| `CocoaPods not installed` / `pod install` failures | CocoaPods missing or outdated | `sudo gem install cocoapods` (or `brew install cocoapods`), then `cd ios && pod install` |
| Xcode signing error: "bundle identifier is not available" | A free personal team can't claim the production bundle ID `np.com.softwaresharktech.lamaerpMobileParent` if another team already registered it | Temporarily change the bundle identifier in Xcode (Signing & Capabilities) to something unique for local testing, e.g. append `.dev` |
| `flutter: command not found` | Flutter's `bin/` isn't on `PATH` | Add it to your shell profile, e.g. `export PATH="$PATH:/path/to/flutter/bin"`, then restart the terminal |
