import 'dart:io';

/// Contract for the future DROVAX secure AI backend.
///
/// The Android app must call our own backend, not embed third-party API keys.
/// Implementations should upload media using authenticated, short-lived jobs.
abstract interface class DrovaxAiProvider {
  Future<AudioInsights> analyzeAudio(File audioFile);

  Future<Transcript> transcribeLyrics(
    File audioFile, {
    String language = 'auto',
  });

  Future<List<ScenePlan>> planScenes(ScenePlanningRequest request);

  Future<VideoJob> generateVideo(VideoGenerationRequest request);
}

class AudioInsights {
  final Duration duration;
  final double? bpm;
  final String? mood;
  final double? energy;
  final List<Duration> beatTimes;

  const AudioInsights({
    required this.duration,
    this.bpm,
    this.mood,
    this.energy,
    this.beatTimes = const [],
  });
}

class Transcript {
  final String text;
  final String language;
  final List<TranscriptLine> lines;

  const Transcript({
    required this.text,
    required this.language,
    this.lines = const [],
  });
}

class TranscriptLine {
  final String text;
  final Duration start;
  final Duration? end;

  const TranscriptLine({
    required this.text,
    required this.start,
    this.end,
  });
}

class ScenePlanningRequest {
  final Duration duration;
  final String style;
  final String mood;
  final String aspectRatio;
  final String lyrics;
  final List<Duration> beatTimes;

  const ScenePlanningRequest({
    required this.duration,
    required this.style,
    required this.mood,
    required this.aspectRatio,
    required this.lyrics,
    this.beatTimes = const [],
  });
}

class ScenePlan {
  final Duration start;
  final Duration end;
  final String visualPrompt;
  final String transition;
  final String lyricText;

  const ScenePlan({
    required this.start,
    required this.end,
    required this.visualPrompt,
    required this.transition,
    this.lyricText = '',
  });
}

class VideoGenerationRequest {
  final File audioFile;
  final List<ScenePlan> scenes;
  final String aspectRatio;
  final String resolution;
  final bool includeWatermark;

  const VideoGenerationRequest({
    required this.audioFile,
    required this.scenes,
    required this.aspectRatio,
    required this.resolution,
    required this.includeWatermark,
  });
}

class VideoJob {
  final String jobId;
  final String status;
  final double progress;

  const VideoJob({
    required this.jobId,
    required this.status,
    this.progress = 0,
  });
}

/// Safe default used until a real backend adapter is configured.
/// It fails clearly instead of pretending that AI processing happened.
class UnconfiguredDrovaxAiProvider implements DrovaxAiProvider {
  StateError _notConfigured() => StateError(
        'DROVAX AI backend is not configured. Connect a secure backend first.',
      );

  @override
  Future<AudioInsights> analyzeAudio(File audioFile) async {
    throw _notConfigured();
  }

  @override
  Future<Transcript> transcribeLyrics(
    File audioFile, {
    String language = 'auto',
  }) async {
    throw _notConfigured();
  }

  @override
  Future<List<ScenePlan>> planScenes(ScenePlanningRequest request) async {
    throw _notConfigured();
  }

  @override
  Future<VideoJob> generateVideo(VideoGenerationRequest request) async {
    throw _notConfigured();
  }
}
