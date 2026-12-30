# smartTV

Clean up, speed up and customise a VW (Visio World) VW40AQ3 40" Full HD TV over ADB, Android's official debugging connection.

**Status, 30 Dec 2026:** wrapped up for now. The TV has a plain home screen (TV Launcher), the panel is confirmed Full HD, and a laptop over HDMI runs at 1080p 60 Hz. What is left is the slow 2.4 GHz Wi-Fi, which a LAN cable would fix, and ADB, which is blocked. Every change is in [CHANGES.md](CHANGES.md).

ADB is blocked. The Developer options page closes as soon as it opens, the same as on two other owners' VW40AQ3 units, so the scripts cannot run yet and no backup exists. The only change on the TV so far is one installed app, Activity Launcher. See [RESEARCH.md](RESEARCH.md) for what other owners did.

What works on this TV without ADB:

- **Installing apps:** download the APK in the TV's Browser (type the full address with `http://` in front, or it becomes a web search), then open it from the Media app's file manager, in the Download folder. The Browser's own downloads screen does not work.
- **A USB mouse** works and is much easier than the remote in phone-style apps.
- **Android's real Settings:** in Activity Launcher, launch `com.android.tv.settings` > `.MainSettings`. The About page there unlocks developer mode (Build, 7 presses), and its Android version easter egg shows a "P", confirming Android 9.
- **Not working:** `.system.development.DevelopmentActivity` and Device Preferences > Developer options both close immediately, before and after unlocking developer mode.

**Run this from a personal computer only.** Do not install ADB on the office laptop.

## The TV

| | What we know | Source |
|---|---|---|
| Name on the network | `diablo` | Owner |
| Android version | Shows 14, but really Android 9 (SDK 28) with a fake version number | Another owner's ADB readout of the same firmware, `20260907173638` ([free-my-tv #513](https://github.com/simbasjungles/free-my-tv/issues/513)) |
| Chip / firmware | HiSilicon Hi3751V352E, Mali-450 GPU, KitKing firmware | Same thread; GPU from the TV's own info page |
| Home screen | KitKing launcher, `com.kitking.geminiplusluancher` | Same thread |
| Developer options | No Build row in the TV's own settings. On the other owner's unit, Android's Developer options page crashes | Owner; same thread |
| RAM / storage | Sold as 512 MB / 4 GB. Measured: 475 MB RAM with about 250 MB free at idle; 1.31 GB of app storage with about 775 MB free | [Flipkart](https://www.flipkart.com/vw-101-cm-40-inch-qled-full-hd-smart-android-tv-2026/p/itm0eced76d625e9); CPU Info app on the TV, 30 Dec 2026 |
| CPU | 4 cores at about 1 GHz, 32-bit | CPU Info app |
| Screen | The panel is Full HD: a single-pixel test pattern sent at 1920x1080 over HDMI showed clean, even lines. Android itself draws apps at 1280x720 and the TV stretches that | Test pattern from the laptop, 30 Dec 2026; CPU Info app |
| HDMI input | Works at 1920x1080, 60 Hz. The TV's self-description (EDID) is generic and prefers a broken 1080p 33 Hz mode, so set 60 Hz on the source | Read over HDMI with `edid-decode` |
| Bluetooth | The TV reports Bluetooth and Bluetooth LE as present, but Settings shows no Bluetooth menu. Not yet tested | CPU Info app; owner |
| Play Store | Listed as present | [Smartprix](https://www.smartprix.com/tvs/vw-spectra-series-40-inch-full-hd-smart-qled-ppd1ypbq3a00) |
| Preinstalled extras | "Cloud TV", "Playwall & Movie Box" | [manuals.plus](https://manuals.plus/asin/B0GXNND5DS) |
| Wi-Fi | 2.4 GHz only. The TV reports no 5 GHz support and lists only the 2.4 GHz network | CPU Info app; owner |

Expect RAM to be the limit if 512 MB is right. Every background app removed matters, and a heavy replacement home screen could make things worse.

## What is possible

| Possible | Not realistic |
|---|---|
| Turn off unwanted apps and background services | More RAM, or 4K |
| Replace the home screen with a plain one, no ads or suggestions | Installing a different operating system |
| Shorten animations, free up storage | A full firmware image backup without root |
| Block many ads with a private DNS setting | Blocking ads inside YouTube with DNS |
| Install other apps, control the TV from a computer | |

Do not root it. It can drop Netflix to standard definition ([source](https://tv.cobanov.dev/en/)).

A real example, a Mi TV on Android 9: [before](https://bhupixb.github.io/_astro/cluttered-home.CHYU0yJm_umxPs.webp), [after](https://bhupixb.github.io/_astro/minimal-launcher.DxJ7oxNb_Z2uj62W.webp), [write-up](https://bhupixb.github.io/blog/11-minimal-mitv-launcher/).

## Start here

1. **On the TV:** Settings > System (or Device Preferences) > About. Photograph the page, then press OK on "Build" seven times.
2. **On the TV:** Developer options > turn on USB debugging, and Wireless debugging if it is listed.
3. **On the TV:** Settings > Network > note the IP address.
4. **On the personal computer**, on the same Wi-Fi: install Google's [platform-tools](https://developer.android.com/tools/releases/platform-tools).
5. Connect with `adb connect <tv-ip>:5555` and accept the prompt on the TV. If Wireless debugging shows a pairing code, run `adb pair <tv-ip>:<pairing-port>` first, then `adb connect` with the port on the main Wireless debugging page.
6. Back up: `bash scripts/backup.sh <tv-ip>:<port> --apks`

Then follow [PLAN.md](PLAN.md). The scripts need bash: Mac, Linux, or Git Bash on Windows.
