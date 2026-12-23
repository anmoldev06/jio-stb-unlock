# Safe Debloat — Jio STB (JHSD200 v3)

These lists were used on a **JHSD200 v3** running `STB-JHSD200-11.3.24`. Everything is **disabled with `pm disable-user --user 0` and can be re-enabled** — nothing is uninstalled.

> [!CAUTION]
> - **Never uninstall** Jio/system packages, and never use FerroSTB's **Uninstall** buttons for system apps. Disable only.
> - Never disable packages in [`NEVER-DISABLE.txt`](NEVER-DISABLE.txt) — especially `com.rjil.jio.stb.commandreceiver`, `insight.tr069.client`, `com.jio.tr069client`, `com.media.jio.sso.stb`, remote/IR/voice packages or core Android packages.
> - Do not disable the stock launcher manually before CleanYourTV (or another launcher) is confirmed Home. Use upstream CleanYourTV's handover guard. See [../docs/CLEANYOURTV.md](../docs/CLEANYOURTV.md).
> - Blocking `com.iwedia.httpupdate` stops official firmware updates. You may lose security fixes; updates may also patch your unlock. That choice is yours.
> - Keep dumps/backups **local**. They can contain Wi‑Fi names, LAN IPs, serials and tokens. Never publish raw backups or screenshots.

## Files

| File | Packages | Notes |
|---|---:|---|
| [`01-ads-telemetry.txt`](01-ads-telemetry.txt) | 13 | Jio ads, telemetry, background daemons, Jio Store, gamepad, screensaver. Start here after reviewing. |
| [`02-jio-preloads.txt`](02-jio-preloads.txt) | 15 | Content apps (JioBeats, JioNews, MyJioTV, MyMusic, JioCloudPC, JioPay, JioCall, JioWeb, JioGames, ExploreMyRemote, Zee5, ETVWin, SunNXT, Hoichoi, FTI). Review first — skip any you or your family use. |
| [`03-optional-apps.txt`](03-optional-apps.txt) | 8 | All **commented out by default**. Uncomment only what you want to disable: OTA updater, Prime Video, ChatBot, JioCastDialServer, JioTV+, LiveTV+, tvOS Launcher, Projectivy. |
| [`NEVER-DISABLE.txt`](NEVER-DISABLE.txt) | — | Reference "do not touch" list. Do not apply. |

## Before you start

1. Connect ADB (see [../docs/SIDELOAD-AND-ADB.md](../docs/SIDELOAD-AND-ADB.md)).
2. Make a local backup of packages and settings. **Do not commit these files** — they contain private device/network data.

   ```powershell
   $adb = "adb"                       # or the full path to adb.exe
   $device = "<STB_IP>:5555"          # replace with your STB IP
   & $adb -s $device shell pm list packages -f > packages-before.txt
   & $adb -s $device shell settings list global > settings-global-before.txt
   ```

3. Read the list file you're about to apply. Remove any package you don't want disabled.

## Apply a list (Windows PowerShell)

Run from the repo root; replace `01-ads-telemetry.txt` with the list you want:

```powershell
$adb = "adb"
$device = "<STB_IP>:5555"

Get-Content .\debloat\01-ads-telemetry.txt |
  Where-Object { $_.Trim() -and -not $_.TrimStart().StartsWith("#") } |
  ForEach-Object {
    & $adb -s $device shell pm disable-user --user 0 $_.Trim()
  }
```

Linux/macOS:

```bash
DEVICE="<STB_IP>:5555"
while IFS= read -r pkg; do
  case "$pkg" in ""|\#*) continue ;; esac
  adb -s "$DEVICE" shell pm disable-user --user 0 "$pkg"
done < debloat/01-ads-telemetry.txt
```

Expected output per package: `Package <name> new state: disabled-user`.

> `03-optional-apps.txt` has every package commented out by default, so applying it as-is does nothing. Uncomment the specific lines you want first.

## Verify

```bash
adb -s <STB_IP>:5555 shell pm list packages -d
```

Inspect one package if needed:

```bash
adb -s <STB_IP>:5555 shell dumpsys package com.jio.stbadservice | grep -E "enabled=|disabledComponents"
```

Some persistent Jio daemons may keep running until a reboot even after being marked disabled. Reboot the STB (when nobody is watching) and check again. Never uninstall them.

## Undo

Re-enable a single package:

```bash
adb -s <STB_IP>:5555 shell pm enable --user 0 <package_name>
```

Re-enable all disabled packages (review the `pm list packages -d` output first) or restore the stock launcher Home — see [../docs/RESTORE.md](../docs/RESTORE.md).

## Suggested order

1. Apply `01-ads-telemetry.txt`, reboot, verify TV/remote/internet still work.
2. Review and apply `02-jio-preloads.txt` selectively (skip apps you use).
3. Replace/confirm Home with [CleanYourTV](../docs/CLEANYOURTV.md).
4. Only then uncomment optional apps/launchers in `03-optional-apps.txt` that you don't use.
5. Keep `NEVER-DISABLE.txt` untouched.
