
import 'dart:async';
import 'dart:math';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'services/local_audio_analysis.dart';

const Color engineRed = Color(0xFFE32636);
const Color engineBg = Color(0xFF090909);
const Color enginePanel = Color(0xFF191919);

class BeatLyricsEngine extends StatefulWidget {
  final AudioPlayer? player;
  final File? audioFile;

  const BeatLyricsEngine({super.key, this.player, this.audioFile});

  @override
  State<BeatLyricsEngine> createState() =>
      _BeatLyricsEngineState();
}

class _BeatLyricsEngineState extends State<BeatLyricsEngine> {
  final TextEditingController lyricsController =
      TextEditingController();

  int currentLine = -1;
  bool analyzing = false;
  bool manualMode = true;
  LocalAudioAnalysisResult? analysisResult;
  String? analysisError;

  List<String> lyrics = [];
  List<double> timestamps = [];

  Duration position = Duration.zero;
  StreamSubscription<Duration>? positionSubscription;

  @override
  void initState() {
    super.initState();

    positionSubscription = widget.player?.positionStream.listen((value) {
      if (!mounted) return;

      setState(() {
        position = value;
        updateCurrentLine();
      });
    });
  }

  void updateCurrentLine() {
    if (timestamps.isEmpty) return;

    final currentSeconds = position.inMilliseconds / 1000;
    if (currentSeconds < timestamps.first) {
      currentLine = -1;
      return;
    }

    int index = 0;
    for (int i = 0; i < timestamps.length; i++) {
      if (currentSeconds >= timestamps[i]) {
        index = i;
      } else {
        break;
      }
    }

    currentLine = index;
  }

  void createLyrics() {
    final lines = lyricsController.text
        .split('\n')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();

    setState(() {
      lyrics = lines;
      timestamps = List.generate(
        lines.length,
        (i) => i * 4.0,
      );
      currentLine = -1;
      updateCurrentLine();
    });
  }

  void adjustTimestamp(int index, double value) {
    if (index < 0 || index >= timestamps.length) return;

    setState(() {
      final previousTime =
          index == 0 ? 0.0 : timestamps[index - 1];
      final nextTime = index == timestamps.length - 1
          ? double.infinity
          : timestamps[index + 1];

      final proposed = timestamps[index] + value;
      timestamps[index] = proposed
          .clamp(previousTime, nextTime)
          .toDouble();
      updateCurrentLine();
    });
  }

  void setCurrentLineTime(int index) {
    if (index < 0 || index >= timestamps.length) return;

    setState(() {
      final previousTime =
          index == 0 ? 0.0 : timestamps[index - 1];
      final nextTime = index == timestamps.length - 1
          ? double.infinity
          : timestamps[index + 1];
      final currentSeconds = position.inMilliseconds / 1000;

      timestamps[index] = currentSeconds
          .clamp(previousTime, nextTime)
          .toDouble();
      updateCurrentLine();
    });
  }

  Future<void> analyzeAudio() async {
    final audioFile = widget.audioFile;
    if (audioFile == null || !await audioFile.exists()) {
      showMessage('पहिले Music Lab बाट गीत Load गर्नुहोस्।');
      return;
    }

    setState(() {
      analyzing = true;
      analysisError = null;
      analysisResult = null;
    });

    try {
      final result = await LocalAudioAnalysisService().analyze(audioFile);
      if (!mounted) return;
      setState(() => analysisResult = result);

      showMessage(
        result.bpm == null
            ? 'गीत पढियो, तर स्पष्ट BPM pulse भेटिएन।'
            : 'Offline analysis complete: \${result.bpm!.toStringAsFixed(1)} BPM estimate.',
      );
    } catch (error) {
      if (!mounted) return;
      setState(() => analysisError = error.toString());
      showMessage('Audio analysis failed: $error');
    } finally {
      if (mounted) setState(() => analyzing = false);
    }
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Widget sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15, top: 25),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.bold,
          color: engineRed,
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  Widget _analysisMetric(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Colors.white54,
            fontSize: 10,
            letterSpacing: 1,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 17,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget panel({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: enginePanel,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white10),
      ),
      child: child,
    );
  }

  @override
  void dispose() {
    positionSubscription?.cancel();
    lyricsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: engineBg,
      appBar: AppBar(
        backgroundColor: engineBg,
        title: const Text(
          'BEAT & LYRICS ENGINE',
          style: TextStyle(
            color: engineRed,
            fontWeight: FontWeight.w900,
            fontSize: 17,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          panel(
            child: Column(
              children: [
                const Icon(
                  Icons.graphic_eq,
                  color: engineRed,
                  size: 55,
                ),
                const SizedBox(height: 12),
                const Text(
                  'DROVAX AUDIO INTELLIGENCE',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1,
                  ),
                ),
                const SizedBox(height: 7),
                const Text(
                  'Analyze music and synchronize lyrics.',
                  style: TextStyle(color: Colors.white54),
                ),
              ],
            ),
          ),

          sectionTitle('01. BEAT ANALYSIS'),

          panel(
            child: Column(
              children: [
                const Text(
                  'OFFLINE MUSIC ANALYSIS',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                    color: engineRed,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Analyze BPM, musical key, energy and an estimated mood locally on this phone. Exact beat timestamps are not included yet.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white54),
                ),
                const SizedBox(height: 15),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed:
                        analyzing ? null : analyzeAudio,
                    icon: const Icon(Icons.analytics),
                    label: Text(
                      analyzing
                          ? 'CHECKING...'
                          : 'ANALYZE SONG OFFLINE',
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: engineRed,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),

          if (analysisResult != null) ...[
            sectionTitle('ANALYSIS RESULTS'),
            panel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: _analysisMetric(
                          'TEMPO ESTIMATE',
                          analysisResult!.bpm == null
                              ? 'No clear pulse'
                              : '\${analysisResult!.bpm!.toStringAsFixed(1)} BPM',
                        ),
                      ),
                      Expanded(
                        child: _analysisMetric(
                          'PULSE STRENGTH',
                          '\${(analysisResult!.bpmStrength * 100).round()}%',
                        ),
                      ),
                    ],
                  ),
                  const Divider(color: Colors.white12, height: 24),
                  Row(
                    children: [
                      Expanded(
                        child: _analysisMetric(
                          'MUSICAL KEY',
                          analysisResult!.keyLabel.isEmpty
                              ? 'Unclear'
                              : analysisResult!.keyLabel,
                        ),
                      ),
                      Expanded(
                        child: _analysisMetric(
                          'ENERGY',
                          '\${(analysisResult!.energy * 100).round()}%',
                        ),
                      ),
                    ],
                  ),
                  const Divider(color: Colors.white12, height: 24),
                  _analysisMetric('MOOD ESTIMATE', analysisResult!.mood),
                  const SizedBox(height: 8),
                  Text(
                    'Duration: \${analysisResult!.duration.inMinutes}:\${(analysisResult!.duration.inSeconds % 60).toString().padLeft(2, '0')}',
                    style: const TextStyle(color: Colors.white60),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'This is an offline signal-based estimate, not AI understanding. Some songs may show half-time or double-time BPM. Exact beat timestamps are not generated yet.',
                    style: TextStyle(color: Colors.white54, fontSize: 11),
                  ),
                ],
              ),
            ),
          ],
          if (analysisError != null) ...[
            panel(
              child: Text(
                analysisError!,
                style: const TextStyle(color: Colors.redAccent),
              ),
            ),
          ],

          sectionTitle('02. LYRICS INPUT'),

          panel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Paste your song lyrics',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: lyricsController,
                  maxLines: 7,
                  decoration: InputDecoration(
                    hintText:
                        'Enter Nepali, Hindi or English lyrics...\nOne line per sentence.',
                    filled: true,
                    fillColor: Colors.black26,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                const SizedBox(height: 15),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: createLyrics,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: engineRed,
                      foregroundColor: Colors.white,
                    ),
                    child: const Text('GENERATE LYRICS TIMELINE'),
                  ),
                ),
              ],
            ),
          ),

          sectionTitle('03. LYRICS SYNCHRONIZATION'),

          panel(
            child: Column(
              children: [
                Row(
                  children: [
                    const Icon(Icons.music_note,
                        color: engineRed),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Current: ${position.inSeconds}s',
                        style: const TextStyle(
                          color: Colors.white70,
                        ),
                      ),
                    ),
                    Text('${lyrics.length} lines'),
                  ],
                ),
                const SizedBox(height: 15),
                if (lyrics.isEmpty)
                  const Text(
                    'Add lyrics above to start synchronization. The first line becomes active at its saved timestamp.',
                    style: TextStyle(color: Colors.white54),
                  ),
                ...List.generate(lyrics.length, (index) {
                  final active = index == currentLine;

                  return Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: active
                          ? engineRed.withValues(alpha: 0.2)
                          : Colors.black26,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: active
                            ? engineRed
                            : Colors.white10,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,
                      children: [
                        Text(
                          lyrics[index],
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: active
                                ? Colors.white
                                : Colors.white70,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Text(
                              '${timestamps[index].toStringAsFixed(1)}s',
                              style: const TextStyle(
                                color: engineRed,
                              ),
                            ),
                            const Spacer(),
                            IconButton(
                              onPressed: () =>
                                  adjustTimestamp(index, -0.5),
                              icon: const Icon(
                                  Icons.remove_circle_outline),
                            ),
                            IconButton(
                              onPressed: () =>
                                  setCurrentLineTime(index),
                              icon: const Icon(Icons.sync,
                                  color: engineRed),
                              tooltip: 'Sync to current audio time',
                            ),
                            IconButton(
                              onPressed: () =>
                                  adjustTimestamp(index, 0.5),
                              icon: const Icon(
                                  Icons.add_circle_outline),
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                }),
              ],
            ),
          ),

          sectionTitle('04. ENGINE STATUS'),

          panel(
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                StatusRow(
                  title: 'Manual Lyrics Editor',
                  active: true,
                ),
                StatusRow(
                  title: 'Lyrics Timeline',
                  active: true,
                ),
                StatusRow(
                  title: 'Online AI Recognition',
                  active: false,
                ),
                StatusRow(
                  title: 'Offline Speech Recognition',
                  active: false,
                ),
                StatusRow(
                  title: 'Offline BPM / Key / Energy Estimate',
                  active: true,
                ),
                StatusRow(
                  title: 'Exact Beat Timestamp Detection',
                  active: false,
                ),
              ],
            ),
          ),

          const SizedBox(height: 35),
          const Center(
            child: Text(
              'POWERED BY DROVAX AI STUDIO',
              style: TextStyle(
                color: Colors.white30,
                letterSpacing: 2,
                fontSize: 10,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class StatusRow extends StatelessWidget {
  final String title;
  final bool active;

  const StatusRow({
    super.key,
    required this.title,
    required this.active,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 9),
      child: Row(
        children: [
          Icon(
            active ? Icons.check_circle : Icons.lock_outline,
            color: active ? Colors.green : Colors.white38,
            size: 18,
          ),
          const SizedBox(width: 12),
          Expanded(child: Text(title)),
          Text(
            active ? 'READY' : 'NOT CONNECTED',
            style: TextStyle(
              fontSize: 10,
              color: active ? Colors.green : Colors.white38,
            ),
          ),
        ],
      ),
    );
  }
}
