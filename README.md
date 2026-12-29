# DROVAX AI STUDIO

DROVAX is a Flutter-based Android music-video creation app. The project is being built incrementally with a free-first approach.

## Current working foundation

- Flutter Android app with Home, AI Create, Music Lab, Projects and Settings navigation.
- Local audio file selection and playback through Music Lab.
- Experimental offline BPM, musical-key, energy and heuristic mood estimates from Music Lab; source audio stays on-device.
- Manual lyrics entry and editable timestamp timeline.
- Manual timestamp adjustment and sync-to-current-playback-position.
- Save, view, restore, rename, duplicate and delete local project settings.
- Copy selected source media into the app documents folder for more reliable project restoration.
- Typed AI-provider contract and request/result models prepared for a future secure backend.
- Android release APK build through GitHub Actions.

## Not connected / still required before API-only handoff

- Exact beat timestamp/onset detection and validation against a labelled music benchmark.
- Automatic Nepali, Hindi and English speech-to-text with word/line timestamps.
- Better-calibrated mood and energy analysis; the current local estimates are heuristic.
- Extracting audio from uploaded videos.
- Scene-planning implementation that turns analysis and lyrics into timed visual prompts.
- Actual video timeline assembly, transitions, overlays and rendering/export.
- Rendering the original DROVAX logo as a watermark into exported video.
- Video preview, export queue, cancellation, retry and storage management.
- Secure backend deployment, authentication, upload limits, job status, rate limits and provider API adapters.
- Device-level tests on supported Android phones, including large media and low-memory handling.

The local audio analyzer currently supports source files up to 50 MB and reports estimates only; tempo may be half/double-time and exact beat timestamps are not generated. Its analysis package has not been benchmarked against a labelled music dataset.

The AI provider contract is only an integration boundary. It does not call an AI service or generate media yet. The default provider deliberately reports that the backend is not configured. Third-party API keys must be stored on a secure backend and must never be placed in the Android app.

## Free API provider strategy

See [docs/FREE_API_PROVIDER_PLAN.md](docs/FREE_API_PROVIDER_PLAN.md) for the researched zero-budget-first provider choices, free-tier limits, language coverage, security rules and integration order. No third-party API is connected yet and no API keys are stored in the repository. Hosted services must be added through a secure backend, with hard quota stops and no automatic paid fallback.

## Development principles

- Preserve existing working Flutter features.
- Build and verify one stage at a time.
- Keep API integrations until the app foundation is ready.
- Prefer free/open-source local processing where practical.
- Never label placeholder behavior as completed AI functionality.
- Keep source media and project data on-device unless the user explicitly starts a backend job.
- Verify every APK build and test critical flows on a physical Android device.

## Build

The Android APK is built by the **DROVAX Android APK Build** workflow in GitHub Actions. Download the APK only from a successful run's artifact.

## Current development priority (2026-12-29)

The next implementation sprint prioritizes these three product capabilities ahead of lower-priority polish:

1. **AI video generation** — first, establish a real provider/backend path and a truthful job lifecycle. No sustainable free production video-generation API has been verified; do not ship a fake generator or embed provider keys in the APK. Keep provider selection quota-aware and require explicit user consent before uploading media.
2. **Automatic lyrics** — second, implement a secure transcription adapter for Nepali, Hindi and English, with word/line timestamps, editable corrections, and hard quota stops. Singing/rap quality must be evaluated on representative samples before claiming reliable recognition.
3. **Editing and transitions** — third, implement a local FFmpeg-based timeline/render pipeline with trim, transitions, lyric overlays and DROVAX watermark, then test device memory, storage and export reliability.

These are priority order, not completion claims. Existing UI controls and provider contracts are not equivalent to working generation, transcription or rendering. Each capability must pass automated tests and a real end-to-end Android test before being marked complete.

