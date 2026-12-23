# Memory Cleaner — Android 11 Workaround

The JHSD200 v3 has only **2 GB RAM**. Over time, streaming apps keep large JS/WASM caches and background processes alive. On Android 11 we found two surprises:

1. **`am kill-all` did not close the previous app.** YouTube/Cobalt stayed alive and resumed playback instead of restarting fresh. Running `am force-stop <package>` for running recent apps closed them, then `am kill-all` handled the rest.
2. **`pm trim-caches 999999999999` freed 0 bytes** while the reserved cache limit was larger than the actual app cache. Temporarily setting `sys_storage_cache_max_bytes` to `0` let `installd` purge the caches; the original value was then restored (on this STB it was `null`).

[`scripts/full-clean.sh`](../scripts/full-clean.sh) combines both workarounds. Its commands were verified over ADB on the JHSD200 v3 running `STB-JHSD200-11.3.24`; the packaged script also passed a mocked check for restoring both `null` and numeric cache-reserve values. Run it only when the TV is idle.

## What the script does

1. Runs `am kill-all`.
2. Reads the package names of recent tasks and, for any package still running, runs `am force-stop`.
3. Skips a small keep list:
   - `com.gathin.tvhome` (CleanYourTV launcher)
   - `com.hamondev.shevery` (Shevery/Shizuku manager)
   - `com.tvflow.tv`
   - `org.liskovsoft.androidtv.rukeyboard` (LeanKeyboard)
   - `com.android.*` (system packages)
   - `com.media.jio.sso.stb` (Jio login/SSO)
4. Saves the current `sys_storage_cache_max_bytes` value, sets it to `0`, runs `pm trim-caches 999999999999`, then restores the saved value (or deletes the setting if it was `null`).

Review the keep list before running — edit `KEEP_PACKAGES` in the script if you use different launcher/keyboard packages.

## How to run it

With ADB connected:

```bash
adb push scripts/full-clean.sh /data/local/tmp/full-clean.sh
adb -s <STB_IP>:5555 shell sh /data/local/tmp/full-clean.sh
```

Check the result:

```bash
adb -s <STB_IP>:5555 shell grep -E "MemFree|MemAvailable" /proc/meminfo
adb -s <STB_IP>:5555 shell settings get global sys_storage_cache_max_bytes
adb -s <STB_IP>:5555 shell pm list packages -3
```

In our test:

- `MemAvailable` rose from about **820 MB to 954 MB**.
- Logcat showed 89 `installd: Purging ...` lines, about **3.1 MB** of cache purged.
- `sys_storage_cache_max_bytes` was back to **`null`** afterward.
- Cobalt/YouTube, X-plore and SimpleSetup processes were gone; launcher, Shevery and the Shizuku server remained.

Your exact numbers will vary with what is running and cached.

## Safety and limits

- **Do not run this while someone is watching TV or recording.** It force-stops recent apps and can interrupt playback. It sends no key events, but it intentionally closes apps.
- This is **not** a magic RAM upgrade. Android caches are meant to be used; cleaning helps when a streaming app misbehaves or memory is tight, not as a constant background loop.
- If the script is interrupted mid-way, check the cache setting and repair it manually:

  ```bash
  adb -s <STB_IP>:5555 shell settings get global sys_storage_cache_max_bytes
  # If it is not null and not your original value:
  adb -s <STB_IP>:5555 shell settings delete global sys_storage_cache_max_bytes
  ```

- The `pm trim-caches` workaround was specific to this Android 11 build. On other builds or firmware, check whether the setting already restores properly; avoid permanently leaving the reserve at `0`.
- If `pm trim-caches` still does nothing after running the script, check logcat for `installd`/`Purging` lines or confirm the setting was restored correctly.

## Shevery / Shizuku note

Shevery (`com.hamondev.shevery`) is a Shizuku-compatible manager that can run shell-level operations (including `am force-stop` and `pm trim-caches`) when its server is running. The server **does not survive an STB reboot**: start Shevery again from its app (e.g. **Start via Wireless debugging / Wireless ADB / Pairing**) whenever you need privileged tools.

- When Shevery is off, an ordinary TV app cannot force-stop other apps or clear their app caches. A basic clean can only run ordinary app-level cleanup.
- The custom CleanYourTV "clean memory" pill + AIDL shell service in our local build is **experimental and not bundled** in this repo. The standalone `scripts/full-clean.sh` above is the tested, portable version.
- Running this script over ADB does **not** require Shevery.

## Better long-term options

- Disable known-heavy or unused preloads using [debloat/README.md](../debloat/README.md) (disable-only, reversible).
- Keep one launcher and one active streaming app; close what you aren't using.
- If memory pressure is frequent, avoid installing multiple always-on background apps.
- If a streaming app still resumes an old video after cleanup, force-stop that specific package (`adb shell am force-stop <pkg>`) or reboot the STB — don't run cleanup while someone is watching.
