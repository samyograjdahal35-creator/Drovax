import 'dart:io';
import 'dart:typed_data';

import 'package:drovax_ai_studio/services/local_audio_analysis.dart';
import 'package:flutter_test/flutter_test.dart';

Uint8List makeMonoPcm16Wav({
  int sampleRate = 8000,
  int channels = 1,
  List<int> samples = const [0, 16384, -16384],
}) {
  final dataLength = samples.length * 2;
  final bytes = Uint8List(44 + dataLength);
  final data = ByteData.sublistView(bytes);

  void writeText(int offset, String value) {
    for (var i = 0; i < value.length; i++) {
      bytes[offset + i] = value.codeUnitAt(i);
    }
  }

  writeText(0, 'RIFF');
  data.setUint32(4, bytes.length - 8, Endian.little);
  writeText(8, 'WAVE');
  writeText(12, 'fmt ');
  data.setUint32(16, 16, Endian.little);
  data.setUint16(20, 1, Endian.little);
  data.setUint16(22, channels, Endian.little);
  data.setUint32(24, sampleRate, Endian.little);
  data.setUint32(28, sampleRate * channels * 2, Endian.little);
  data.setUint16(32, channels * 2, Endian.little);
  data.setUint16(34, 16, Endian.little);
  writeText(36, 'data');
  data.setUint32(40, dataLength, Endian.little);

  for (var i = 0; i < samples.length; i++) {
    data.setInt16(44 + i * 2, samples[i], Endian.little);
  }
  return bytes;
}

Uint8List addOddSizedJunkChunk(Uint8List wav) {
  final bytes = Uint8List(wav.length + 10);
  bytes.setRange(0, 12, wav);
  final data = ByteData.sublistView(bytes);
  bytes.setRange(22, bytes.length, wav, 12);

  bytes[12] = 0x4A; // J
  bytes[13] = 0x55; // U
  bytes[14] = 0x4E; // N
  bytes[15] = 0x4B; // K
  data.setUint32(16, 1, Endian.little);
  bytes[20] = 0x7F;
  bytes[21] = 0; // Odd RIFF chunks include one padding byte.
  data.setUint32(4, bytes.length - 8, Endian.little);
  return bytes;
}

void main() {
  test('rejects unsupported audio extensions before decoding', () async {
    final directory = await Directory.systemTemp.createTemp('drovax_audio_test_');
    final file = File('${directory.path}/not_audio.txt');
    try {
      await file.writeAsString('test');
      await expectLater(
        LocalAudioAnalysisService().analyze(file),
        throwsA(isA<FormatException>().having(
          (error) => error.message,
          'message',
          contains('Unsupported audio format'),
        )),
      );
    } finally {
      await directory.delete(recursive: true);
    }
  });

  group('decodeMonoPcm16Wav', () {
    test('decodes little-endian mono PCM16 samples', () {
      final decoded = decodeMonoPcm16Wav(makeMonoPcm16Wav());

      expect(decoded.sampleRate, 8000);
      expect(decoded.samples.length, 3);
      expect(decoded.samples[0], closeTo(0, 0.0001));
      expect(decoded.samples[1], closeTo(0.5, 0.0001));
      expect(decoded.samples[2], closeTo(-0.5, 0.0001));
    });

    test('skips an odd-sized metadata chunk before the format chunk', () {
      final wav = addOddSizedJunkChunk(makeMonoPcm16Wav());
      final decoded = decodeMonoPcm16Wav(wav);

      expect(decoded.sampleRate, 8000);
      expect(decoded.samples.length, 3);
      expect(decoded.samples[1], closeTo(0.5, 0.0001));
    });

    test('rejects stereo audio because analysis input must be mono', () {
      expect(
        () => decodeMonoPcm16Wav(
          makeMonoPcm16Wav(channels: 2, samples: [0, 0]),
        ),
        throwsFormatException,
      );
    });

    test('rejects a WAV container with an invalid declared size', () {
      final bytes = makeMonoPcm16Wav();
      ByteData.sublistView(bytes).setUint32(
        4,
        bytes.length + 20,
        Endian.little,
      );
      expect(() => decodeMonoPcm16Wav(bytes), throwsFormatException);
    });

    test('rejects non-PCM encoding', () {
      final bytes = makeMonoPcm16Wav();
      ByteData.sublistView(bytes).setUint16(20, 3, Endian.little);
      expect(() => decodeMonoPcm16Wav(bytes), throwsFormatException);
    });

    test('rejects a zero sample rate', () {
      final bytes = makeMonoPcm16Wav();
      ByteData.sublistView(bytes).setUint32(24, 0, Endian.little);
      expect(() => decodeMonoPcm16Wav(bytes), throwsFormatException);
    });

    test('rejects an inconsistent PCM block alignment', () {
      final bytes = makeMonoPcm16Wav();
      ByteData.sublistView(bytes).setUint16(32, 1, Endian.little);
      expect(() => decodeMonoPcm16Wav(bytes), throwsFormatException);
    });

    test('rejects odd-length PCM sample data', () {
      final bytes = makeMonoPcm16Wav();
      ByteData.sublistView(bytes).setUint32(40, 5, Endian.little);
      expect(() => decodeMonoPcm16Wav(bytes), throwsFormatException);
    });

    test('rejects a truncated data chunk', () {
      final bytes = makeMonoPcm16Wav();
      ByteData.sublistView(bytes).setUint32(40, 100, Endian.little);
      expect(() => decodeMonoPcm16Wav(bytes), throwsFormatException);
    });

    test('rejects truncated WAV data', () {
      expect(
        () => decodeMonoPcm16Wav(Uint8List(20)),
        throwsFormatException,
      );
    });
  });
}
