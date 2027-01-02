import 'dart:io';
import 'dart:typed_data';

import 'package:audio_decoder/audio_decoder.dart' as media;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:vibe_analysis/vibe_analysis.dart';

/// Local-only music analysis. Source audio never leaves the device.
class LocalAudioAnalysisResult {
  final Duration duration;
  final double? bpm;
  final double bpmStrength;
  final String keyLabel;
  final double energy;
  final String mood;

  const LocalAudioAnalysisResult({
    required this.duration,
    required this.bpm,
    required this.bpmStrength,
    required this.keyLabel,
    required this.energy,
    required this.mood,
  });
}

class LocalAudioAnalysisService {
  static const int analysisSampleRate = 8000;
  static const int maxInputBytes = 50 * 1024 * 1024;
  static const Set<String> supportedExtensions = {
    'mp3', 'wav', 'm4a', 'aac', 'ogg', 'flac', 'opus',
  };

  Future<LocalAudioAnalysisResult> analyze(File audioFile) async {
    if (!await audioFile.exists()) {
      throw const FileSystemException('The selected audio file no longer exists.');
    }

    final fileSize = await audioFile.length();
    if (fileSize == 0) {
      throw const FormatException('The selected audio file is empty.');
    }
    if (fileSize > maxInputBytes) {
      throw const FormatException(
        'This first offline analyzer supports audio files up to 50 MB.',
      );
    }

    final extension = p.extension(audioFile.path).replaceFirst('.', '').toLowerCase();
    if (!supportedExtensions.contains(extension)) {
      throw FormatException(
        'Unsupported audio format: .$extension. Use MP3, WAV, M4A, AAC, OGG, FLAC, or OPUS.',
      );
    }

    final info = await media.AudioDecoder.getAudioInfo(audioFile.path);
    if (info.duration <= Duration.zero) {
      throw const FormatException('The selected audio has no readable duration.');
    }

    // Analyze only the center 75 seconds to keep decoding and memory use bounded.
    const analysisWindow = Duration(seconds: 75);
    final start = info.duration > analysisWindow
        ? Duration(milliseconds: (info.duration - analysisWindow).inMilliseconds ~/ 2)
        : Duration.zero;
    final end = info.duration > analysisWindow
        ? start + analysisWindow
        : info.duration;

    final temporaryDirectory = await getTemporaryDirectory();
    final segmentFile = File(
      p.join(
        temporaryDirectory.path,
        'drovax_analysis_${DateTime.now().microsecondsSinceEpoch}.wav',
      ),
    );

    try {
      await media.AudioDecoder.trim(
        audioFile.path,
        segmentFile.path,
        start: start,
        end: end,
      );

      final segmentBytes = await segmentFile.readAsBytes();
      final wavBytes = await media.AudioDecoder.convertToWavBytes(
        segmentBytes,
        formatHint: 'wav',
        sampleRate: analysisSampleRate,
        channels: 1,
        bitDepth: 16,
      );

      final decoded = decodeMonoPcm16Wav(wavBytes);
      if (decoded.samples.isEmpty) {
        throw const FormatException('No audio samples were decoded.');
      }

      final report = await analyzeTrackInIsolate(
        decoded.samples,
        sampleRate: decoded.sampleRate,
      );

      final rawBpm = report.analysis.bpm;
      final bpm = rawBpm > 0 ? rawBpm : null;

      return LocalAudioAnalysisResult(
        duration: info.duration,
        bpm: bpm,
        bpmStrength: report.analysis.bpmStrength,
        keyLabel: report.analysis.keyLabel,
        energy: report.analysis.energy,
        mood: report.features.mood,
      );
    } finally {
      if (await segmentFile.exists()) {
        await segmentFile.delete();
      }
    }
  }
}

class MonoPcmAudio {
  final Float32List samples;
  final int sampleRate;

  const MonoPcmAudio(this.samples, this.sampleRate);
}

/// Reads standard little-endian PCM16 WAV data and converts it to mono floats.
MonoPcmAudio decodeMonoPcm16Wav(Uint8List bytes) {
  if (bytes.length < 44) {
    throw const FormatException('The decoded WAV header is incomplete.');
  }

  final data = ByteData.sublistView(bytes);
  String fourCc(int offset) =>
      String.fromCharCodes(bytes.sublist(offset, offset + 4));

  if (fourCc(0) != 'RIFF' || fourCc(8) != 'WAVE') {
    throw const FormatException('The decoder did not return a valid WAV file.');
  }

  final riffEnd = data.getUint32(4, Endian.little) + 8;
  if (riffEnd < 12 || riffEnd > bytes.length) {
    throw const FormatException('The WAV container size is invalid or truncated.');
  }

  int? formatCode;
  int? channels;
  int? sampleRate;
  int? bitsPerSample;
  int? blockAlign;
  int? sampleDataOffset;
  int? sampleDataLength;

  var offset = 12;
  while (offset < riffEnd) {
    if (offset + 8 > riffEnd) {
      throw const FormatException('The WAV file contains an incomplete chunk header.');
    }

    final chunkId = fourCc(offset);
    final chunkLength = data.getUint32(offset + 4, Endian.little);
    final chunkStart = offset + 8;
    final chunkEnd = chunkStart + chunkLength;
    final paddedEnd = chunkEnd + (chunkLength.isOdd ? 1 : 0);

    if (chunkEnd > riffEnd || paddedEnd > riffEnd) {
      throw const FormatException('The WAV file contains a truncated chunk.');
    }

    if (chunkId == 'fmt ') {
      if (chunkLength < 16) {
        throw const FormatException('The WAV format header is invalid.');
      }
      formatCode = data.getUint16(chunkStart, Endian.little);
      channels = data.getUint16(chunkStart + 2, Endian.little);
      sampleRate = data.getUint32(chunkStart + 4, Endian.little);
      blockAlign = data.getUint16(chunkStart + 12, Endian.little);
      bitsPerSample = data.getUint16(chunkStart + 14, Endian.little);
    } else if (chunkId == 'data') {
      sampleDataOffset = chunkStart;
      sampleDataLength = chunkLength;
    }

    offset = paddedEnd;
  }

  if (formatCode != 1 ||
      channels != 1 ||
      bitsPerSample != 16 ||
      blockAlign != 2 ||
      sampleRate == null ||
      sampleRate <= 0 ||
      sampleDataOffset == null ||
      sampleDataLength == null ||
      sampleDataLength % 2 != 0) {
    throw const FormatException(
      'Only valid mono 16-bit PCM WAV data is supported by the analysis stage.',
    );
  }

  final sampleCount = sampleDataLength ~/ 2;
  final samples = Float32List(sampleCount);
  for (var i = 0; i < sampleCount; i++) {
    samples[i] =
        data.getInt16(sampleDataOffset + (i * 2), Endian.little) / 32768.0;
  }

  return MonoPcmAudio(samples, sampleRate);
}
