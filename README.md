<div align="center">

  <img src="assets/banner.svg" alt="Jio STB Unlock — ADB, sideloading, debloat and clean home guide" width="900" />

  # JIO STB UNLOCK

  **Unlock your Jio Set-Top Box over Wi‑Fi — ADB, APK sideloading, safe reversible debloat and a clean Android TV home.**

  *A verified field guide for the **JHSD200 v3 (`franklin`)** Jio Home STB on JioOS 2.0 / Android 11. No root, no flashing, nothing uninstalled.*

  [![Device](https://img.shields.io/badge/Device-JHSD200%20v3%20%7C%20franklin-0B7285?style=for-the-badge&logo=android&logoColor=white)](#compatibility)
  [![Verified firmware](https://img.shields.io/badge/Verified%20firmware-11.3.24-2B8A3E?style=for-the-badge)](#compatibility)
  [![ADB](https://img.shields.io/badge/ADB-Wi--Fi%20%3A5555-3B5BDB?style=for-the-badge)](#quick-start)
  [![Release](https://img.shields.io/badge/Release-v1.0.0-0070F3?style=for-the-badge)](https://github.com/anmoldev06/jio-stb-unlock/releases/latest)
  [![License](https://img.shields.io/badge/License-MIT-black?style=for-the-badge)](LICENSE)

  [**Quick Start**](#quick-start) • [**Release Bundle**](https://github.com/anmoldev06/jio-stb-unlock/releases/latest) • [**Unlock Guide**](docs/UNLOCK-GUIDE.md) • [**ADB & Sideloading**](docs/SIDELOAD-AND-ADB.md) • [**Debloat Lists**](debloat/) • [**CleanYourTV**](docs/CLEANYOURTV.md) • [**Troubleshooting**](docs/TROUBLESHOOTING.md) • [**Restore**](docs/RESTORE.md)

</div>

> [!WARNING]
> **Check your firmware build first.** The TR‑069 unlock flow here is verified on **`STB-JHSD200-11.3.24`** only. Newer **`STB-JHSD200-11.4.5`** (kernel compiled 4 Nov 2026 or later) rejects it with SSL alert 48. This is **not** a bootloader unlock, root, or firmware flash. A **factory reset removes the ADB unlock** and you must redo the process. Use it only on a box you own.

<a name="overview"></a>
## ⚡ Overview

Jio Set-Top Boxes ship with a locked-down home screen, disabled package-installer UI and promo/telemetry apps. On supported firmware, network ADB can be enabled through a TR‑069 provisioning step. The public, open-source tool [FerroSTB](https://github.com/Ferro-Foundry/FerroSTB) automates that step; this repo is the **sanitized playbook** we built while unlocking a **JHSD200 v3** and then sideloading apps, safely debloating, replacing the home screen and mapping remote buttons.

Everything here is **userspace and reversible**: packages are disabled with `pm disable-user --user 0`, never uninstalled; the bootloader stays locked; no firmware or keys are modified. This repository contains **no APKs, binaries, firmware, certificates or private device data** — only documentation, package lists and one tested shell script.

> [!IMPORTANT]
> Start with the [Unlock Guide](docs/UNLOCK-GUIDE.md). If you only want to install apps or manage apps afterwards, read [ADB & Sideloading](docs/SIDELOAD-AND-ADB.md). If something breaks, go straight to [Restore & Rollback](docs/RESTORE.md).

<a name="compatibility"></a>
## 📱 Compatibility

| Device / build | Status | Notes |
|---|---|---|
| **JHSD200 v3** (`franklin`), **`STB-JHSD200-11.3.24`**, JioOS 2.0, Android 11 (SDK 30), 2 GB RAM / 32 GB storage | ✅ **Verified** | Wireless ADB, sideloading, disable-only debloat, CleanYourTV 3.7, remote-key remap and the standalone clean script were tested on this box. |
| **JHSD200** `STB-JHSD200-11.4.5` (kernel compiled 4 Nov 2026+) | ❌ **Patched** | TR‑069 method rejected (SSL alert 48). No unlock is provided here for this build. |
| Other JHS / JHSC / JHSB / JMSC / JMSB models | ⚠️ **Not verified here** | Check [FerroSTB's compatibility matrix](https://github.com/Ferro-Foundry/FerroSTB) before trying anything; certificates and paths differ. |
| Root / bootloader unlock | ❌ **Not covered** | Bootloader stays locked, Verified Boot stays on. No ROM flashing. |
| Factory-reset STB | ❌ **Locked again** | Factory reset restores stock behavior and removes ADB unlock. |

To check your build, look in **Settings → About** or run `adb shell getprop ro.build.display.id` after connecting. The hidden Android settings route is in the [Unlock Guide](docs/UNLOCK-GUIDE.md).

<a name="features"></a>
## ✨ What You Get

- 🔓 **Reversible wireless ADB** — shell access over TCP `:5555`; on the verified build it survives normal cold reboots while the TR‑069 client stays intact.
- 📦 **APK sideloading from a PC** — Jio disabled the stock installer UI, so every APK is installed with `adb install -r -d -g`. The box is 32-bit (`armeabi-v7a`), so pick compatible APKs.
- 🧹 **Safe, reversible debloat** — curated package lists using `pm disable-user --user 0` only. No uninstalls, no FerroSTB "Uninstall" buttons, no bricked firmware.
- 🏠 **Clean home screen** — notes for [CleanYourTV](https://github.com/Gathin23/cleanyourtv) (MIT) with Jio STB handover and dock hints; upstream handles launcher installation and rollback.
- 🎛️ **Remote-key remap** — map the physical Hotstar / Netflix / Voot / YouTube buttons to the apps you actually use, using the verified `F7`–`F10` / scan-code mapping.
- 🧠 **Android 11 memory-clean workaround** — a tested script that closes recent apps left alive by `am kill-all` and works around `pm trim-caches` purging 0 bytes when reserved cache exceeds actual cache.
- 🧯 **Troubleshooting and restore** — fix ADB, Wi‑Fi/DHCP, package install errors, launcher loops and restore stock Home.

<a name="quick-start"></a>
## 🚀 Quick Start

> Do this when nobody is watching TV — provisioning cold-boots the STB, and cleanup can close apps. Use your **own** box and a laptop on the same home Wi‑Fi. Do **not** use guest Wi‑Fi.

1. **Check the firmware build.** If it is `STB-JHSD200-11.4.5` or newer, **stop** — this method is patched. The verified build is `STB-JHSD200-11.3.24`.

2. **Unlock with FerroSTB on a PC.** Download FerroSTB **only** from the [official FerroSTB releases](https://github.com/Ferro-Foundry/FerroSTB/releases) (we verified v1.4.0), check its checksum, run it as administrator, choose **JHS Series** and click **Start Unlocking**. Follow the full [Unlock Guide](docs/UNLOCK-GUIDE.md) for the STB static-DNS step, WAN isolation, 5-second cold power cycle and the **"Allow USB debugging?"** prompt.

3. **Restore internet and verify ADB.** Reconnect the WAN/fiber cable, switch the STB's Wi‑Fi **IP Settings back to DHCP**, use FerroSTB's **Clean Exit** if shown, and reconnect ADB from your PC:

   ```bash
   adb connect <STB_IP>:5555
   adb devices -l
   adb -s <STB_IP>:5555 install -r -d -g "path/to/app.apk"
   ```

   Replace `<STB_IP>` with the address shown in your router's client list or found with `adb mdns services`. It can change after a reboot.

4. **Optional cleanups.** Apply reviewed lists from [debloat/](debloat/), replace the home screen using the [CleanYourTV notes](docs/CLEANYOURTV.md), and use the [optional memory-clean script](docs/MEMORY-CLEANER.md) when the TV is idle.

<a name="debloat"></a>
## 🧹 Safe Debloat

Every list is a plain package list: one package name per line, `#` for comments. Apply with `pm disable-user --user 0`; undo with `pm enable --user 0`. Full commands and backup steps are in [debloat/README.md](debloat/README.md).

| File | Packages | What it covers |
|---|---:|---|
| [`01-ads-telemetry.txt`](debloat/01-ads-telemetry.txt) | 13 | Jio ads, telemetry, background daemons/task killers, Jio Store, gamepad, screensaver. Start here. |
| [`02-jio-preloads.txt`](debloat/02-jio-preloads.txt) | 15 | Jio Beats, News, MyJioTV, MyMusic, JioCloudPC, JioPay, JioCall, JioWeb, JioGames, Zee5, ETVWin, SunNXT, Hoichoi, FTI. Review first — disable only what you don't use. |
| [`03-optional-apps.txt`](debloat/03-optional-apps.txt) | 8 | Optional only, **commented out by default**: OTA updater (`com.iwedia.httpupdate`), Prime Video, ChatBot, JioCastDialServer, JioTV+, LiveTV+, tvOS Launcher, Projectivy. |
| [`NEVER-DISABLE.txt`](debloat/NEVER-DISABLE.txt) | — | Reference list of load-bearing remote, SSO and TR‑069 packages that must stay enabled. |

> [!CAUTION]
> **Never uninstall** Jio or system packages. Never use FerroSTB's **Uninstall** buttons for system apps — disable only. Never disable `com.rjil.jio.stb.commandreceiver`, `insight.tr069.client`, `com.jio.tr069client`, `com.media.jio.sso.stb`, the remote/IR/voice packages, or core Android packages. Disabling `com.iwedia.httpupdate` blocks official firmware updates; decide whether that security trade-off is acceptable for you. Keep package/settings backups **local** — they can contain Wi‑Fi names, LAN IPs, serials and tokens.

<a name="clean-home"></a>
## 🏠 Clean Home & Remote Keys

[CleanYourTV](https://github.com/Gathin23/cleanyourtv) is a separate MIT-licensed launcher by Gathin; this repo does not bundle its APK. We verified version **3.7** (`com.gathin.tvhome`) on the JHSD200 v3. Keep the stock launcher enabled until CleanYourTV is confirmed as Home, then follow upstream's handover guard. Details are in [docs/CLEANYOURTV.md](docs/CLEANYOURTV.md).

In the verified setup, the physical remote's app buttons are **Linux keycodes `184`–`187`** (`F8`, `F7`, `F9`, `F10`). CleanYourTV maps them in `launcher/app/src/main/res/values/config.xml`:

| Remote button | Key / scan code | Example target package | App |
|---|---|---|---|
| Hotstar | `KEYCODE_F8` / scan `184` | `in.startv.hotstar` | JioHotstar |
| Netflix | `KEYCODE_F7` / scan `185` | `com.community.mbox.tv` | MoviesBoxTV |
| Voot | `KEYCODE_F9` / scan `186` | `com.jiotv.sonyliv` | SonyLIV |
| YouTube | `KEYCODE_F10` / scan `187` | `io.gh.reisxd.tizentube.cobalt` or `org.smarttube.stable` | TizenTube Cobalt / SmartTube |
| Mic | `KEYCODE_VOICE_ASSIST` | `com.android.app.jio.voiceassist` | Jio voice assistant |

The keylayout we confirmed on this box is `/system/usr/keylayout/Vendor_0509_Product_0111.kl`. **Test app buttons with the physical remote** — ADB-injected keys do not reach CleanYourTV's `InputKeyService`, and that accessibility service must be enabled first.

<a name="memory-cleaner"></a>
## 🧠 Optional Memory Cleaner

The JHSD200 has 2 GB RAM. [`scripts/full-clean.sh`](scripts/full-clean.sh) is built from our verified ADB cleanup flow: it closes apps still running after `am kill-all`, then temporarily sets the storage cache reserve to `0`, runs `pm trim-caches`, and restores the setting. In our ADB test, `MemAvailable` went from about **820 MB to 954 MB**, about **3.1 MB** of app cache was purged, and `sys_storage_cache_max_bytes` came back as `null`. The packaged script also passed a mocked check for both `null` and numeric reserve restore paths.

```bash
adb push scripts/full-clean.sh /data/local/tmp/full-clean.sh
adb -s <STB_IP>:5555 shell sh /data/local/tmp/full-clean.sh
```

> [!WARNING]
> This **force-stops recent apps and purges caches** — never run it while someone is watching or recording. Read [docs/MEMORY-CLEANER.md](docs/MEMORY-CLEANER.md) before using it. CleanYourTV's custom memory-cleaner pill was a local experimental mod and is not bundled here; Shevery/Shizuku must be restarted after each STB reboot if you use Shizuku-powered tools.

<a name="architecture"></a>
## 🛠️ Repository Structure & Tech Stack

```text
jio-stb-unlock/
├── README.md
├── LICENSE
├── assets/
│   └── banner.svg
├── docs/
│   ├── UNLOCK-GUIDE.md       # FerroSTB TR-069 unlock flow on JHSD200 v3
│   ├── SIDELOAD-AND-ADB.md   # connect ADB, install APKs, safe commands
│   ├── CLEANYOURTV.md        # launcher handover, dock, remote-key mapping
│   ├── MEMORY-CLEANER.md     # Android 11 cache purge + force-stop script
│   ├── TROUBLESHOOTING.md    # common failures and fixes
│   └── RESTORE.md            # re-enable packages, stock Home, network
├── debloat/
│   ├── README.md
│   ├── 01-ads-telemetry.txt
│   ├── 02-jio-preloads.txt
│   ├── 03-optional-apps.txt
│   └── NEVER-DISABLE.txt
└── scripts/
    └── full-clean.sh
```

**Tech stack:** Markdown documentation; Android Debug Bridge (ADB); Android 11 `pm` / `am` / `settings` shell tools; FerroSTB (Rust/Slint desktop unlocker, upstream, AGPL‑3.0); CleanYourTV (Android/Java + Gradle launcher, upstream, MIT); optional Shevery/Shizuku for shell-level privileged tools. This repo has nothing to compile.

<a name="release"></a>
## 📦 Release Bundle

Prefer an offline copy? Download the [latest release](https://github.com/anmoldev06/jio-stb-unlock/releases/latest). The current release includes:

- `jio-stb-unlock-v1.0.0.zip` — README, docs, sanitized debloat lists and scripts
- `full-clean.sh` — standalone Android 11 cleanup script
- `SHA256SUMS.txt` — SHA-256 checksums for the release assets

No APKs, firmware, certificates or personal device data are included. Releases are documentation bundles, not app binaries. For APKs, use official app sources or the upstream projects.

<a name="troubleshooting"></a>
## 🧯 Troubleshooting

| Symptom | Quick answer |
|---|---|
| No "Allow USB debugging?" prompt | Re-check STB static DNS = PC LAN IP, WAN/fiber unplugged, router still on, FerroSTB servers live; cold-boot once more. |
| SSL alert 48 / unlock stalls | Your build is likely patched (`11.4.5+`). Stop retrying. |
| `adb devices` empty or `offline` | Verify the STB IP, same Wi‑Fi (not guest), approve the prompt, `adb kill-server`, then reconnect; use `-s <STB_IP>:5555` if multiple devices. |
| `INSTALL_FAILED_NO_MATCHING_ABIS` | The box is 32-bit `armeabi-v7a`; use an APK with that ABI. |
| `INSTALL_FAILED_UPDATE_INCOMPATIBLE` | Signature mismatch with an existing copy; uninstall only the app you installed yourself, or use a matching build. |
| App doesn't install when tapped on TV | Stock installer UI is disabled; always use `adb install` from a PC. |
| Remote app button opens nothing / wrong app | Enable CleanYourTV's accessibility service, check F7–F10 / scan 184–187 in the layout, test with the physical remote. |
| TV shows blank/looping Home after launcher change | Re-enable the stock launcher and set its home activity — see [docs/RESTORE.md](docs/RESTORE.md). |
| No internet after unlock | STB Wi‑Fi is probably still on static DNS pointing at your PC. Switch IP Settings back to DHCP, reconnect WAN, Clean Exit FerroSTB, reboot. |

More in [docs/TROUBLESHOOTING.md](docs/TROUBLESHOOTING.md).

<a name="restore"></a>
## 🧯 Restore & Rollback

All debloat actions are reversible with `pm enable --user 0`. The full procedure — including restoring the stock launcher as Home and restoring network settings — is in [docs/RESTORE.md](docs/RESTORE.md). Short version:

```bash
adb -s <STB_IP>:5555 shell pm enable --user 0 <package_name>
adb -s <STB_IP>:5555 shell pm list packages -d
```

A **factory reset** restores stock behavior but also removes the ADB unlock and sideloaded apps, and on patched firmware you may not be able to unlock again. Use it only as a last resort.

<a name="safety"></a>
## ⚠️ Safety & Legal

- **Your hardware, your risk.** This may void warranty or violate service terms. There is **no warranty**; a mistake can brick or lock your box.
- **No piracy or DRM circumvention.** Use legal APKs from official sources and respect app terms. This repo contains no APKs, firmware, certificates, keys or Mod APK links.
- **Never flash random firmware/ROMs.** FerroSTB's upstream docs warn that flashing v1 Amlogic ROMs onto v2 JioOS 2.0 boxes can hard-brick them.
- **Never expose ADB `:5555` to the internet.** Never port-forward it on your router. Anyone with ADB access controls the box.
- **Do not run force-stops or cleanup while someone is watching TV.** `am force-stop` closes the app and interrupts playback. `adb install -r` alone does not send Home/Back/D-pad keys.
- **Protect your private data.** Raw `dumpsys` output, package/settings backups, logcat and screenshots can contain Wi‑Fi names, passwords, LAN IPs, device serials and tokens. Keep them local; this repo deliberately excludes them.
- **Updates are a trade-off.** Blocking firmware updates protects the unlock but can leave security vulnerabilities unpatched. Updates may also patch the unlock. Decide what you want.
- **No affiliation.** Not affiliated with or endorsed by Reliance Jio, FerroSTB, CleanYourTV, Google or Android.

<a name="credits"></a>
## 📄 License & Credits

This repository's documentation and scripts are released under the [MIT License](LICENSE).

- **[FerroSTB](https://github.com/Ferro-Foundry/FerroSTB)** — userspace TR‑069 unlocker and ADB toolbox (AGPL‑3.0). Not bundled; download only from official releases.
- **[CleanYourTV](https://github.com/Gathin23/cleanyourtv)** — open-source Android TV launcher (MIT). Not bundled; see upstream for installation and restore tools.
- **Shevery / Shizuku** — optional Shizuku-compatible privileged-service manager for Android; not bundled.
- **Android** is a trademark of Google LLC. **Jio** is a trademark of Reliance Industries Ltd. All other names are property of their respective owners.

Found a mistake or a build-specific difference? Open an issue or PR — with **redacted** logs only.
