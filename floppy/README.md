# Home assistant app (add-on): Floppy


![Version](https://img.shields.io/badge/dynamic/json?label=Version&query=%24.version&url=https%3A%2F%2Fraw.githubusercontent.com%2FDDanii%2FHA-Add-ons-by-DDanii%2Fmaster%2Ffloppy%2Fconfig.json)
![Ingress](https://img.shields.io/badge/dynamic/json?label=Ingress&query=%24.ingress&url=https%3A%2F%2Fraw.githubusercontent.com%2FDDanii%2FHA-Add-ons-by-DDanii%2Fmaster%2Ffloppy%2Fconfig.json)
![Arch](https://img.shields.io/badge/dynamic/json?color=success&label=Arch&query=%24.arch&url=https%3A%2F%2Fraw.githubusercontent.com%2FDDanii%2FHA-Add-ons-by-DDanii%2Fmaster%2Ffloppy%2Fconfig.json)

[![Builder](https://github.com/DDanii/HA-Add-ons-by-DDanii/actions/workflows/builder.yaml/badge.svg)](https://github.com/DDanii/HA-Add-ons-by-DDanii/actions/workflows/builder.yaml)
[![Lint](https://github.com/DDanii/HA-Add-ons-by-DDanii/actions/workflows/lint.yaml/badge.svg)](https://github.com/DDanii/HA-Add-ons-by-DDanii/actions/workflows/lint.yaml)

## About

[Floppy](https://github.com/dannyvfilms/Floppy) is a self-hosted media tracker and diary for everything you watch, read, play, and listen to. Log what you finish, see what to pick up next, and get a yearly recap of how you spent your time. Connect Plex, Jellyfin, Emby, Pocket Casts, or Last.fm and your history fills itself in.

It needs several start on initialization enable watchdog to do it for you.

## Backup restore

When restoring you need to turn on Database prepare migration.
(If the app already running when you turn on the config it will probably not suggest to restart the app as it is detecting it as "starting" but you need to, turning the watchdog on will make the reboot after a while.)
After that when asked for approval code, restart the app.

## Customization

After the first run in the app config folder (addon_configs/57fef649_floppy) there will be a custom.sh file in witch you can add your own commands

## Support

Create an issue on [github](https://github.com/DDanii/HA-Add-ons-by-DDanii/issues/new)
