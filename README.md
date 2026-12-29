# DROVAX AI STUDIO

DROVAX is a Flutter-based Android music-video creation app. The project is being built incrementally with a free-first approach.

## Current working foundation

- Flutter Android app with Home, AI Create, Music Lab, Projects and Settings navigation.
- Local audio file selection and playback through Music Lab.
- Manual lyrics entry and editable timestamp timeline.
- Manual timestamp adjustment and sync-to-current-playback-position.
- Save, view and delete local editing project settings on the device.
- Android release APK build through GitHub Actions.

## In progress / not connected yet

These are planned capabilities, not completed features:

- Automatic Nepali, Hindi and English speech-to-text lyrics.
- Real audio-signal BPM and beat detection.
- Automatic song mood detection.
- Extracting audio from uploaded videos.
- AI scene planning and image/video generation.
- Video timeline assembly, transitions and final rendering/export.
- Burning the DROVAX logo watermark into exported videos.
- Reopening a saved setup directly into the editor (the current Projects page can view saved details and delete entries; full restore is still pending).

The current AI Create screen is a setup interface only. It does not generate a finished video yet. Mood/style/ratio/watermark choices are UI settings until the generation and rendering pipeline is implemented.

## Development principles

- Preserve existing working Flutter features.
- Build and verify one stage at a time.
- Keep API integrations until the app foundation is ready.
- Prefer free/open-source local processing where practical.
- Never label placeholder behavior as completed AI functionality.

## Build

The Android APK is built by the **DROVAX Android APK Build** workflow in GitHub Actions. Download the APK only from a successful run's artifact.
