// Deterministic synthetic fixtures for BPM regression coverage.
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:vibe_analysis/vibe_analysis.dart';

Float32List makeClickTrack(double bpm, {int seconds = 30}) {
  const sampleRate = 8000;
  final samples = Float32List(sampleRate * seconds);
  final random = math.Random(1);
  final beatInterval = (sampleRate * 60 / bpm).round();

  for (var beat = 0; beat < samples.length; beat += beatInterval) {
    for (var i = 0; i < 240 && beat + i < samples.length; i++) {
      samples[beat + i] = (random.nextDouble() * 2 - 1) * math.exp(-i / 50);
    }
  }
  return samples;
}

bool near(double actual, double expected, {double tolerance = 0.08}) {
  return (actual - expected).abs() <= expected * tolerance;
}

bool matchesTempoFamily(double actual, double expected) {
  // Some music is naturally interpreted at half-time or double-time.
  return near(actual, expected) ||
      near(actual, expected / 2) ||
      near(actual, expected * 2);
}

void main() {
  group('synthetic BPM accuracy', () {
    for (final bpm in [90.0, 120.0, 150.0]) {
      test('detects a $bpm BPM click track (allowing half/double time)', () {
        final report = analyzeTrack(
          makeClickTrack(bpm),
          sampleRate: 8000,
        );
        final detected = report.analysis.bpm;

        expect(detected, greaterThan(0));
        expect(
          matchesTempoFamily(detected, bpm),
          isTrue,
          reason: 'Expected $bpm BPM or its half/double-time equivalent; got $detected BPM.',
        );
      });
    }

    test('does not invent a strong tempo for silence', () {
      final report = analyzeTrack(
        Float32List(8000 * 30),
        sampleRate: 8000,
      );

      expect(report.analysis.bpm, 0);
    });
  });
}
