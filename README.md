# Bluetooth PAN for HMG-API

An HMG-API mod that connects a compatible Gen5W head unit to a paired
phone's internet connection through Bluetooth PAN.

The APK provides paired-phone selection, manual connect/disconnect, live PAN
and network status, guarded recovery, and optional automatic reconnect. HMG-API
owns the APK, launcher entry, supervisor lifecycle, restart policy, and
persistent service log.

## Compatibility

- HMG-API 1.1.0 or newer
- Android 4.4 / Gen5W
- A stock `com.android.bluetooth.pan.PanService`

The current implementation has been tested on NEEV23 USA firmware 260507 with
HMG-API 2.0.0-alpha.1. HMG-API 1.1.0 compatibility is validated by the SDK;
on-device testing with 1.1.0 is pending. The
mod does not patch firmware files or depend on a car-specific hook map, so its
metadata does not artificially restrict it to that build.

## Install

Copy `bluetooth-pan-3.1.1.zip` into `HMGAPI/updates/` on a USB drive, insert it
after Android starts, and install it from HMG-API's Updates screen.

For an adb development install:

```sh
adb push out/packages/bluetooth-pan-3.1.1.zip /data/local/tmp/
adb shell 'hmgapid engine install /data/local/tmp/bluetooth-pan-3.1.1.zip'
adb shell 'hmgapid engine apply'
```

The phone must already be paired. Enable Bluetooth tethering on the phone, open
Bluetooth PAN from the car's app menu, choose the phone, and press Connect.

## Logs

```sh
adb shell 'hmgapid service-log bluetooth-pan pan-supervisor'
```

The service log includes the controller's state transitions, PAN calls,
Bluetooth profile messages, and Android runtime failures. It is also included
in HMG-API's normal log collection.

## Build

This repository is pinned to the HMG-API 1.1.0 SDK. With that SDK unpacked
into `$HMGAPI_SDK` and an Android SDK
in `$ANDROID_HOME`:

```sh
$HMGAPI_SDK/bin/build-mod.sh bluetooth-pan out/build/bluetooth-pan
HMGAPI_MOD_BUILD="$PWD/out/build/bluetooth-pan" sh bluetooth-pan/test.sh
HMGAPI_MOD_BUILD="$PWD/out/build/bluetooth-pan" "$HMGAPI_SDK/bin/mkmodpkg.sh" bluetooth-pan /secure/path/author.key
```

For a local test package, generate a disposable author key outside the repository.

## HMG-API design note

Most of the package maps cleanly onto HMG-API: the APK, launcher tile, service
lifecycle, restart policy, and logs are all declared resources. No hook point is
needed because the APK uses Android's existing Bluetooth APIs in its own process.

The exception is the stock PAN Android service, which ships disabled and can
only be enabled by a privileged caller. HMG-API 2.0 has no declarative,
journaled component-state resource, so this mod includes a narrow root
supervisor that enables only that component. It records the original state
before changing it and restores that state when HMG-API stops the mod. A future
core component-state declaration would be more fully in HMG-API's spirit and
would let this bridge lose root.

## License

GPL-3.0-or-later.
