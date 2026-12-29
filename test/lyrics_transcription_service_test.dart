import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:drovax_ai_studio/services/drovax_ai_provider.dart';
import 'package:drovax_ai_studio/services/lyrics_transcription_service.dart';

class FakeTranscriptionProvider implements DrovaxAiProvider {
  Transcript response = const Transcript(
    text: 'First lyric line\nSecond lyric line',
    language: 'en',
    lines: [
      TranscriptLine(
        text: 'First lyric line',
        start: Duration(seconds: 1),
        end: Duration(seconds: 3),
      ),
      TranscriptLine(
        text: 'Second lyric line',
        start: Duration(seconds: 4),
        end: Duration(seconds: 6),
      ),
    ],
  );

  String? receivedLanguage;

  @override
  Future<Transcript> transcribeLyrics(
    File audioFile, {
    String language = 'auto',
  }) async {
    receivedLanguage = language;
    return response;
  }

  @override
  Future<AudioInsights> analyzeAudio(File audioFile) =>
      throw UnimplementedError();

  @override
  Future<List<ScenePlan>> planScenes(ScenePlanningRequest request) =>
      throw UnimplementedError();

  @override
  Future<VideoJob> generateVideo(VideoGenerationRequest request) =>
      throw UnimplementedError();
}

void main() {
  late Directory tempDirectory;
  late File audioFile;
  late FakeTranscriptionProvider provider;
  late LyricsTranscriptionService service;

  setUp(() async {
    tempDirectory = await Directory.systemTemp.createTemp('drovax_lyrics_');
    audioFile = File('${tempDirectory.path}/sample.mp3');
    await audioFile.writeAsBytes([1, 2, 3, 4]);
    provider = FakeTranscriptionProvider();
    service = LyricsTranscriptionService(provider: provider);
  });

  tearDown(() async {
    if (await tempDirectory.exists()) {
      await tempDirectory.delete(recursive: true);
    }
  });

  test('returns timestamped lyrics from provider', () async {
    final result = await service.transcribe(audioFile);

    expect(result.text, 'First lyric line\nSecond lyric line');
    expect(result.lines, hasLength(2));
    expect(result.lines.first.start, const Duration(seconds: 1));
    expect(provider.receivedLanguage, 'auto');
  });

  test('normalizes Nepali language name to provider code', () async {
    await service.transcribe(audioFile, language: 'Nepali');

    expect(provider.receivedLanguage, 'ne');
  });

  test('rejects missing audio file', () async {
    final missing = File('${tempDirectory.path}/missing.mp3');

    expect(
      () => service.transcribe(missing),
      throwsA(isA<LyricsTranscriptionException>()),
    );
  });

  test('rejects empty audio file', () async {
    await audioFile.writeAsBytes([]);

    expect(
      () => service.transcribe(audioFile),
      throwsA(isA<LyricsTranscriptionException>()),
    );
  });

  test('rejects unsupported file extension', () async {
    final unsupported = File('${tempDirectory.path}/sample.txt');
    await unsupported.writeAsString('not audio');

    expect(
      () => service.transcribe(unsupported),
      throwsA(isA<LyricsTranscriptionException>()),
    );
  });

  test('rejects unsupported language', () async {
    expect(
      () => service.transcribe(audioFile, language: 'Japanese'),
      throwsA(isA<LyricsTranscriptionException>()),
    );
  });

  test('rejects empty provider result', () async {
    provider.response = const Transcript(text: '', language: 'en');

    expect(
      () => service.transcribe(audioFile),
      throwsA(isA<LyricsTranscriptionException>()),
    );
  });

  test('rejects invalid timestamp order', () async {
    provider.response = const Transcript(
      text: 'Line one\nLine two',
      language: 'en',
      lines: [
        TranscriptLine(text: 'Line one', start: Duration(seconds: 5)),
        TranscriptLine(text: 'Line two', start: Duration(seconds: 2)),
      ],
    );

    expect(
      () => service.transcribe(audioFile),
      throwsA(isA<LyricsTranscriptionException>()),
    );
  });
}
