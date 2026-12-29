import 'dart:io';
import 'dart:typed_data';

import 'package:audio_decoder/audio_decoder.dart' as media;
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

    final extension = audioFile.path.split('.').last.toLowerCase();
    if (extension.isEmpty || extension == audioFile.path.toLowerCase()) {
      throw const FormatException('The audio file format could not be identified.');
    }

    final sourceBytes = await audioFile.readAsBytes();
    final wavBytes = await media.AudioDecoder.convertToWavBytes(
      sourceBytes,
      formatHint: extension,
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
      duration: Duration(
        milliseconds:
            (decoded.samples.length * 1000 / decoded.sampleRate).round(),
      ),
      bpm: bpm,
      bpmStrength: report.analysis.bpmStrength,
      keyLabel: report.analysis.keyLabel,
      energy: report.analysis.energy,
      mood: report.features.mood,
    );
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

  int? formatCode;
  int? channels;
  int? sampleRate;
  int? bitsPerSample;
  int? sampleDataOffset;
  int? sampleDataLength;

  var offset = 12;
  while (offset + 8 <= bytes.length) {
    final chunkId = fourCc(offset);
    final chunkLength = data.getUint32(offset + 4, Endian.little);
    final chunkStart = offset + 8;
    final chunkEnd = chunkStart + chunkLength;

    if (chunkEnd > bytes.length) {
      throw const FormatException('The WAV file contains a truncated chunk.');
    }

    if (chunkId == 'fmt ') {
      if (chunkLength < 16) {
        throw const FormatException('The WAV format header is invalid.');
      }
      formatCode = data.getUint16(chunkStart, Endian.little);
      channels = data.getUint16(chunkStart + 2, Endian.little);
      sampleRate = data.getUint32(chunkStart + 4, Endian.little);
      bitsPerSample = data.getUint16(chunkStart + 14, Endian.little);
    } else if (chunkId == 'data') {
      sampleDataOffset = chunkStart;
      sampleDataLength = chunkLength;
    }

    offset = chunkEnd + (chunkLength.isOdd ? 1 : 0);
  }

  if (formatCode != 1 ||
      channels != 1 ||
      bitsPerSample != 16 ||
      sampleRate == null ||
      sampleRate <= 0 ||
      sampleDataOffset == null ||
      sampleDataLength == null ||
      sampleDataLength % 2 != 0) {
    throw const FormatException(
      'Only mono 16-bit PCM WAV data is supported by the analysis stage.',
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
