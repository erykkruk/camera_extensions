// Tests for the iOS format selection in FormatUtils.swift. Run with run.sh.
//
// The checked-in RunnerTests target predates the fork's module rename and does not compile,
// so these tests build FormatUtils.swift directly with swiftc against small shims.

import AVFoundation

let btp2: FourCharCode = 1_651_798_066
let yuv: FourCharCode = kCVPixelFormatType_420YpCbCr8BiPlanarVideoRange
let bgra: FourCharCode = kCVPixelFormatType_32BGRA

final class FakeFrameRateRange: NSObject, FrameRateRange {
  let minFrameRate: Float64
  let maxFrameRate: Float64

  init(min: Float64, max: Float64) {
    minFrameRate = min
    maxFrameRate = max
  }
}

final class FakeFormat: NSObject, CaptureDeviceFormat {
  let formatDescription: CMFormatDescription
  var flutterVideoSupportedFrameRateRanges: [FrameRateRange]
  let label: String

  var avFormat: AVCaptureDevice.Format {
    preconditionFailure("avFormat is not available in tests")
  }

  init(_ label: String, subType: FourCharCode, width: Int32, height: Int32, maxFps: Float64 = 30) {
    var description: CMVideoFormatDescription?
    CMVideoFormatDescriptionCreate(
      allocator: kCFAllocatorDefault, codecType: subType, width: width, height: height,
      extensions: nil, formatDescriptionOut: &description)
    formatDescription = description!
    flutterVideoSupportedFrameRateRanges = [FakeFrameRateRange(min: 1, max: maxFps)]
    self.label = label
  }
}

final class FakeDevice: NSObject, CaptureDevice {
  var flutterActiveFormat: CaptureDeviceFormat
  let flutterFormats: [CaptureDeviceFormat]

  init(active: CaptureDeviceFormat, formats: [CaptureDeviceFormat]) {
    flutterActiveFormat = active
    flutterFormats = formats
  }
}

let dimensions: VideoDimensionsConverter = { format in
  CMVideoFormatDescriptionGetDimensions(format.formatDescription)
}

func label(_ format: CaptureDeviceFormat?) -> String {
  (format as? FakeFormat)?.label ?? "nil"
}

var failures = 0

func check(_ name: String, _ actual: String, _ expected: String) {
  if actual == expected {
    print("PASS \(name)")
  } else {
    failures += 1
    print("FAIL \(name): expected \(expected), got \(actual)")
  }
}

// An iPhone 17 like device: 12 MP and larger formats come only as lossy 'btp2', and the front
// Center Stage sensor offers square formats.
let iPhone17Formats: [FakeFormat] = [
  FakeFormat("btp2 8064x6048", subType: btp2, width: 8064, height: 6048),
  FakeFormat("btp2 4224x3024", subType: btp2, width: 4224, height: 3024),
  FakeFormat("yuv 4032x4032", subType: yuv, width: 4032, height: 4032),
  FakeFormat("yuv 3840x2160", subType: yuv, width: 3840, height: 2160),
  FakeFormat("yuv 1920x1440", subType: yuv, width: 1920, height: 1440),
  FakeFormat("yuv 1920x1080", subType: yuv, width: 1920, height: 1080),
]

func iPhone17Device() -> FakeDevice {
  FakeDevice(active: iPhone17Formats[5], formats: iPhone17Formats)
}

// isFormatSupportedByEngine
check(
  "isFormatSupportedByEngine rejects btp2",
  String(FormatUtils.isFormatSupportedByEngine(iPhone17Formats[0])), "false")
check(
  "isFormatSupportedByEngine accepts 420v",
  String(FormatUtils.isFormatSupportedByEngine(iPhone17Formats[3])), "true")
check(
  "isFormatSupportedByEngine accepts BGRA",
  String(
    FormatUtils.isFormatSupportedByEngine(
      FakeFormat("bgra", subType: bgra, width: 1920, height: 1080))), "true")

// highestResolutionFormat (ResolutionPreset.max with the default aspect ratio)
check(
  "max preset skips btp2 and square formats",
  label(
    FormatUtils.highestResolutionFormat(
      for: iPhone17Device(), videoDimensionsConverter: dimensions)), "yuv 3840x2160")
check(
  "max preset still picks the largest format on older devices",
  label(
    FormatUtils.highestResolutionFormat(
      for: FakeDevice(
        active: iPhone17Formats[5],
        formats: [
          FakeFormat("yuv 4032x3024", subType: yuv, width: 4032, height: 3024),
          FakeFormat("yuv 1920x1080", subType: yuv, width: 1920, height: 1080),
        ]), videoDimensionsConverter: dimensions)), "yuv 4032x3024")
check(
  "max preset returns nil when only btp2 formats exist",
  label(
    FormatUtils.highestResolutionFormat(
      for: FakeDevice(active: iPhone17Formats[0], formats: [iPhone17Formats[0]]),
      videoDimensionsConverter: dimensions)), "nil")

// selectBestFormatForAspectRatio
check(
  "4:3 skips btp2 formats",
  label(
    FormatUtils.selectBestFormatForAspectRatio(
      for: iPhone17Device(), aspectRatio: .ratio4x3, resolutionPreset: .high,
      videoDimensionsConverter: dimensions)), "yuv 1920x1440")
check(
  "16:9 picks the largest supported format",
  label(
    FormatUtils.selectBestFormatForAspectRatio(
      for: iPhone17Device(), aspectRatio: .ratio16x9, resolutionPreset: .max,
      videoDimensionsConverter: dimensions)), "yuv 3840x2160")
check(
  "1:1 keeps the native square format",
  label(
    FormatUtils.selectBestFormatForAspectRatio(
      for: iPhone17Device(), aspectRatio: .ratio1x1, resolutionPreset: .max,
      videoDimensionsConverter: dimensions)), "yuv 4032x4032")
check(
  "4:3 returns nil when only btp2 matches, so the preset fallback runs",
  label(
    FormatUtils.selectBestFormatForAspectRatio(
      for: FakeDevice(
        active: iPhone17Formats[5], formats: [iPhone17Formats[0], iPhone17Formats[5]]),
      aspectRatio: .ratio4x3, resolutionPreset: .max, videoDimensionsConverter: dimensions)),
  "nil")
check(
  "default aspect ratio returns nil",
  label(
    FormatUtils.selectBestFormatForAspectRatio(
      for: iPhone17Device(), aspectRatio: .ratioDefault, resolutionPreset: .max,
      videoDimensionsConverter: dimensions)), "nil")

// selectBestFormat (frame rate)
let slowYuv = FakeFormat("yuv 4224x3024 30fps", subType: yuv, width: 4224, height: 3024, maxFps: 30)
let fastBtp2 = FakeFormat(
  "btp2 4224x3024 60fps", subType: btp2, width: 4224, height: 3024, maxFps: 60)
let fpsDevice = FakeDevice(active: slowYuv, formats: [slowYuv, fastBtp2])
let fpsSettings = FCPPlatformMediaSettings(framesPerSecond: 60)
FormatUtils.selectBestFormat(
  for: fpsDevice, mediaSettings: fpsSettings, videoDimensionsConverter: dimensions)
check(
  "frame rate selection does not switch to btp2", label(fpsDevice.flutterActiveFormat),
  "yuv 4224x3024 30fps")
check("frame rate is clamped to the kept format", "\(fpsSettings.framesPerSecond!)", "30")

let fastYuv = FakeFormat("yuv 4224x3024 60fps", subType: yuv, width: 4224, height: 3024, maxFps: 60)
let fpsDevice2 = FakeDevice(active: slowYuv, formats: [slowYuv, fastYuv])
FormatUtils.selectBestFormat(
  for: fpsDevice2, mediaSettings: FCPPlatformMediaSettings(framesPerSecond: 60),
  videoDimensionsConverter: dimensions)
check(
  "frame rate selection still switches between supported formats",
  label(fpsDevice2.flutterActiveFormat), "yuv 4224x3024 60fps")

if failures > 0 {
  print("\(failures) test(s) failed")
  exit(1)
}
print("All FormatUtils tests passed")
