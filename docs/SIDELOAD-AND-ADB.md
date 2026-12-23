# ADB & Sideloading Guide

Once wireless ADB is unlocked on your Jio STB, you can install APKs, inspect packages, and manage user apps from a PC. The stock Android package-installer UI is disabled on these boxes, so **tapping an APK file on the TV usually does nothing** — install from the PC with `adb install`.

## 1. Install ADB on your PC

Download Google's official **Android SDK Platform-Tools**, extract it, and open a terminal in that folder (or add it to `PATH`):

- Download: <https://developer.android.com/tools/releases/platform-tools>
- Verify:

```bash
adb version
```

> Avoid random "minimal ADB" bundles from file-sharing sites. Official Platform-Tools is portable and has no installer.

## 2. Find the STB's IP

The STB's DHCP address can change after a reboot or router restart. Find it using one of these:

- Your router's admin page → connected devices / DHCP client list. Look for a Jio set-top box or new MAC/device entry.
- From a PC on the same network, try mDNS discovery:

  ```bash
  adb mdns services
  ```

- On the TV, open the hidden Android settings via the USB breakout described in the [Unlock Guide](UNLOCK-GUIDE.md#usb-breakout), or check CleanYourTV's network settings.

Replace `<STB_IP>` everywhere below with that address. Never paste a real private IP or serial into a public issue/README.

## 3. Connect and verify

```bash
adb connect <STB_IP>:5555
adb devices -l
```

Approve **"Allow USB debugging?"** on the TV if prompted. You want the state to be `device`, not `offline` or `unauthorized`.

If multiple devices are listed, always target this STB explicitly:

```bash
adb -s <STB_IP>:5555 shell echo ok
```

If the connection goes stale after a router/STB restart:

```bash
adb disconnect <STB_IP>:5555
adb connect <STB_IP>:5555
adb devices -l
```

> [!CAUTION]
> Never forward port `5555` on your router to the internet. ADB is full control of the box. Keep it on your local Wi‑Fi/LAN only.

## 4. Install an APK

```bash
adb -s <STB_IP>:5555 install -r -d -g "%USERPROFILE%\Downloads\app.apk"
```

On Linux/macOS, quote the path normally: `"/home/you/Downloads/app.apk"`.

| Flag | Meaning |
|---|---|
| `-r` | Reinstall/replace an existing app, keeping its data where supported |
| `-d` | Allow version downgrade — omit this unless you actually need it |
| `-g` | Grant runtime permissions at install time, where the app declares them |

### What works on this box

- The JHSD200 v3 runs **32-bit `armeabi-v7a`** code on Android 11 (SDK 30). A modern `arm64-v8a`-only APK will fail with `INSTALL_FAILED_NO_MATCHING_ABIS`.
- APKs with `minSdk` above **30** fail with `INSTALL_FAILED_OLDER_SDK`.
- Use **legal APKs from official sources** (the app developer's site, F-Droid, GitHub releases, official stores, etc.). This repo does not link to Mod/pirated APKs.
- Some file-manager apps (e.g. X-plore, TV Bro) can be allowed to request package installs from the TV, but Jio's stock installer UI is still restricted. **Installing from the PC with ADB is the reliable path.**

Optional permission grant for a file manager/browser you trust (may vary by firmware; otherwise use **Settings → Apps → Special access → Install unknown apps**):

```bash
adb -s <STB_IP>:5555 shell appops set <package_name> REQUEST_INSTALL_PACKAGES allow
```

## 5. Verify what is installed

```bash
# Third-party packages
adb -s <STB_IP>:5555 shell pm list packages -3

# Version and update time of one package
adb -s <STB_IP>:5555 shell dumpsys package <package_name> | grep -E "versionName|lastUpdateTime"
```

Package names you may see in this guide:

| App | Package |
|---|---|
| CleanYourTV launcher | `com.gathin.tvhome` |
| MoviesBoxTV | `com.community.mbox.tv` |
| JioHotstar | `in.startv.hotstar` |
| SonyLIV | `com.jiotv.sonyliv` |
| SmartTube | `org.smarttube.stable` |
| TizenTube Cobalt | `io.gh.reisxd.tizentube.cobalt` |
| Jio voice assistant | `com.android.app.jio.voiceassist` |
| Shevery (Shizuku-compatible manager) | `com.hamondev.shevery` |

## 6. Useful read-only commands

```bash
# Current foreground app
adb -s <STB_IP>:5555 shell dumpsys activity activities | grep mResumedActivity

# Memory and storage overview
adb -s <STB_IP>:5555 shell grep -E "MemFree|MemAvailable" /proc/meminfo
adb -s <STB_IP>:5555 shell df -h /data

# Recently used tasks/packages
adb -s <STB_IP>:5555 shell dumpsys activity recents | grep -E "Recent #|affinity="

# Build and device identity
adb -s <STB_IP>:5555 shell getprop ro.build.display.id
adb -s <STB_IP>:5555 shell getprop ro.product.device
```

## 7. Stopping / uninstalling apps safely

```bash
# Stop one app you installed (closes it and interrupts playback)
adb -s <STB_IP>:5555 shell am force-stop <package_name>

# Uninstall one third-party app you installed yourself
adb -s <STB_IP>:5555 uninstall <package_name>
```

> [!WARNING]
> - **Never** use `pm uninstall` / `adb uninstall` on Jio preloads, system packages, or the stock launcher. Use the **disable-only** workflow in [debloat/README.md](../debloat/README.md); it is reversible.
> - Do **not** send `input keyevent` (Home/Back/D-pad) or `am force-stop` while someone is watching TV — it will interrupt them. `adb install -r` alone does not send key events, though updating an app can restart that app.
> - The optional [memory-clean script](MEMORY-CLEANER.md) force-stops recent apps. Run it only when the TV is idle.

## 8. Backups: keep them private

Before making changes, you can save the package list and settings locally:

```bash
adb -s <STB_IP>:5555 shell pm list packages -f > packages-before.txt
adb -s <STB_IP>:5555 shell settings list global > settings-global-before.txt
adb -s <STB_IP>:5555 shell dumpsys package > packages-dump-before.txt
```

These files can contain your **LAN IPs, Wi‑Fi SSID names, app inventory, device serials and tokens**. Keep them on your own PC and redact them before posting in an issue. This repo intentionally publishes **no** raw dumps or screenshots.

## 9. Common install errors

| Error | Likely cause / fix |
|---|---|
| `INSTALL_FAILED_NO_MATCHING_ABIS` | APK lacks 32-bit `armeabi-v7a` native libraries. |
| `INSTALL_FAILED_OLDER_SDK` | APK requires Android 12+ (SDK 31+); STB is Android 11 (SDK 30). |
| `INSTALL_FAILED_UPDATE_INCOMPATIBLE` | Existing app is signed with a different key. Uninstall only your own third-party copy, or use a matching build. |
| `INSTALL_FAILED_INSUFFICIENT_STORAGE` | Clear caches / remove unused apps; see [Memory Cleaner](MEMORY-CLEANER.md). |
| `Failure [INSTALL_CANCELED_BY_USER]` | Install confirmation was cancelled or restricted; check the TV screen and package-install permissions. |
| `adb: no devices/emulators found` | Wrong IP, STB not on network, ADB unauthorized, or another device conflict. See [Troubleshooting](TROUBLESHOOTING.md#adb). |
