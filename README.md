# Ninebot Companion

Flutter application for Android and Windows with a fully isolated Demo Mode.

## Current scope

The first implementation is driven by `ninebot.json`. Demo Mode provides a realistic live dashboard without hardware. The protocol layer exposes only the documented frame shape and registers. Real-device writes remain gated until frame checksum, characteristic UUIDs, encryption handshake, model compatibility, and safe ranges are validated on hardware.

## Run

Install Flutter 3.22 or newer, then run:

```powershell
flutter pub get
flutter run -d windows
flutter run -d android
```

## Release builds

```powershell
flutter build windows --release
flutter build apk --release
```

Android BLE permissions must be reviewed in `android/app/src/main/AndroidManifest.xml` for the target SDK. Windows BLE support must be validated with the selected `flutter_blue_plus` version and the target device.

## Architecture

`UI -> Riverpod -> ScooterService -> ScooterConnection`

`DemoScooterConnection` is the default source and does not access Bluetooth. The protocol catalog is in `lib/protocol/` and mirrors only the evidence in `ninebot.json`.
