# AudioPlayerKit

Reusable AVFoundation audio playback + waveform + cue-tone synthesis, extracted from **CheerPracticePlayer** (PracticeMix). All zero-coupling — no app models, no UI.

Platforms: **iOS 16+**, **macOS 13+** (the `AVAudioSession` configuration is iOS-only, guarded by `#if os(iOS)`).

## What's included

| Type | What it does |
|------|--------------|
| `AudioPlaybackControlling` / `AudioPlaybackEngine` | A-B segment playback over `AVAudioPlayer` — pre-roll fade-in, variable rate (0.25–3.0×), scheduled fade-out auto-stop, manual resume. |
| `WaveformExtractor` | `extractSamples(from:count:) async throws -> [Float]` — normalized peak samples (0…1) for waveform rendering. |
| `SoundEffectsPlayer` | In-memory chime synthesis (no bundled assets). `generateBeepWav(...)` is a standalone pure-DSP function. |

## Deferred (app-specific, not extracted)

- **`LiveSessionController`** orchestration (play/rest/countdown state machine, rep crediting) is reusable in principle but coupled to PracticeMix's `PracticeBlock`/`PracticeSection` models. Revisit as a generic `SegmentPlaybackOrchestrator` once a second app needs it.

## Verify

```bash
swift test    # macOS host — round-trips synthesized WAV through extractor + engine
xcodebuild -scheme AudioPlayerKit -destination 'generic/platform=iOS' build
```

## Adopt in an app

1. Add the local package: `.package(path: "../AudioPlayerKit")` and link `AudioPlayerKit`.
2. Replace the app-local `Shared/AudioPlaybackEngine.swift`, `WaveformExtractor.swift`, `SoundEffectsPlayer.swift`; delete them from the app target.

> Note: extracted by copy — the live app still ships its own copies until migrated.
