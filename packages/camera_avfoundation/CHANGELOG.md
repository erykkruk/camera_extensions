# Changelog

## 1.2.3

* Requires `camera_extended_platform_interface` ^2.13.0, which has the same API as 1.2.0.
* Fixes a fatal crash (`Unsupported pixel format type`) on iPhone 17 models. Their cameras offer the lossy compressed `btp2` pixel format, which the Flutter engine cannot render, and at 12 MP and above it is the only format offered. Format selection now skips it for `ResolutionPreset.max`, for every `CameraAspectRatio` other than `ratioDefault`, and when matching `fps`. Ported from upstream `camera_avfoundation` 0.10.1 ([flutter/flutter#175828](https://github.com/flutter/flutter/issues/175828)) and extended to the aspect ratio selection of this fork.
* `ResolutionPreset.max` with the default aspect ratio no longer picks the square 4032x4032 format of the iPhone 17 front camera. Square output is still available with `CameraAspectRatio.ratio1x1`.

## 1.2.2

* No analyzer warnings on Flutter 3.50, which deprecates `package:flutter/material.dart`. Files that use no Material widgets now import `package:flutter/widgets.dart`. Files that use Material widgets keep the old import with an ignore comment, because its replacement `material_ui` requires Flutter 3.47 or newer. No API or behaviour changes, and the minimum SDK stays the same.

## 1.2.1

* Fixed iOS builds failing with Swift Package Manager, which Flutter now enables by default (`product 'camera-extended-ios' ... not found in package 'camera_extended_ios'`). `Package.swift` still used the upstream `camera_avfoundation` names and `camera_extended_ios.h` could not find its headers in the nested layout (thanks @alihassan-pixel)
* Fixed `MissingPluginException` on `startImageStream` — the native `EventChannel` was still registered as `plugins.flutter.io/camera_avfoundation/imageStream` instead of `plugins.flutter.io/camera_extended_ios/imageStream` (thanks @iamv4g)

## 1.2.0

* Version bump to match `camera_extended` 1.2.0
* Updated `camera_extended_platform_interface` dependency to ^1.2.0

## 1.1.0

* Added `takePictureAsBytes()` — captures image and returns raw bytes using AVFoundation `fileDataRepresentation` without saving to disk
* Added `FLTCapturePhotoBytesDelegate` for in-memory photo capture
* Updated Pigeon definitions and regenerated bindings

## 0.9.30

* Updated documentation and README consistency

## 0.9.29

* Version bump for pub.dev publication

## 0.9.28

* Minor bug fixes and improvements

## 0.9.27

* Updated dependency to `camera_extended_platform_interface: ^2.12.2`

## 0.9.26

* Performance improvements

## 0.9.25

* Bug fixes for aspect ratio selection

## 0.9.24

* Renamed iOS podspec and directory to `camera_extended_ios`

## 0.9.23

* Renamed library entry point to `camera_extended_ios.dart`
* Updated dependency to `camera_extended_platform_interface: ^2.12.2`

## 0.9.22+8

Fork of `camera_avfoundation` with native aspect ratio support.

### New Features

* **Native Aspect Ratio Selection** - Configure camera aspect ratio at AVFoundation level
  * Uses `AVCaptureDevice` format selection based on aspect ratio
  * Supports 16:9 and 4:3 native formats
  * Automatic fallback to 4:3 when 1:1 not available (iOS doesn't support native 1:1)

* **FormatUtils Extensions** - New utilities for aspect ratio format selection
  * `selectBestFormatForAspectRatio()` - Find best matching format
  * `targetAspectRatio()` - Get ratio value for enum
  * `formatMatchesAspectRatio()` - Check format compatibility

### Based On

Original `camera_avfoundation` version 0.9.22+8 from Flutter team.

---

## Previous Versions

See [original camera_avfoundation changelog](https://pub.dev/packages/camera_avfoundation/changelog).
