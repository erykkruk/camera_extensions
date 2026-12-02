# Changelog

## 2.13.0

* Same API as 1.2.0, no code changes. The version moves past the 2.12.x releases that were published to pub.dev by mistake in December 2025, so pub.dev no longer reports this package's dependents as using an outdated version. `camera_extended`, `camera_extended_android` and `camera_extended_ios` now require `^2.13.0`, so the 2.12.x releases (which lack `takePictureAsBytes`) can never be resolved.

## 1.2.0

* Sync with upstream `camera_platform_interface` changes up to `camera` 0.12.0+1
* `VideoStabilizationMode`, `getSupportedVideoStabilizationModes()`, `setVideoStabilizationMode()`, and `getFallbackVideoStabilizationMode()` already present since prior sync

## 1.1.0

* Added `takePictureAsBytes()` to `CameraPlatform` — captures image and returns raw `Uint8List` without saving to disk
* Added `takePictureAsBytes()` method channel implementation in `MethodChannelCamera`

## 2.12.2

* Version bump for pub.dev publication

## 2.12.1

* Renamed library entry point to `camera_extended_platform_interface.dart`

## 2.12.0

Fork of `camera_platform_interface` with native aspect ratio support.

### New Features

* **CameraAspectRatio enum** - New enum for aspect ratio selection
  * `ratio16x9` - 16:9 widescreen
  * `ratio4x3` - 4:3 standard
  * `ratio1x1` - 1:1 square
  * `ratioDefault` - Camera's default ratio

* **MediaSettings.aspectRatio** - New field for configuring camera aspect ratio at sensor level

### Based On

Original `camera_platform_interface` version 2.12.0 from Flutter team.

---

## Previous Versions

See [original camera_platform_interface changelog](https://pub.dev/packages/camera_platform_interface/changelog).
