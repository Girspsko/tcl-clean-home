# Clean home screen for TCL Google TV, with a live server panel

Turns the ad-filled home screen of a TCL Google TV into a simple menu: your apps, a clock, and one small line per home server showing CPU, temperature, free RAM and free disk space. A server that is down just says **offline**.

![Home screen](screenshots/home.jpg)

This is **not a jailbreak**. No root, no unlocked bootloader, no modified firmware. It uses Android's own USB debugging, apps are disabled rather than deleted, and one script puts everything back.

It is a small add-on to [cleanyourtv](https://github.com/Gathin23/cleanyourtv) by Gathin, which provides the home screen itself. This repository adds the server panel, settings for TCL, and an installer.

## What you get

- A home screen without ads or recommendations
- 17 TCL and Google ad, store demo and telemetry apps switched off ([the list](debloat.txt))
- A live server panel, refreshed every 3 seconds, only while the home screen is showing
- Voice, the Netflix and YouTube buttons, HDMI inputs, Chromecast and AirPlay are left alone

It does **not** remove ads inside Netflix, Disney+, YouTube or other apps.

| All apps | A server is down |
|---|---|
| ![Apps](screenshots/apps.jpg) | ![Offline](screenshots/offline.jpg) |

## Tested on

One TV: **TCL 65Q7K**, Google TV (Android 14), product `G08_4K_US`, build `UTT2.250416.001 AU16`, on Ethernet, including a power cycle. Other TCL models may differ. For other brands, start with [cleanyourtv](https://github.com/Gathin23/cleanyourtv), which has lists for many TVs.

## You need

- A Linux computer on the same network, with `git`, `docker` and `python3` (with `venv`)
- About 3 GB of free disk space for the build tools
- 15 to 20 minutes, mostly waiting for the first build

## Install

### 1. Prepare the TV

1. Open **Settings → System → About** and press OK on **Android TV OS build** 7 times.
2. Go back to **System → Developer options** and turn on **USB debugging**. Wireless debugging is not needed: on this TV, USB debugging also works over the network.
3. Note the TV's IP address in **Settings → Network & Internet**.

### 2. Download

```bash
git clone https://github.com/Girspsko/tcl-clean-home
cd tcl-clean-home
```

### 3. Server panel (optional)

On every Linux server you want to see, copy the `server-stats` folder there and run:

```bash
./install.sh "Home server" SSD=/ Storage=/mnt/storage
```

The first value is the name; the rest are disks as `Label=/mount/point`, two or three at most. Then, on your computer, list the servers:

```bash
cp servers.conf.example servers.conf
nano servers.conf
```

Without `servers.conf` the panel stays hidden.

### 4. Choose what to switch off

Read [debloat.txt](debloat.txt) and put `#` in front of anything you want to keep.

### 5. Install

```bash
TV_HOST=192.168.1.50 ./install.sh
```

Use your TV's address. When the TV asks **Allow USB debugging?**, choose **Always allow**. If the script stops because you were too slow, run it again.

To install only the home screen and leave the TV's apps alone, add `DEBLOAT=0` before `./install.sh`.

### 6. Finish

Press **Home** on the remote, then switch the TV off and on once to check that it comes back. When you are happy, **turn USB debugging off again**: it leaves a port open on your network.

## Change the apps in the main row

On the TV, hold OK on an app and choose **Add to dock**.

## Undo everything

Turn USB debugging on, then:

```bash
TV_HOST=192.168.1.50 ./uninstall.sh
```

This enables every app in `debloat.txt`, including any that were already off before.

## Good to know

- **Do not disable** `com.google.android.tungsten.setupwraith`. On many sets it owns the saved Wi-Fi network, and the TV drops off Wi-Fi without it.
- The menu opens at every power-on, even if you were on HDMI or in an app before. Press any button in the first second to stay where you were.
- Google's own home screen stays installed in the background and may flash for a moment at power-on. Disabling it breaks voice and some remote buttons on this model.
- **Holding a volume button** may move only one step. Press once, then hold.
- The stats service has no password. It is read-only and shows only load and disk space, but keep port 8799 inside your home network.
- A factory reset also brings the original TV back.

Use it at your own risk: this is a hobby project, tested on one TV, and not affiliated with TCL or Google. App names and logos in the screenshots belong to their owners.

## Credits

- [cleanyourtv](https://github.com/Gathin23/cleanyourtv) by Gathin and contributors: the home screen and tools (MIT)
- [tv-home](https://github.com/mihirgupta0900/tv-home) by Mihir Gupta: ideas and an earlier TCL list

MIT licence, see [LICENSE](LICENSE).
