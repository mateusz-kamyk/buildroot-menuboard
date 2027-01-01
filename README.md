# Menuboard firmware for Raspberry Pi 4

A Buildroot-based Linux image that turns a Raspberry Pi 4 into a two-screen
menu board. On boot the device opens one web page per HDMI output in a
full-screen browser (Weston + Cog / WPE WebKit) and keeps it running.

This repository is a fork of Buildroot 2026.02. The project files are listed
at the end; everything else is stock Buildroot
([documentation](https://buildroot.org/docs.html)).

## Features

- **Kiosk:** one browser window per HDMI output, restarted if it crashes.
- **A/B updates:** the SD card holds two copies of the system. An update is
  written to the unused copy and booted once on trial (Raspberry Pi `tryboot`).
  It becomes permanent after the new system has run for a minute; otherwise
  the next reboot returns to the previous system.
- **Remote update** with swupdate: an upload page on port 8080.
- **Separate data partition** for settings, browser cache and logs, so an
  update does not touch them.
- **CI with GitHub Actions:** every pull request gets a quick syntax check, and
  a merge to `menuboard-rpi4` builds the image on a self-hosted runner.

## SD card layout

| Partition | Name       | Size  | Content                                  |
|-----------|------------|-------|------------------------------------------|
| p1        | `autoboot` | 32 MB | `autoboot.txt`: which slot to boot       |
| p2        | `boot_a`   | 64 MB | kernel and firmware, slot A              |
| p3        | `boot_b`   | 64 MB | kernel and firmware, slot B              |
| p5        | `rootfs_a` | 2 GB  | root filesystem, slot A                  |
| p6        | `rootfs_b` | 2 GB  | root filesystem, slot B                  |
| p7        | `data`     | 4 GB  | settings, cache, logs (mounted on `/data`) |

## Building

```sh
make menuboard_rpi4_defconfig
make
```

The first build compiles WPE WebKit and takes many hours. Results:

| File                          | Purpose                                    |
|-------------------------------|--------------------------------------------|
| `output/images/sdcard.img`    | full card image, for the first installation |
| `output/images/menuboard.swu` | update package                             |

## Installing and updating

**First installation:** write `output/images/sdcard.img` to an SD card. The
Raspberry Pi 4 bootloader (EEPROM) has to be from 2022-11-25 or newer.

**Update:** open `http://<device>:8080` and upload `menuboard.swu`. The device
reboots into the updated slot by itself.

## Configuration

The pages are set on the device in `/data/menuboard/menuboard.conf`:

```sh
SCREEN1_URL="https://example.org"
SCREEN2_URL="https://example.org"
```

Apply the change with:

```sh
/etc/init.d/S90menuboard restart
```

The defaults come from `board/raspberrypi/data/menuboard/menuboard.conf` and
reach a device only when the full card image is written.

## Project files

| Path                                                        | Purpose                                       |
|-------------------------------------------------------------|-----------------------------------------------|
| `configs/menuboard_rpi4_defconfig`                          | build configuration                           |
| `board/raspberrypi/genimage.cfg.in`                         | SD card layout                                |
| `board/raspberrypi/post-image.sh`                           | builds `sdcard.img` and `menuboard.swu`       |
| `board/raspberrypi/sw-description`                          | content of the update package                 |
| `board/raspberrypi/data/`                                   | initial content of the data partition         |
| `board/raspberrypi/rootfs_overlay/`                         | files added to the root filesystem            |
| `board/raspberrypi/rootfs_overlay/usr/bin/menuboard-start`  | starts the browsers on both screens           |
| `.github/workflows/check-pr.yml`                            | syntax checks for every pull request          |
| `.github/workflows/build-image.yml`                         | image build after a merge to `menuboard-rpi4` |
