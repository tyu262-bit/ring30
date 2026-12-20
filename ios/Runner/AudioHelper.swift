import AVFoundation
import CoreMedia
import Flutter
import Foundation

/// On-device audio pipeline for Ring30 on iOS (AVFoundation only — no FFmpeg,
/// no network, nothing leaves the phone).
///
/// MethodChannel `com.tyu262.ring30/audio`:
///   * `analyze`  `{path, peakCount}` → `{durationMs, sampleRate, channels, peaks}`
///   * `export`   `{inputPath, outputPath, startMs, endMs, fadeInMs, fadeOutMs, volumeBoost}`
///                → `{outputPath, durationMs, sizeBytes}` (AAC in an `.m4r`/`.m4a` file)
///
/// iOS does not let third-party apps set the ringtone directly, so `export`
/// produces an Apple ringtone file (`.m4r`, published with the same MP4/AAC
/// container) that the Export screen hands to GarageBand through the share sheet.
final class AudioHelper {
  static let channelName = "com.tyu262.ring30/audio"

  /// Intermediate PCM format: 44.1 kHz, stereo, 32-bit float (interleaved).
  private let processSampleRate: Double = 44100
  private let processChannels = 2
  private let maxExportMs = 30_000

  private var channel: FlutterMethodChannel?

  enum AudioHelperError: LocalizedError {
    case noAudioTrack
    case unreadable
    case exportFailed(String)

    var errorDescription: String? {
      switch self {
      case .noAudioTrack:
        return "No audio track was found in this file."
      case .unreadable:
        return "The file could not be read."
      case .exportFailed(let reason):
        return reason
      }
    }
  }

  func register(with messenger: FlutterBinaryMessenger) {
    let channel = FlutterMethodChannel(name: Self.channelName, binaryMessenger: messenger)
    channel.setMethodCallHandler { [weak self] call, result in
      self?.handle(call, result: result)
    }
    self.channel = channel
  }

  // MARK: - Channel

  private func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    let args = call.arguments as? [String: Any] ?? [:]

    switch call.method {
    case "analyze":
      guard let path = args["path"] as? String else {
        result(FlutterError(code: "INVALID_ARGS", message: "path is required", details: nil))
        return
      }
      let peakCount = (args["peakCount"] as? NSNumber)?.intValue ?? 480
      Task {
        do {
          let payload = try await analyze(path: path, peakCount: peakCount)
          DispatchQueue.main.async { result(payload) }
        } catch {
          DispatchQueue.main.async {
            result(FlutterError(
              code: "ANALYZE_FAILED",
              message: error.localizedDescription,
              details: nil
            ))
          }
        }
      }

    case "export":
      guard let inputPath = args["inputPath"] as? String,
            let outputPath = args["outputPath"] as? String else {
        result(FlutterError(
          code: "INVALID_ARGS",
          message: "inputPath and outputPath are required",
          details: nil
        ))
        return
      }
      let startMs = (args["startMs"] as? NSNumber)?.intValue ?? 0
      let endMs = (args["endMs"] as? NSNumber)?.intValue ?? 0
      let fadeInMs = (args["fadeInMs"] as? NSNumber)?.intValue ?? 0
      let fadeOutMs = (args["fadeOutMs"] as? NSNumber)?.intValue ?? 0
      let volumeBoost = (args["volumeBoost"] as? NSNumber)?.doubleValue ?? 1.0

      Task {
        do {
          let payload = try await export(
            inputPath: inputPath,
            outputPath: outputPath,
            startMs: startMs,
            endMs: endMs,
            fadeInMs: fadeInMs,
            fadeOutMs: fadeOutMs,
            volumeBoost: volumeBoost
          )
          DispatchQueue.main.async { result(payload) }
        } catch {
          DispatchQueue.main.async {
            result(FlutterError(
              code: "EXPORT_FAILED",
              message: error.localizedDescription,
              details: nil
            ))
          }
        }
      }

    case "setAsRingtone", "setAsNotification":
      // Not possible on iOS: the Export screen walks the user through GarageBand.
      result("failed")

    default:
      result(FlutterMethodNotImplemented)
    }
  }

  // MARK: - Analyze

  private func analyze(path: String, peakCount: Int) async throws -> [String: Any] {
    let asset = AVURLAsset(url: URL(fileURLWithPath: path))
    let tracks = try await asset.loadTracks(withMediaType: .audio)
    guard let track = tracks.first else { throw AudioHelperError.noAudioTrack }

    let durationTime = try await asset.load(.duration)
    let durationSeconds = CMTimeGetSeconds(durationTime)
    let assetDurationMs = durationSeconds.isFinite ? Int(max(0, durationSeconds) * 1000.0) : 0

    let reader = try AVAssetReader(asset: asset)
    let output = AVAssetReaderTrackOutput(track: track, outputSettings: pcmSettings())
    output.alwaysCopiesSampleData = false
    guard reader.canAdd(output) else { throw AudioHelperError.unreadable }
    reader.add(output)
    guard reader.startReading() else { throw reader.error ?? AudioHelperError.unreadable }

    let count = max(8, min(peakCount, 4096))
    var peaks = [Float](repeating: 0, count: count)
    let totalFrames = max(1, Int(durationSeconds * processSampleRate))
    var frameCursor = 0

    while let sampleBuffer = output.copyNextSampleBuffer() {
      guard let blockBuffer = CMSampleBufferGetDataBuffer(sampleBuffer) else { continue }
      let length = CMBlockBufferGetDataLength(blockBuffer)
      let floatCount = length / MemoryLayout<Float>.size
      guard floatCount > 0 else { continue }

      var chunk = [Float](repeating: 0, count: floatCount)
      let status = chunk.withUnsafeMutableBytes { raw -> OSStatus in
        guard let base = raw.baseAddress else { return -1 }
        return CMBlockBufferCopyDataBytes(
          blockBuffer, atOffset: 0, dataLength: length, destination: base
        )
      }
      guard status == kCMBlockBufferNoErr else { continue }

      let chunkFrames = floatCount / processChannels
      for frame in 0..<chunkFrames {
        let index = frame * processChannels
        let amplitude = max(abs(chunk[index]), abs(chunk[index + 1]))
        var bucket = (frameCursor + frame) * count / totalFrames
        if bucket < 0 { bucket = 0 }
        if bucket >= count { bucket = count - 1 }
        if amplitude > peaks[bucket] { peaks[bucket] = amplitude }
      }
      frameCursor += chunkFrames
    }
    if reader.status == .failed { throw reader.error ?? AudioHelperError.unreadable }

    let maxPeak = peaks.max() ?? 0
    let normalized: [Double] = maxPeak > 0
      ? peaks.map { Double(max(0, min(1, $0 / maxPeak))) }
      : peaks.map { _ in 0.0 }

    var durationMs = assetDurationMs
    if durationMs <= 0 {
      durationMs = Int(Double(frameCursor) * 1000.0 / processSampleRate)
    }
    if durationMs <= 0 { throw AudioHelperError.exportFailed("This file has no readable audio.") }

    return [
      "durationMs": durationMs,
      "sampleRate": Int(processSampleRate),
      "channels": processChannels,
      "peaks": normalized,
    ]
  }

  // MARK: - Export

  private func export(
    inputPath: String,
    outputPath: String,
    startMs: Int,
    endMs: Int,
    fadeInMs: Int,
    fadeOutMs: Int,
    volumeBoost: Double
  ) async throws -> [String: Any] {
    let asset = AVURLAsset(url: URL(fileURLWithPath: inputPath))
    let tracks = try await asset.loadTracks(withMediaType: .audio)
    guard let track = tracks.first else { throw AudioHelperError.noAudioTrack }

    let durationTime = try await asset.load(.duration)
    let assetDurationMs = Int(CMTimeGetSeconds(durationTime) * 1000.0)

    let start = max(0, startMs)
    var end = max(start + 1, min(endMs, start + maxExportMs))
    if assetDurationMs > 0 { end = min(end, assetDurationMs) }
    if end <= start { throw AudioHelperError.exportFailed("The selection is empty.") }

    let reader = try AVAssetReader(asset: asset)
    reader.timeRange = CMTimeRange(
      start: CMTime(value: CMTimeValue(start), timescale: 1000),
      duration: CMTime(value: CMTimeValue(end - start), timescale: 1000)
    )
    let output = AVAssetReaderTrackOutput(track: track, outputSettings: pcmSettings())
    output.alwaysCopiesSampleData = false
    guard reader.canAdd(output) else { throw AudioHelperError.unreadable }
    reader.add(output)
    guard reader.startReading() else { throw reader.error ?? AudioHelperError.unreadable }

    // The selection is at most 30 s, so keeping the PCM in memory is bounded
    // (~10 MB) and keeps the fade/boost math simple and exact.
    var samples = [Float]()
    samples.reserveCapacity((end - start) * Int(processSampleRate) / 1000 * processChannels + 4096)

    while let sampleBuffer = output.copyNextSampleBuffer() {
      guard let blockBuffer = CMSampleBufferGetDataBuffer(sampleBuffer) else { continue }
      let length = CMBlockBufferGetDataLength(blockBuffer)
      let floatCount = length / MemoryLayout<Float>.size
      guard floatCount > 0 else { continue }

      let oldCount = samples.count
      samples.append(contentsOf: [Float](repeating: 0, count: floatCount))
      let status = samples.withUnsafeMutableBytes { raw -> OSStatus in
        guard let base = raw.baseAddress else { return -1 }
        return CMBlockBufferCopyDataBytes(
          blockBuffer,
          atOffset: 0,
          dataLength: length,
          destination: base.advanced(by: oldCount * MemoryLayout<Float>.size)
        )
      }
      if status != kCMBlockBufferNoErr { break }
    }
    if reader.status == .failed { throw reader.error ?? AudioHelperError.unreadable }

    let totalFrames = samples.count / processChannels
    if totalFrames <= 0 { throw AudioHelperError.exportFailed("No audio was decoded.") }

    applyEnvelope(
      &samples,
      totalFrames: totalFrames,
      fadeInMs: fadeInMs,
      fadeOutMs: fadeOutMs,
      volumeBoost: volumeBoost
    )

    let finalURL = URL(fileURLWithPath: outputPath)
    let directory = finalURL.deletingLastPathComponent()
    try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
    let tempURL = directory.appendingPathComponent("ring30_\(UUID().uuidString).m4a")

    try writeAacFile(samples: samples, totalFrames: totalFrames, to: tempURL)

    if FileManager.default.fileExists(atPath: finalURL.path) {
      try FileManager.default.removeItem(at: finalURL)
    }
    try FileManager.default.moveItem(at: tempURL, to: finalURL)

    let attributes = try FileManager.default.attributesOfItem(atPath: finalURL.path)
    let size = (attributes[.size] as? NSNumber)?.intValue ?? 0
    let durationMs = totalFrames * 1000 / Int(processSampleRate)

    return [
      "outputPath": finalURL.path,
      "durationMs": durationMs,
      "sizeBytes": size,
    ]
  }

  /// Linear fade-in / fade-out + volume boost. Mirrors `WaveformAnalyzer.gainAt`.
  private func applyEnvelope(
    _ samples: inout [Float],
    totalFrames: Int,
    fadeInMs: Int,
    fadeOutMs: Int,
    volumeBoost: Double
  ) {
    let boost = Float(max(1.0, min(2.0, volumeBoost)))
    var fadeInFrames = max(0, fadeInMs) * Int(processSampleRate) / 1000
    var fadeOutFrames = max(0, fadeOutMs) * Int(processSampleRate) / 1000
    fadeInFrames = min(fadeInFrames, totalFrames)
    fadeOutFrames = min(fadeOutFrames, totalFrames - fadeInFrames)
    if boost == 1.0 && fadeInFrames <= 0 && fadeOutFrames <= 0 { return }

    for frame in 0..<totalFrames {
      var gain = boost
      if fadeInFrames > 0 && frame < fadeInFrames {
        gain *= Float(frame) / Float(fadeInFrames)
      }
      if fadeOutFrames > 0 && frame >= totalFrames - fadeOutFrames {
        gain *= Float(totalFrames - frame) / Float(fadeOutFrames)
      }
      if gain == 1.0 { continue }
      let base = frame * processChannels
      for c in 0..<processChannels {
        samples[base + c] = max(-1.0, min(1.0, samples[base + c] * gain))
      }
    }
  }

  /// Writes interleaved float samples as AAC-LC (MPEG-4 audio) using AVAudioFile.
  private func writeAacFile(samples: [Float], totalFrames: Int, to url: URL) throws {
    let settings: [String: Any] = [
      AVFormatIDKey: kAudioFormatMPEG4AAC,
      AVSampleRateKey: processSampleRate,
      AVNumberOfChannelsKey: processChannels,
      AVEncoderBitRateKey: 128_000,
    ]
    // `AVAudioFile` is closed (flushed) when it leaves scope at the end of this
    // function, before the caller moves the finished file.
    let file = try AVAudioFile(
      forWriting: url,
      settings: settings,
      commonFormat: .pcmFormatFloat32,
      interleaved: false
    )
    guard let buffer = AVAudioPCMBuffer(
      pcmFormat: file.processingFormat,
      frameCapacity: AVAudioFrameCount(totalFrames)
    ) else {
      throw AudioHelperError.exportFailed("Could not allocate an audio buffer.")
    }
    buffer.frameLength = AVAudioFrameCount(totalFrames)
    if let channelData = buffer.floatChannelData {
      for channel in 0..<processChannels {
        let destination = channelData[channel]
        var sourceIndex = channel
        for frame in 0..<totalFrames {
          destination[frame] = samples[sourceIndex]
          sourceIndex += processChannels
        }
      }
    }
    try file.write(from: buffer)
  }

  /// Interleaved 44.1 kHz stereo float32 PCM — the format AVFoundation can
  /// convert any audio or video audio-track into reliably.
  private func pcmSettings() -> [String: Any] {
    return [
      AVFormatIDKey: kAudioFormatLinearPCM,
      AVSampleRateKey: processSampleRate,
      AVNumberOfChannelsKey: processChannels,
      AVLinearPCMBitDepthKey: 32,
      AVLinearPCMIsFloatKey: true,
      AVLinearPCMIsBigEndianKey: false,
      AVLinearPCMIsNonInterleaved: false,
    ]
  }
}
