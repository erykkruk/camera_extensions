// Minimal stand-ins for the Pigeon types and the CaptureDevice protocol, so the plugin's
// FormatUtils.swift compiles on a macOS host without Flutter. Only the members FormatUtils
// reads are declared.

import AVFoundation

enum FCPPlatformCameraAspectRatio: Int {
  case ratio16x9
  case ratio4x3
  case ratio1x1
  case ratioDefault
}

enum FCPPlatformResolutionPreset: Int {
  case low
  case medium
  case high
  case veryHigh
  case ultraHigh
  case max
}

final class FCPPlatformMediaSettings {
  var framesPerSecond: NSNumber?

  init(framesPerSecond: NSNumber?) {
    self.framesPerSecond = framesPerSecond
  }
}

protocol CaptureDevice: NSObjectProtocol {
  var flutterActiveFormat: CaptureDeviceFormat { get set }
  var flutterFormats: [CaptureDeviceFormat] { get }
}
