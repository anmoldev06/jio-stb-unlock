# Unlock Guide — Jio STB JHSD200 v3

This is the exact flow we verified on a **Jio Home STB JHSD200 v3** (`franklin`) running **`STB-JHSD200-11.3.24`** / JioOS 2.0 / Android 11 (SDK 30), using **FerroSTB v1.4.0** on Windows 11.

> [!WARNING]
> **Read this before touching anything**
> - Only the userspace TR‑069 provisioning path is described. It does **not** unlock the bootloader, root the box, or flash firmware.
> - Supported here: **`STB-JHSD200-11.3.24`**. Build **`STB-JHSD200-11.4.5`** (kernel compiled 4 Nov 2026+) is **patched** and rejects this method (SSL alert 48). If your box is on `11.4.5` or newer, stop.
> - A **factory reset** restores stock behavior but removes the ADB unlock. You will have to redo this guide, and on patched firmware it may no longer work.
> - Network setup temporarily interrupts internet for every device on the router (WAN/fiber cable is unplugged). Do it when nobody is watching TV or relying on the internet.
> - Never flash random Android TV / Amlogic ROMs. [FerroSTB's upstream README](https://github.com/Ferro-Foundry/FerroSTB) warns that flashing v1 Amlogic ROMs onto v2 JioOS 2.0 boxes can hard-brick them.
> - You need your own STB, a PC on the same home Wi‑Fi/LAN, access to your router, and an empty USB flash drive.

## What you need

| Item | Notes |
|---|---|
| Jio STB | JHSD200 v3 (`franklin`) on `STB-JHSD200-11.3.24` (verified). Check **Settings → About** first. |
| PC | Windows 10/11, Linux or macOS; verified on Windows 11 with administrator rights. |
| Network | PC and STB on the **same primary home router**, not guest Wi‑Fi (guest networks isolate clients). Disable PC VPNs temporarily. |
| Empty USB flash drive | Any small FAT32 drive, used briefly to open the hidden stock Android Settings screen on the STB. |
| FerroSTB | Official release from [Ferro-Foundry/FerroSTB releases](https://github.com/Ferro-Foundry/FerroSTB/releases). Verified with **v1.4.0**. |
| ADB | Official Android SDK Platform-Tools from Google: <https://developer.android.com/tools/releases/platform-tools>. |
| Router access | To view connected clients and unplug the incoming WAN/fiber cable (or temporarily change router DNS as the upstream fallback). |

FerroSTB is a third-party open-source project (AGPL‑3.0), not part of this repo. Its UI evolves — if labels differ in a newer release, follow the upstream README, and use the values shown in FerroSTB's **"Prescribed STB Static IP Settings"** card.

## Step 1 — Download and verify FerroSTB

1. Open the official releases page: <https://github.com/Ferro-Foundry/FerroSTB/releases>.
2. Download the Windows archive for **v1.4.0** (or the current release).
3. Verify it against the release's `SHA256SUMS.txt` (for v1.4.0 Windows zip we checked `f3f4067bd06eb25e33843a0c8ba664a787a1a91e8590b9e6076147b7cfb3119a`; always compare against the official release file).
4. Extract it on the PC. Do not run copies from unofficial sites or Telegram mirrors.

<a name="usb-breakout"></a>
## Step 2 — Open the hidden STB settings via USB breakout

On the Jio STB, the normal home screen hides Android's full settings. FerroSTB's upstream guide uses the USB eject menu to reach it:

1. Insert the empty USB flash drive into the STB.
2. On the STB remote open **My Music → Settings → Eject USB**.
3. Select **Internal Storage → Apps → Settings** (the gear icon) and choose **Open**.
4. Go to **Network & Internet**, select your connected Wi‑Fi network, and open **IP Settings** (or **Advanced IP Settings**).
5. Write down the STB's current **IP address** and the router's **gateway** before changing anything.

The exact menu labels can vary slightly by build. If the **Open** button is missing or fields clear themselves, see the fallback in [Troubleshooting](TROUBLESHOOTING.md#unlock--provisioning).

## Step 3 — Launch FerroSTB and note the prescribed values

1. Right-click `ferrostb.exe` and choose **Run as administrator**.
2. Select the **Provisioner** view.
3. Note two sets of values:
   - **Host LAN IP** — your PC's LAN IP. This will become DNS 1 on the STB.
   - **Prescribed STB Static IP Settings** — the STB IP, gateway, prefix length and DNS values calculated for your subnet.
4. If FerroSTB shows a firewall or port warning, allow it on the private/local network. Do not expose anything to the internet.

## Step 4 — Set STB static network values

On the STB's Wi‑Fi **IP Settings** screen, switch from **DHCP** to **Static** and use the values shown by FerroSTB:

| Field | Value |
|---|---|
| IP address | The STB's current LAN IP (or FerroSTB's prescribed STB IP) |
| Gateway | Your router's gateway |
| Network prefix length | `24` (typical home LAN; use FerroSTB's value if different) |
| DNS 1 | Your **PC's Host LAN IP** shown in FerroSTB |
| DNS 2 | `0.0.0.0` (or the same PC LAN IP) |

Save and confirm the STB reconnects to Wi‑Fi. If the fields show placeholders or clear themselves, enter your real values manually — do not leave placeholder addresses.

## Step 5 — Isolate the WAN and start provisioning

1. Unplug the **incoming fiber/WAN cable** from your router. Keep the router powered on so the PC and STB can still talk over the local network.
2. In FerroSTB, select **JHS Series** (`JHSB200` / `JHSC200` / `JHSD200`) and click **Start Unlocking**.
3. Wait for the pipeline to show **Step 1: Servers Live**.
4. **Cold power-cycle the STB:** unplug its 12 V power barrel connector, wait at least **5 seconds**, then plug it back in.

FerroSTB will show stages for **DNS & NTP**, **CWMP Inform** and **ADB :5555**. This is the moment the STB should receive its provisioning data instead of reaching Jio's servers.

> If the pipeline fails at the certificate stage with **SSL alert 48 / unknown CA**, your build is patched (`11.4.5+`). Stop; retrying cold boots will not fix it.

## Step 6 — Approve "Allow USB debugging?" on the TV

When the prompt appears on the TV:

1. Select **Always allow from this computer**.
2. Select **OK / Allow** with the remote.

In our run the prompt did not appear on the first cold boot; one more 5-second cold power cycle — with FerroSTB still running and servers live — brought it up. After approval, FerroSTB completed the ADB `:5555` stage.

> FerroSTB v1.4.0 may also sideload **tvOS Launcher** and **Shevery**, and change/disable stock launchers, boot ads or updater services as part of its upstream setup flow. Review what it offers before clicking extra options. This repo's later CleanYourTV notes are optional.

## Step 7 — Restore internet and clean up the temporary network setup

Do this immediately after ADB is live:

1. Reconnect the **WAN/fiber cable** to the router.
2. On the STB, return to the hidden Wi‑Fi **IP Settings** and switch back from **Static** to **DHCP**. Save, and confirm the STB gets an IP and internet again.
3. In FerroSTB, click **Clean Exit** (if present) to remove its temporary firewall/DNS rules, then close it.
4. If you changed DNS settings on the router as a fallback, restore them to your normal ISP/router DNS or your preferred DNS.

> [!IMPORTANT]
> Do not leave the STB on static DNS pointing at a PC. If the PC sleeps or shuts down (or its IP changes), the STB can lose internet.

## Step 8 — Verify ADB from the PC

Open PowerShell or a terminal where `adb` is available:

```bash
adb version
adb connect <STB_IP>:5555
adb devices -l
```

Find the STB's current IP from the router's client list or with `adb mdns services`. If the TV asks for debugging authorization again, approve it.

A healthy connection shows:

```text
<STB_IP>:5555   device
```

Check the build and confirm shell works:

```bash
adb -s <STB_IP>:5555 shell getprop ro.build.display.id
adb -s <STB_IP>:5555 shell getprop ro.product.device
```

Expected on our verified box: build `STB-JHSD200-11.3.24`, device `franklin`.

### Reboot persistence test

With FerroSTB closed and the internet restored:

1. Reboot the STB normally (from the TV's power menu or `adb -s <STB_IP>:5555 reboot`).
2. Wait for it to finish booting.
3. Run:

```bash
adb disconnect <STB_IP>:5555
adb connect <STB_IP>:5555
adb devices -l
```

On the verified setup, ADB on port `5555` came back without redoing the FerroSTB process. If it does not, see [Troubleshooting](TROUBLESHOOTING.md#adb) and don't run commands blindly on an unintended device.

## Next steps

| You want to… | Go to |
|---|---|
| Install APKs / manage packages over ADB | [ADB & Sideloading](SIDELOAD-AND-ADB.md) |
| Disable ads, telemetry and unwanted preloads safely | [Debloat guide](../debloat/README.md) |
| Replace the home screen and remap remote buttons | [CleanYourTV notes](CLEANYOURTV.md) |
| Free RAM / clear app caches on Android 11 | [Memory cleaner](MEMORY-CLEANER.md) |
| Fix a problem | [Troubleshooting](TROUBLESHOOTING.md) |
| Undo changes or restore the stock launcher | [Restore & Rollback](RESTORE.md) |

## Safety checklist

- [ ] I own this STB and accept the warranty/lock risk.
- [ ] Build is `STB-JHSD200-11.3.24` (or a pre-Nov 2026 build known to work with FerroSTB); **not** `11.4.5+`.
- [ ] Nobody is watching TV during provisioning and cleanup.
- [ ] I will **not uninstall** Jio/system packages.
- [ ] I will **not disable** `com.rjil.jio.stb.commandreceiver`, `insight.tr069.client`, `com.jio.tr069client`, or `com.media.jio.sso.stb`.
- [ ] I will **not** port-forward ADB `:5555` to the internet.
- [ ] I will **not** factory reset unless I accept losing the unlock.
- [ ] STB is back on DHCP and FerroSTB has cleanly exited.

## Alternative advanced route

For a manual, more involved TR‑069/Docker flow validated on JHSD200/JHSB200 by another author, see [`kapi2800/sideload-jiostb`](https://github.com/kapi2800/sideload-jiostb). It is not required if FerroSTB works, and it is not maintained by this repo.
