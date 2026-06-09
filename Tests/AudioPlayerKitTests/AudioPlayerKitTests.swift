import XCTest
@testable import AudioPlayerKit

final class AudioPlayerKitTests: XCTestCase {

    // MARK: - SoundEffectsPlayer / generateBeepWav

    func testGenerateBeepWavProducesValidRiffHeader() throws {
        let data = try XCTUnwrap(
            SoundEffectsPlayer.generateBeepWav(frequency: 880, duration: 0.1, attack: 0.01, decay: 0.05)
        )
        XCTAssertGreaterThan(data.count, 44, "WAV must contain a 44-byte header plus samples")
        XCTAssertEqual(String(data: data.prefix(4), encoding: .ascii), "RIFF")
        XCTAssertEqual(String(data: data[8..<12], encoding: .ascii), "WAVE")

        // 0.1s mono 16-bit @ 44.1kHz ≈ 4410 samples * 2 bytes + 44 header bytes
        let expectedSamples = Int(44100.0 * 0.1)
        XCTAssertEqual(data.count, 44 + expectedSamples * 2)
    }

    // MARK: - WaveformExtractor (round-trips the synthesized WAV through the file reader)

    func testWaveformExtractorReturnsNormalizedSamples() async throws {
        let wav = try XCTUnwrap(
            SoundEffectsPlayer.generateBeepWav(frequency: 440, duration: 0.5, attack: 0.01, decay: 0.1)
        )
        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent("apk-test-\(UUID().uuidString).wav")
        try wav.write(to: url)
        defer { try? FileManager.default.removeItem(at: url) }

        let samples = try await WaveformExtractor.extractSamples(from: url, count: 64)
        XCTAssertEqual(samples.count, 64)
        XCTAssertTrue(samples.allSatisfy { $0 >= 0 && $0 <= 1 }, "samples must be normalized to 0...1")
        XCTAssertEqual(samples.max() ?? 0, 1.0, accuracy: 0.0001, "loudest bin should normalize to 1.0")
    }

    // MARK: - AudioPlaybackEngine

    func testRateClampsToSupportedRange() {
        let engine = AudioPlaybackEngine()
        engine.rate = 99
        XCTAssertEqual(engine.rate, 3.0, "rate clamps to the 3.0 ceiling")
        engine.rate = 0.0
        XCTAssertEqual(engine.rate, 0.25, "rate clamps to the 0.25 floor")
        engine.rate = 1.5
        XCTAssertEqual(engine.rate, 1.5, "in-range rate is preserved")
    }

    func testLoadAcceptsSynthesizedAudioFile() throws {
        let wav = try XCTUnwrap(
            SoundEffectsPlayer.generateBeepWav(frequency: 660, duration: 0.2, attack: 0.01, decay: 0.05)
        )
        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent("apk-test-\(UUID().uuidString).wav")
        try wav.write(to: url)
        defer { try? FileManager.default.removeItem(at: url) }

        let engine = AudioPlaybackEngine()
        XCTAssertNoThrow(try engine.load(url: url))
        XCTAssertEqual(engine.currentTime, 0, accuracy: 0.0001)
    }
}
