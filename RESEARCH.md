# What other owners did

Researched 30 Dec 2026. GitHub was the only useful source; forum pages refused to load. Each finding is one owner's report on one unit, so treat it as a lead, not a guarantee.

"Same platform" means KitKing firmware on a HiSilicon Hi3751 chip with Android 9. None of these is the VW40AQ3 itself except the first row.

## Getting ADB on

| Result | TV | What they did | Source |
|---|---|---|---|
| Developer options page crashes; ADB only via an unnamed helper | VW40AQ3, two owners | Opened Android's About page, pressed Build 7 times | [free-my-tv #513](https://github.com/simbasjungles/free-my-tv/issues/513) |
| Worked | KitKing "U.11" board, Hi3751V350 | Installed Activity Launcher, opened `com.android.tv.settings.system.development.DevelopmentActivity`, turned on USB debugging, then `adb connect <ip>:5555` | [smart-agentic-tv, docs/INSTALL.md](https://github.com/Vikhyath-thelazycoder/smart-agentic-tv) |
| Worked, with a caveat | KitKing, Hi3751V352F, 466 MB RAM, no Developer options | Used a third-party app, Telnetd (`com.waxrain.telnetd`), to start ADB over the network as root. Origin of the app not verified | [WirelessAdbDebloat](https://github.com/Tanuj-Sood/WirelessAdbDebloat) |
| Failed | HY300 projector, Hi3751V350 | Build x7 did nothing; the page said developer options are not available | [hy300-hi3751v350-debloat](https://github.com/mmgois/hy300-hi3751v350-debloat) |

On this chip family the plain "USB debugging" switch opens ADB over the network on port 5555, and there is **no "Allow this computer?" prompt**. While it is on, anything on the home Wi-Fi can connect. Turn it off when finished.

## Apps others turned off

Disabled on a same-platform TV with the home screen still working after a reboot ([WirelessAdbDebloat](https://github.com/Tanuj-Sood/WirelessAdbDebloat)):

`com.hisilicon.android.music`, `com.hisilicon.higallery`, `com.hisilicon.android.videoplayer`, `com.android.gallery3d`, `com.android.soundrecorder`, `com.android.browser`, `com.android.bips`, `com.android.traceur`, `com.android.emergency`, `com.android.simappdialog`, `com.android.onetimeinitializer`, `com.hisilicon.dlna.dmp`, `com.hisilicon.dlna.dmr`, `com.kitking.upgrade`, `com.hisilicon.explorer`

This is a starting list only. Check each package against this TV before touching it. Keep the browser and file explorer until the work is finished, since they are how apps get onto the TV without ADB.

Never disable, per the same sources: anything `com.hisilicon.tv*` (no menu and no picture without it), `com.hisilicon.rmservice` (the remote), Miracast, Bluetooth, `com.android.tv.settings`, `com.android.packageinstaller`.

Never open: apps with "factory", "test" or "AT" in the name, such as `com.kitking.autofactorytest`. On some boards opening one sets a factory flag that breaks inputs and apps. Sources disagree on `com.kitking.mbasesetting`, so leave it alone.

## Launchers

- A same-platform owner set a light launcher as home over ADB. The stock launcher still appeared at power-on until it was disabled, and after that a "Use as Home" chooser showed at every boot. No boot hang on that TV ([WirelessAdbDebloat](https://github.com/Tanuj-Sood/WirelessAdbDebloat)).
- On the VW40AQ3, a second launcher stayed the default across a restart with the KitKing launcher left enabled ([free-my-tv #513](https://github.com/simbasjungles/free-my-tv/issues/513)). That is the approach to copy.
- Stuck-at-logo reports after disabling the stock launcher are from CVTE and Newlink firmware on the same chip, not KitKing. No KitKing brick report was found, and no KitKing recovery file or key combination either, so there is no known way back from one.

## Wi-Fi and limits

- A TV on the same chip reports an AltoBeam ATBM6032X Wi-Fi chip, which is 2.4 GHz only ([atbm-wifi](https://github.com/gtxaspec/atbm-wifi)). This TV's chip maker is also AltoBeam and it lists only the 2.4 GHz network.
- A 512 MB Cloud TV stayed short of memory even after clean-up ([baron-tv](https://github.com/sethihq/baron-tv)). Expect improvement, not a transformation.
- Netflix's TV app reported "not compatible" on a same-platform TV.

## Not found

- A confirmed way to turn on ADB on the VW40AQ3 itself.
- Where the Telnetd app comes from and whether it is trustworthy.
- Any KitKing firmware file or recovery procedure.
