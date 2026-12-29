# DROVAX Free API and Provider Plan

Research checked: 2026-12-29

This is the selected integration plan for the zero-budget-first release. It is a design decision, not a claim that any provider is already connected. No API keys are stored in this repository.

## Provider decisions

| Capability | Primary choice | Free status and constraints | Fallback |
|---|---|---|---|
| Scene planning, prompts, summaries | Google Gemini Developer API, Free Tier text model only | Limited free tier and model-specific rate limits. Recheck model availability and quotas before release. Do not attach billing or enable paid models by default. | Local deterministic scene planner templates |
| Nepali/Hindi/English transcription | AssemblyAI Universal-2 | Official documentation lists Universal-2 for 99 languages, including Nepali and Hindi. Free access is limited/trial-based; official pages describe different allowances, so the backend must read account quota and stop at zero rather than assume unlimited use. Singing/rap transcription must be quality-tested. | User-edited lyrics; evaluate self-hosted Whisper where server compute is available |
| BPM, key, energy and rough mood | Local `audio_decoder` + `vibe_analysis` | No API quota or media upload. The analyzer decodes audio to mono PCM and estimates tempo/key/energy/mood on-device. `vibe_analysis` uses the middle 75 seconds, can report half/double-time tempo, and its publisher says it has not been benchmarked against a labelled music dataset. Treat results as experimental estimates, not ground truth. `audio_decoder 0.9.4` requires Flutter 3.44 / Dart 3.10 and Android API 24+. | Optional Audial BPM/key endpoint after separate validation; otherwise show no clear estimate |
| Audio duration, waveform, trim, mux, transitions, watermark, export | FFmpeg on-device | Open-source local processing; device CPU, RAM, storage, build size and license configuration must be tested. Use an LGPL-compatible build unless GPL obligations are deliberately accepted. | None required for basic local rendering |
| Cloud render experiment | Shotstack Sandbox only | New accounts currently list 10 credits, valid 30 days. Sandbox renders are watermarked; AI asset generation consumes credits. Do not make it a production dependency. | FFmpeg local export |
| Backend prototype | Render Free Web Service | Prototype only: free instances sleep after 15 minutes idle, have ephemeral local files and limited resources. Do not rely on it for durable media storage or production availability. | Keep processing local until a more durable free hosting option is verified |

## Local audio-analysis implementation

The first offline analyzer is implemented in `lib/services/local_audio_analysis.dart` and is exposed in Music Lab's Beat & Lyrics Engine. It uses `audio_decoder` to decode supported media to mono 8 kHz PCM16, then `vibe_analysis` to estimate BPM, pulse strength, key, energy and a heuristic mood on a background isolate. Input files above 50 MB are rejected in this first version. The UI explicitly explains that exact beat timestamps are not yet produced and that BPM may be half/double-time. Unit tests cover WAV PCM16 decoding and malformed input. This is an initial working stage, not a validated professional beat grid.

## Important language note

Google Cloud Speech-to-Text V2 lists Nepali (ne-NP) and Hindi language support. Its clearly documented 60-minute monthly free allowance is for Speech-to-Text V1; do not assume that allowance applies to V2/Chirp. Re-check the exact API version and pricing before enabling it.

AssemblyAI Universal-2 explicitly lists both Nepali and Hindi. The more recent AssemblyAI pricing page advertises a free transcription allowance, while its support article describes a $50 trial credit. Treat it as a limited trial, not a permanent unlimited free service. Enforce quota checks and a hard stop.

## Architecture rules

1. The Android app calls only the DROVAX backend for hosted AI services.
2. Never place Gemini, AssemblyAI, Audial, Shotstack or hosting secrets in Dart source, assets, APK resources, GitHub commits or logs.
3. Store provider keys in backend environment secrets. Rotate/revoke any key that is accidentally exposed.
4. Add per-user request limits, maximum upload size/duration, job timeouts, retries with backoff, cancellation and clear quota-exhausted errors.
5. No automatic billing, paid-tier fallback, credit-card attachment or paid model selection.
6. Provider choice is configurable server-side. If a free quota is exhausted, stop and offer local/manual fallback; never silently switch to a paid provider.
7. Show the user which service will process the audio/video and obtain consent before uploading personal media.
8. Keep source media local by default; temporary cloud uploads must be deleted after the job's retention window.
9. Never claim a feature works until a real end-to-end test has succeeded on a representative Nepali, Hindi and English sample.
10. Copyrighted music may contain singing, effects and overlapping instruments; speech-to-text output can be inaccurate. Always allow manual correction and timestamp editing.

## Not selected as a free production dependency

- AI video generation APIs such as Runway and other hosted text/image-to-video services: no sustainable free production quota was verified in this research.
- Shotstack/Creatomate-style cloud render credits: useful for short experiments, not guaranteed ongoing zero-cost output.
- Paid transcription tiers: disabled unless the account owner explicitly approves a budget later.

## Implementation order

1. Local media inspection and audio feature extraction.
2. Backend provider adapter contracts and quota-aware error types.
3. AssemblyAI transcription adapter and Gemini scene-planning adapter on the server.
4. Audial BPM/key adapter, with local fallback.
5. FFmpeg rendering pipeline and watermark overlay.
6. Optional Shotstack sandbox adapter for comparison only.
7. End-to-end tests and a no-billing guard before any API keys are added.

## Official references

- Google AI Studio / Gemini free usage: https://cloud.google.com/use-cases/free-ai-tools
- Google Cloud Speech-to-Text supported languages: https://docs.cloud.google.com/speech-to-text/docs/speech-to-text-supported-languages
- Google Cloud Speech-to-Text pricing: https://cloud.google.com/speech-to-text/pricing
- AssemblyAI supported languages: https://support.assemblyai.com/articles/9106299104-what-languages-do-you-support-
- AssemblyAI pricing: https://www.assemblyai.com/pricing
- AssemblyAI free account details: https://support.assemblyai.com/articles/5370767329-can-i-sign-up-for-free
- Audial API reference and free-run limits: https://www.audialmusic.ai/resources/api-reference
- FFmpeg license: https://ffmpeg.org/legal.html
- Shotstack pricing: https://shotstack.io/pricing/
- Render free service limits: https://render.com/docs/free

Pricing, quotas, language support and terms can change. Recheck official provider pages before deployment.
