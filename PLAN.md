# Plan

## Rules

- Backup first. No changes until `scripts/backup.sh` succeeds.
- Disable, never uninstall: `pm disable-user --user 0 <package>`. Undo with `pm enable --user 0 <package>`.
- At most 10 packages at a time. After each batch, test the remote, Wi-Fi, HDMI, sound, YouTube and one streaming app, then reboot and test again.
- The owner approves each batch. Look up any package that is not recognised; do not guess.
- Log every change in `CHANGES.md`: package, reason, result.
- This repo is public. Keep IP addresses, device IDs, account names and backups out of it.

## 1. Backup

`scripts/backup.sh` saves the app list, disabled apps, settings, current home screen, memory, storage, running processes and a screenshot. `--apks` also copies the app files.

It is not a full image of the TV. That needs root. The safety net is `scripts/restore.sh`, then a factory reset from the TV's settings. Before changing anything, find the factory reset option and check that the TV's physical buttons work, in case the remote stops responding.

## 2. Measure

Record free RAM, free storage, process count, time from power-on to a usable home screen, and time to open YouTube. Repeat at the end.

Confirm the Android version, real RAM, and the name of the current home screen app.

## 3. Turn off what is not wanted

| Usually fine to disable | Ask the owner | Never disable |
|---|---|---|
| Usage tracking and ad services | Streaming apps not used | Google Play services, Services Framework, Play Store |
| Demo and shop-mode apps | Voice assistant | TV input, tuner, HDMI and source menu |
| Suggestion rows (`com.google.android.tvrecommendations`) | Casting | Remote, Bluetooth, keyboard |
| Unused brand apps | Movie Box, Playwall, Cloud TV | Settings, System UI, setup wizard, system updates |

The setup wizard (`com.google.android.tungsten.setupwraith`) is on the never list because disabling it has been [reported](https://www.ssdnodes.com/learn/debloat-android-tv-with-claude-code) to erase saved Wi-Fi and cause crash loops.

If Cloud TV turns out to be the home screen, treat it as the launcher in step 4.

## 4. New home screen

1. Install a light launcher. Candidates: [TV Launcher](https://f-droid.org/packages/com.tvlauncher) (low RAM, Android 5+), Projectivy (more features, heavier), or a tiny custom one.
2. Set it as home, reboot, and confirm the Home button opens it.
3. **Never disable the KitKing launcher (`com.kitking.geminiplusluancher`).** Another TV with the same chip got stuck on its logo once its stock launcher was off, and a factory reset did not fix it ([free-my-tv #513](https://github.com/simbasjungles/free-my-tv/issues/513), #574). Only change which launcher is the default. Leave KitKing middleware and the `com.hisilicon.*` TV packages alone too.

## 5. Tune

- Animation scales to 0.5.
- Private DNS to an ad-blocking provider. Turn it off if a streaming app misbehaves.
- Picture: turn off power saving, lower sharpness, turn off motion smoothing if present.
- Stay on 5 GHz Wi-Fi or a cable if the TV supports it.

## 6. Lock up

Turn off USB and Wireless debugging. Leaving it on gives anyone on the Wi-Fi a way to try to connect. Firmware updates can bring disabled apps back, so recheck after each one.

## Loose end

One device on the home network looked like the TV: its Wi-Fi chip is from AltoBeam, and it had one unidentified open port, 4321. Match it against the IP in the TV's settings. If it is the TV, find out which app opened that port. A likely suspect is KitKing's phone-remote app, `com.kitking.tvremote`.

## Factory menu

MENU then 1 1 4 7 on the remote opens a factory menu on this TV, but two owners found no ADB switch in it. Do not change anything in it. On similar boards, some items in that menu cause a factory reset or can brick the TV.
