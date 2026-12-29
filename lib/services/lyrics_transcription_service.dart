import 'dart:io';

import 'drovax_ai_provider.dart';

/// Validates media and normalizes the request before it reaches a real
/// transcription provider. No transcription is fabricated locally.
class LyricsTranscriptionService {
  LyricsTranscriptionService({required this.provider});

  final DrovaxAiProvider provider;

  static const int maxAudioBytes = 50 * 1024 * 1024;
  static const Set<String> supportedExtensions = {
    'mp3',
    'wav',
    'm4a',
    'aac',
    'ogg',
    'flac',
    'opus',
  };

  Future<Transcript> transcribe(
    File audioFile, {
    String language = 'auto',
  }) async {
    if (!await audioFile.exists()) {
      throw const LyricsTranscriptionException(
        'Audio file does not exist.',
      );
    }

    final size = await audioFile.length();
    if (size <= 0) {
      throw const LyricsTranscriptionException(
        'Audio file is empty.',
      );
    }
    if (size > maxAudioBytes) {
      throw const LyricsTranscriptionException(
        'Audio file exceeds the 50 MB limit.',
      );
    }

    final extension = audioFile.path.split('.').last.toLowerCase();
    if (!supportedExtensions.contains(extension)) {
      throw const LyricsTranscriptionException(
        'Unsupported audio format. Use MP3, WAV, M4A, AAC, OGG, FLAC or OPUS.',
      );
    }

    final requestedLanguage = _normalizeLanguage(language);
    final transcript = await provider.transcribeLyrics(
      audioFile,
      language: requestedLanguage,
    );

    final cleanedText = transcript.text.trim();
    if (cleanedText.isEmpty && transcript.lines.isEmpty) {
      throw const LyricsTranscriptionException(
        'No lyrics were recognized in this audio.',
      );
    }

    Duration? previousStart;
    for (final line in transcript.lines) {
      if (line.text.trim().isEmpty) {
        throw const LyricsTranscriptionException(
          'The transcription provider returned an empty lyric line.',
        );
      }
      if (line.start.isNegative) {
        throw const LyricsTranscriptionException(
          'The transcription provider returned a negative timestamp.',
        );
      }
      if (line.end != null && line.end! < line.start) {
        throw const LyricsTranscriptionException(
          'A lyric line ends before it starts.',
        );
      }
      if (previousStart != null && line.start < previousStart) {
        throw const LyricsTranscriptionException(
          'Lyric timestamps are not in chronological order.',
        );
      }
      previousStart = line.start;
    }

    return Transcript(
      text: cleanedText,
      language: transcript.language.trim().isEmpty
          ? requestedLanguage
          : transcript.language.trim(),
      lines: List.unmodifiable(transcript.lines),
    );
  }

  String _normalizeLanguage(String value) {
    switch (value.trim().toLowerCase()) {
      case '':
      case 'auto':
        return 'auto';
      case 'nepali':
      case 'ne':
        return 'ne';
      case 'hindi':
      case 'hi':
        return 'hi';
      case 'english':
      case 'en':
        return 'en';
      default:
        throw const LyricsTranscriptionException(
          'Language must be Auto, Nepali, Hindi or English.',
        );
    }
  }
}

class LyricsTranscriptionException implements Exception {
  const LyricsTranscriptionException(this.message);

  final String message;

  @override
  String toString() => message;
}
