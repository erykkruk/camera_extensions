# Changelog

## 1.2.3

* Fixes the Android build of apps that turn on AGP 9 built-in Kotlin (`android.builtInKotlin=true`). The plugin applies the Kotlin Gradle Plugin only when built-in Kotlin is off (AGP 8, or AGP 9 with `android.builtInKotlin=false`), so those apps no longer fail with "The 'org.jetbrains.kotlin.android' plugin is no longer required for Kotlin support since AGP 9.0", and Flutter no longer warns that this plugin applies KGP. `jvmTarget` 17 is set through `kotlin { compilerOptions }`, or `kotlinOptions` on older Kotlin Gradle Plugin versions. No code changed.

## 1.2.2

* Requires `camera_extended_platform_interface` ^2.13.0, which has the same API as 1.2.0.
* Fixes video recording after the camera is disposed while recording, for example when the app goes to the background. `dispose` now clears the recording state, so the next `startVideoRecording` starts a new recording instead of returning silently, and the next `stopVideoRecording` completes. Ported from upstream `camera_android_camerax` 0.7.4+4 ([flutter/flutter#183880](https://github.com/flutter/flutter/issues/183880)).
* Fixes a leaked thread per photo: `takePicture` and `takePictureAsBytes` created a new single-thread executor for every capture and never shut it down. The capture callbacks now run on the main executor. Ported from upstream `camera_android_camerax` 0.7.4+5 ([flutter/flutter#190523](https://github.com/flutter/flutter/issues/190523)).

## 1.2.1

* Fixes the Android build failing with `Cannot attach type annotations` on JDK 22 and newer. The new dependency is compile-only, so nothing changes at runtime.

## 1.2.0

* Version bump to match `camera_extended` 1.2.0
* Updated `camera_extended_platform_interface` dependency to ^1.2.0

## 1.1.0

* Added `takePictureAsBytes()` — captures image and returns raw bytes using CameraX `OnImageCapturedCallback` without saving to disk
* Updated Pigeon definitions and regenerated bindings

## 0.6.29

* Updated documentation and README consistency

## 0.6.28

* Version bump for pub.dev publication

## 0.6.27

* Renamed library entry point to `camera_extended_android.dart`
* Updated dependency to `camera_extended_platform_interface: ^2.12.2`

## 0.6.26+2

Fork of `camera_android_camerax` with native aspect ratio support.

### New Features

* **Native Aspect Ratio Selection** - Configure camera aspect ratio at CameraX level
  * Uses `ResolutionSelector` with `AspectRatioStrategy`
  * Native 1:1 square support (1088x1088, 720x720, 480x480)
  * Automatic fallback to 4:3 when 1:1 not available

* **Square Format Support** - Native 1:1 formats on supported devices
  * Samsung devices: 1088x1088
  * Other devices: 720x720, 480x480

### Based On

Original `camera_android_camerax` version 0.6.26+2 from Flutter team.

---

## Previous Versions

See [original camera_android_camerax changelog](https://pub.dev/packages/camera_android_camerax/changelog).
