# Restore & Rollback

Everything in the debloat workflow is designed to be reversible. **Do not factory reset** until you have tried re-enabling packages and restoring the stock Home, because a factory reset also removes the ADB unlock.

> Keep ADB enabled until you're sure you're done. If Home breaks, ADB may be your only rescue path.

## 1. Re-enable disabled packages

See what is currently disabled:

```bash
adb -s <STB_IP>:5555 shell pm list packages -d
```

Re-enable a single package (disable includes only—there is no uninstall):

```bash
adb -s <STB_IP>:5555 shell pm enable --user 0 <package_name>
```

Examples:

```bash
adb -s <STB_IP>:5555 shell pm enable --user 0 com.jio.stbadservice
adb -s <STB_IP>:5555 shell pm enable --user 0 com.jio.store
adb -s <STB_IP>:5555 shell pm enable --user 0 com.iwedia.httpupdate
```

### Re-enable everything disabled (review first)

This PowerShell loop enables **every** package reported as disabled by `pm list packages -d`, including packages that may have been disabled before you followed this guide. Review the list first; skip anything you intentionally want to keep off.

```powershell
$device = "<STB_IP>:5555"
adb -s $device shell pm list packages -d |
  ForEach-Object { ($_ -replace '^package:', '').Trim() } |
  Where-Object { $_ } |
  ForEach-Object { adb -s $device shell pm enable --user 0 $_ }
```

Linux/macOS equivalent:

```bash
DEVICE="<STB_IP>:5555"
adb -s "$DEVICE" shell pm list packages -d | sed 's/^package://' | tr -d '\r' |
while IFS= read -r pkg; do
  [ -n "$pkg" ] && adb -s "$DEVICE" shell pm enable --user 0 "$pkg"
done
```

After enabling, verify and reboot:

```bash
adb -s <STB_IP>:5555 shell pm list packages -d
adb -s <STB_IP>:5555 reboot
```

<a name="restore-the-stock-home-launcher"></a>
## 2. Restore the stock Home launcher

If you disabled the stock launcher, set another launcher Home, or CleanYourTV fails to appear, restore the stock Jio/Iwedia launcher.

On the verified JHSD200 v3, the stock launcher package/activity is:

```text
com.iwedia.ui.rjio.launcher.reliance/com.iwedia.ui.rjio.launcher.ui.intro.IntroActivity
```

Re-enable it and set it as Home:

```bash
adb -s <STB_IP>:5555 shell pm enable --user 0 com.iwedia.ui.rjio.launcher.reliance
adb -s <STB_IP>:5555 shell cmd package set-home-activity --user 0 com.iwedia.ui.rjio.launcher.reliance/com.iwedia.ui.rjio.launcher.ui.intro.IntroActivity
adb -s <STB_IP>:5555 reboot
```

To confirm which Home activities exist on another build:

```bash
adb -s <STB_IP>:5555 shell cmd package query-activities --brief -a android.intent.action.MAIN -c android.intent.category.HOME
```

If the stock activity differs, replace the component above with the one your box reports.

> If you cannot get back into Android Home and ADB is unavailable, you may need a factory reset. That restores stock behavior but also removes the unlocked ADB access and sideloaded apps; you will have to redo the [Unlock Guide](UNLOCK-GUIDE.md).

## 3. Restore packages removed/unbound by FerroSTB

FerroSTB's own UI has an **Installed Apps → Unbound / Restore** section (its "System Package Restore" uses `cmd package install-existing`). Use that if FerroSTB unbound or removed a package.

You can also try from ADB for a package that was uninstalled for user 0 but still exists in the system image:

```bash
adb -s <STB_IP>:5555 shell cmd package install-existing --user 0 <package_name>
```

Packages that were truly erased from the system partition cannot be restored via ADB; do not try to flash random firmware to get them back.

## 4. Restore network and cleanup on the PC

If the STB has no internet or the PC still acts as DNS:

1. On the STB, open hidden settings via the USB breakout, select the Wi‑Fi network, change **IP Settings** back to **DHCP**, save, and reconnect. If Wi‑Fi misbehaves, **Forget network** and reconnect with the password.
2. Reconnect the router's **WAN/fiber cable** if it is still unplugged.
3. If you changed the router's DHCP/DNS settings, restore them to their original values.
4. In FerroSTB, click **Clean Exit** (if available) to remove its temporary firewall/DNS rules, then close it.
5. Reboot the STB and, if needed, the router.

## 5. Restore animation scales (optional)

If animation scales were set to `0` for performance, restore standard Android defaults:

```bash
adb -s <STB_IP>:5555 shell settings put global window_animation_scale 1.0
adb -s <STB_IP>:5555 shell settings put global transition_animation_scale 1.0
adb -s <STB_IP>:5555 shell settings put global animator_duration_scale 1.0
```

## 6. Factory reset (last resort)

A factory reset:

- restores Jio's stock firmware, home screen and apps;
- removes **ADB unlock** and all sideloaded apps/settings;
- may not restore anything FerroSTB freed; you must redo the unlock flow if you want ADB again;
- **cannot** unlock a patched `11.4.5+` box using this guide.

Before resetting, note the names/versions of apps you installed so you can reinstall them from official sources later. After reset, do not keep retrying old methods blindly; the unlock flow starts again from the [Unlock Guide](UNLOCK-GUIDE.md) only if your build is supported.

## 7. Uninstall a single third-party app

For an app **you installed yourself**:

```bash
adb -s <STB_IP>:5555 uninstall <package_name>
```

Never uninstall Jio preloads or system packages — use disable-only so they can be restored.
