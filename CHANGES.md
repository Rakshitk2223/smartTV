# Changes made to the TV

Every change, newest last. Nothing has been disabled or uninstalled.

| Date | Change | Why | Result | Undo |
|---|---|---|---|---|
| 30 Dec 2026 | Installed Activity Launcher 2.5.1 (`de.szalkowski.activitylauncher`, from F-Droid, sha256 `6f3b0034…30dd5ee`) | Opens Android's hidden Settings screens | Works. Real Settings and About open; Developer options closes immediately | Settings > Apps > Uninstall |
| 30 Dec 2026 | Unlocked developer mode (Build, 7 presses) | Needed before Developer options can open | "You are now a developer" shown; Developer options still closes | Harmless to leave |
| 30 Dec 2026 | Installed TV Launcher 1.6.3 (`com.tvlauncher`, from F-Droid, sha256 `ec6ed936…4d5ec0d`) | Plain, low-memory home screen | Home button offers a choice between it and the KitKing launcher. KitKing launcher left installed and enabled | Settings > Apps > Uninstall |
| 30 Dec 2026 | Set TV Launcher as the Home button's default ("Always") | Use the plain home screen | Home button opens TV Launcher. After a full restart the KitKing home screen still shows first; one Home press switches | Uninstall TV Launcher, or clear its defaults in Settings > Apps |
| 30 Dec 2026 | Turned on "Kill stock launcher RAM" in TV Launcher | Free the memory the KitKing home screen holds in the background | Not measured: "100 MB+" is the app's own general estimate, not a reading from this TV. It only closes the idle background process; nothing is disabled | Switch it off in TV Launcher > About & Settings |
| 30 Dec 2026 | Pinned a shortcut to Android's real Settings (`com.android.tv.settings/.MainSettings`) on the home screen | Reach Network, Apps and Device Preferences without Activity Launcher | Works. Settings lists no "Remotes & accessories", so the TV almost certainly has no Bluetooth chip | Long-press the tile > Remove |
