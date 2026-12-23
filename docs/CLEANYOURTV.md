# CleanYourTV & Remote-Key Mapping Notes

[CleanYourTV](https://github.com/Gathin23/cleanyourtv) is an open-source (MIT) Android TV launcher by Gathin. It replaces the stock home screen with a clean launcher, without root. This repo does **not** bundle CleanYourTV's APK or source; use upstream for installs, updates and rollback. These notes record what we verified on the **Jio JHSD200 v3** with **CleanYourTV 3.7** (`com.gathin.tvhome`).

## Install the upstream way

1. Read the upstream [CleanYourTV README](https://github.com/Gathin23/cleanyourtv) and its **Quick Start** / **Doing it by hand** sections.
2. Clone upstream on your PC:

   ```bash
   git clone https://github.com/Gathin23/cleanyourtv
   ```

3. Use upstream's `launcher/build-and-install.ps1` (Windows) or `launcher/build-and-install.sh` (Linux/macOS) with your STB IP and stock launcher package. Upstream builds/installs the launcher, switches the Home activity, verifies that Home actually landed on CleanYourTV, and rolls back if it did not.

> [!IMPORTANT]
> Do not manually disable the stock Jio/Iwedia launcher before CleanYourTV is confirmed as Home. Keep ADB enabled during the switch so you can recover if the new launcher fails to appear. Upstream's handover guard exists for this reason.

## Verified Jio STB configuration

After CleanYourTV is the confirmed default Home (Home button and reboot both return to it), the verified setup included:

- 6 dock slots with the user's chosen apps; configuration lives in `launcher/app/src/main/res/values/config.xml` under `dock_apps` and `<integer name="columns">6</integer>`.
- Other third-party launchers disabled only *after* CleanYourTV was confirmed Home (optional; see `debloat/03-optional-apps.txt`).
- Live TV+, JioTV+, Prime Video, ChatBot and JioCastDialServer were optional disables in that particular setup — do not copy those unless you actually don't use them. See [debloat/README.md](../debloat/README.md).
- ADB stayed enabled and came back after a reboot.

Example dock configuration (replace packages with apps that are actually installed on your box; missing packages are skipped by the launcher):

```xml
<string-array name="dock_apps">
    <item>com.community.mbox.tv</item>
    <item>in.startv.hotstar</item>
    <item>com.jiotv.sonyliv</item>
    <item>io.gh.reisxd.tizentube.cobalt</item>
    <item>org.fdroid.fdroid</item>
    <item>com.android.tv.settings</item>
</string-array>
<integer name="columns">6</integer>
```

## Remote-control app buttons

On the verified JHSD200 v3, the physical remote's app buttons send these Linux keycodes. We confirmed this from the device keylayout:

```text
/system/usr/keylayout/Vendor_0509_Product_0111.kl
```

| Remote button | Linux keycode / Android key | Scan code |
|---|---|---:|
| Hotstar | `KEYCODE_F8` | `184` |
| Netflix | `KEYCODE_F7` | `185` |
| Voot | `KEYCODE_F9` | `186` |
| YouTube | `KEYCODE_F10` | `187` |
| Mic | `KEYCODE_VOICE_ASSIST` | — |

> Earlier attempts mapped `F14`–`F17` and did not work. The working keys on this box are **`F7`–`F10`**, with scan codes **`184`–`187`**.

### CleanYourTV `app_keys` example

Edit `launcher/app/src/main/res/values/config.xml`, rebuild and reinstall using upstream's script. This is the mapping we verified (replace target packages with the apps you actually installed):

```xml
<string-array name="app_keys" translatable="false">
    <item>KEYCODE_F8:in.startv.hotstar</item>
    <item>KEYCODE_F7:com.community.mbox.tv</item>
    <item>KEYCODE_F9:com.jiotv.sonyliv</item>
    <item>KEYCODE_F10:io.gh.reisxd.tizentube.cobalt</item>
    <item>scan:184:in.startv.hotstar</item>
    <item>scan:185:com.community.mbox.tv</item>
    <item>scan:186:com.jiotv.sonyliv</item>
    <item>scan:187:io.gh.reisxd.tizentube.cobalt</item>
    <item>KEYCODE_VOICE_ASSIST:com.android.app.jio.voiceassist</item>
</string-array>
```

Examples of package choices:

- Hotstar: `in.startv.hotstar` (JioHotstar)
- Netflix button → movies app: `com.community.mbox.tv` (MoviesBoxTV) or your preferred installed app
- Voot button → `com.jiotv.sonyliv` (SonyLIV)
- YouTube button → `io.gh.reisxd.tizentube.cobalt` (TizenTube Cobalt) or `org.smarttube.stable` (SmartTube)
- Mic: `com.android.app.jio.voiceassist` (Jio voice assistant)

### Testing tips

- Enable CleanYourTV's **`InputKeyService` accessibility service** first; upstream's installer/clean setup normally handles this, or enable it in the TV's accessibility settings.
- **Test app buttons with the physical remote.** ADB-injected key events do not reach `InputKeyService`.
- Keep another way to reach launcher settings (e.g. the Settings tile) so you can recover if you map a button to a package that is missing or disabled.
- If a button still does nothing, check the installed package name with `adb shell pm list packages` and inspect the keylayout for your build.

## Hiding JioAccount / NetVelocity tiles

Instead of disabling the Jio SSO package (don't — other Jio apps and logins need it), CleanYourTV's theme config can hide tiles. In our setup the theme JSON used:

```json
{
  "hidden_apps": [
    "com.media.jio.sso.stb",
    "com.inn.nvengineer"
  ]
}
```

This only hides the tiles from the launcher; the apps remain enabled. Upstream `tools/theme.ps1` / `tools/theme.sh` can apply a theme; see CleanYourTV's docs for the current theme format.

## If the launcher breaks

If the TV boots to a black screen, loops, or Home does nothing:

1. Connect with ADB from the PC (if ADB is still on).
2. Re-enable the stock launcher and set its home activity, then reboot. Exact commands are in [Restore & Rollback](RESTORE.md#restore-the-stock-home-launcher).
3. If ADB is unavailable, a factory reset restores stock behavior — but removes the ADB unlock. Try all ADB recovery steps first.

## Optional memory-cleaner pill

The custom memory-cleaner pill added to a local CleanYourTV build (backed by Shevery/Shizuku) is **not** part of this repo or upstream CleanYourTV. For the standalone tested equivalent, use [scripts/full-clean.sh](../scripts/full-clean.sh) and read [Memory Cleaner](MEMORY-CLEANER.md). If you use Shevery/Shizuku-powered tools, remember Shevery's server stops after an STB reboot and must be started again.
