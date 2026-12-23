# Troubleshooting

<a name="unlock--provisioning"></a>
## Unlock / provisioning

| Symptom | What to check |
|---|---|
| Not sure if my build is supported | Verified build: `STB-JHSD200-11.3.24`. If you are on `STB-JHSD200-11.4.5` (kernel compiled 4 Nov 2026+) or newer, this TR‑069 method is patched. Stop. |
| FerroSTB shows **SSL alert 48** / `unknown ca` | The box rejected the certificate chain — typical of patched `11.4.5+` firmware. Retrying cold boots will not help. Do not flash random firmware. |
| Pipeline never reaches **Servers Live** | Run FerroSTB as administrator, allow it through the local firewall, temporarily disable PC VPNs, confirm PC and STB are on the same non-guest router. |
| Pipeline stalls before **CWMP Inform** | Re-check: STB is on **Static** IP with **DNS 1 = PC Host LAN IP**, **DNS 2 = 0.0.0.0** (or same PC IP); incoming WAN/fiber cable is unplugged from the router; router is still powered; FerroSTB is still running. |
| No **"Allow USB debugging?"** prompt on TV | Cold power-cycle the STB (unplug 12 V for at least 5 seconds) while FerroSTB servers are live. In our run, a second cold boot was needed before the prompt appeared. |
| STB IP seems gone after switching to Static | Some builds clear fields or show a placeholder address. Enter the real STB IP and gateway manually, or use FerroSTB's upstream fallback: set the router's Primary DNS to the PC LAN IP and Secondary DNS to `0.0.0.0`, then cold-boot the STB. |
| **"Open" button missing** in the hidden settings route | At the bottom of **All apps**, enable **Show system apps** and look for a second Settings entry (`com.android.tv.settings` vs `com.android.settings`). Or use the router-DNS fallback above. |
| STB has no internet after setup | STB Wi‑Fi is probably still on Static DNS pointing at the PC. Open hidden settings via USB breakout, set Wi‑Fi **IP Settings → DHCP**, reconnect WAN/fiber, click FerroSTB **Clean Exit**, then reboot STB/router if needed. |
| ADB works now, but after reboot? | Wait for full boot, then `adb disconnect <STB_IP>:5555`, `adb connect <STB_IP>:5555`, `adb devices -l`. IP may have changed under DHCP. |

<a name="adb"></a>
## ADB

| Symptom | Fix |
|---|---|
| `adb devices` is empty | Confirm ADB is on and STB is connected to Wi‑Fi; find current STB IP from router; `adb connect <STB_IP>:5555`; check PC and STB are on the same LAN. |
| Device shows `offline` | `adb disconnect <STB_IP>:5555`, wait a second, `adb connect <STB_IP>:5555`; if still offline, `adb kill-server`, `adb start-server`, reconnect. |
| Device shows `unauthorized` | Approve the debugging prompt on the TV. If no prompt appears, toggle USB debugging in hidden developer options or reboot STB while ADB is enabled. |
| `adb: more than one device/emulator` | Always use `-s <STB_IP>:5555` after `adb`. |
| ADB used to work, now connection refused | STB IP changed (DHCP); STB rebooted and ADB did not come back; or the firmware changed/updated. Check build and network settings first. |
| I need to find the STB IP | Router DHCP client list, `adb mdns services`, or hidden STB Wi‑Fi settings. |

> Never port-forward `5555` to the internet. ADB access equals full control of the box.

## APK installation

| Error | Meaning / fix |
|---|---|
| Nothing happens when tapping an APK on TV | Jio disabled the stock package-installer UI. Install from PC with `adb install -r -d -g path/to/app.apk`. |
| `INSTALL_FAILED_NO_MATCHING_ABIS` | Box is 32-bit `armeabi-v7a`; APK only has arm64/x86 native code. Use a version with `armeabi-v7a`. |
| `INSTALL_FAILED_OLDER_SDK` | APK requires Android 12+ (SDK 31+); this box is Android 11 (SDK 30). |
| `INSTALL_FAILED_UPDATE_INCOMPATIBLE` | Signature mismatch with existing package. Uninstall only a copy you installed yourself, or get a matching-signed build. Never uninstall system/Jio packages. |
| `INSTALL_FAILED_INSUFFICIENT_STORAGE` | Free space; clear caches with [Memory Cleaner](MEMORY-CLEANER.md) or remove unused user apps. |
| `INSTALL_FAILED_VERSION_DOWNGRADE` | You used `-d`? If you want an intentional downgrade, keep `-d`; otherwise install the same/newer version. |
| App installs but crashes immediately | App may require Google Play services, arm64, Android 12+, or a TV pointer/remote-friendly UI. Not every phone APK works on Android TV 11. |
| App installed but not visible on home | CleanYourTV shows installed apps/tiles; check `pm list packages -3`, launcher settings, or hidden tiles. |

## Debloat / packages

| Symptom | Fix |
|---|---|
| `pm disable-user` says `Unknown package` / not installed | That package isn't present on your build. List installed packages with `adb shell pm list packages | grep <name>` and skip missing ones. |
| Some apps still run or relaunch after disable | Some Jio daemons (e.g. `com.jio.appoptimizer` on this family) are persistent/privileged and may keep running until reboot even after being marked disabled. Do not uninstall; reboot and recheck. |
| Something broke after disabling packages | Re-enable the package(s) with `adb shell pm enable --user 0 <pkg>` or follow [Restore & Rollback](RESTORE.md). Do not factory reset unless ADB recovery fails. |
| I disabled the stock launcher and now have no Home | Use ADB to set the stock launcher Home again — see [Restore the stock Home launcher](RESTORE.md#restore-the-stock-home-launcher). |

## Launcher / remote keys

| Symptom | Fix |
|---|---|
| Home button does nothing or loops | Ensure CleanYourTV's Home activity is selected; re-enable stock launcher and set its home activity as a rescue — see [Restore](RESTORE.md#restore-the-stock-home-launcher). Keep ADB enabled. |
| App button opens nothing | Enable CleanYourTV's `InputKeyService` accessibility service; check the package you mapped is installed; test with the **physical remote** (ADB `input keyevent` does not reach `InputKeyService`). |
| App button opens the wrong app | On the verified box, keys are `KEYCODE_F7`–`KEYCODE_F10` / scan `184`–`187` (not F14–F17). Edit `app_keys` in `config.xml`, rebuild and reinstall using upstream's script. |
| Mic button stopped working | Make sure `KEYCODE_VOICE_ASSIST:com.android.app.jio.voiceassist` is mapped and the Jio voice assistant package is enabled. |
| Launcher updated upstream and my config is gone | Config lives in `config.xml` inside the launcher build; re-apply your edits to the new upstream version and rebuild. |

## Cleanup / caches

| Symptom | Fix |
|---|---|
| `am kill-all` does not close the previous app | Expected; use `am force-stop <pkg>` for the app or run `scripts/full-clean.sh` when TV is idle. |
| `pm trim-caches` clears 0 bytes | Android 11 bug when reserved cache bytes exceed actual cache. `full-clean.sh` temporarily zeros `sys_storage_cache_max_bytes` and restores it. Verify the setting ends as `null` or its original value. |
| TV playback jumped to Home or an app closed by itself | Someone ran `am force-stop` / cleanup during playback. Don't run force-stops while someone is watching. |
| Shevery says "not running" after reboot | Start Shevery again from its app (Wireless debugging/ADB or Pairing). The Shizuku server does not survive a reboot. |

## Still stuck?

Open an issue with:

- STB model and build (`getprop ro.build.display.id`)
- What you tried and the exact error text
- **Redacted** output only — remove IPs, SSIDs, serials, tokens and personal app lists

Do **not** upload raw `dumpsys`/settings dumps, full screenshots with Wi‑Fi names, APKs, keys or firmware files.
