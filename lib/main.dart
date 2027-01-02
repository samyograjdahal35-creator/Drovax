
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:just_audio/just_audio.dart';
import 'package:file_picker/file_picker.dart';

import 'beat_lyrics_engine.dart';
import 'project_store.dart';

void main() {
  runApp(const DrovaxApp());
}

const Color red = Color(0xFFE32636);
const Color bg = Color(0xFF090909);
const Color panel = Color(0xFF191919);

final AudioPlayer sharedPlayer = AudioPlayer();

class DrovaxApp extends StatelessWidget {
  const DrovaxApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'DROVAX AI STUDIO',
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: bg,
        colorScheme: const ColorScheme.dark(
          primary: red,
          secondary: Colors.redAccent,
        ),
        useMaterial3: true,
      ),
      home: const MainScreen(),
    );
  }
}

// MAIN NAVIGATION

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int selectedIndex = 0;
  final GlobalKey<_AiGeneratorPageState> aiGeneratorKey =
      GlobalKey<_AiGeneratorPageState>();

  late final List<Widget> pages = [
    const HomePage(),
    AiGeneratorPage(key: aiGeneratorKey),
    const MusicLab(),
    ProjectsPage(onRestore: restoreProject),
    const SettingsPage(),
  ];

  void restoreProject(Map<String, dynamic> project) {
    setState(() => selectedIndex = 1);
    aiGeneratorKey.currentState?.restoreProject(project);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: IndexedStack(
          index: selectedIndex,
          children: pages,
        ),
      ),
      bottomNavigationBar: NavigationBar(
        backgroundColor: const Color(0xFF111111),
        indicatorColor: red.withValues(alpha: 0.2),
        selectedIndex: selectedIndex,
        onDestinationSelected: (index) {
          setState(() => selectedIndex = index);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.auto_awesome),
            label: 'AI Create',
          ),
          NavigationDestination(
            icon: Icon(Icons.music_note),
            label: 'Music',
          ),
          NavigationDestination(
            icon: Icon(Icons.folder_outlined),
            label: 'Projects',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            label: 'Settings',
          ),
        ],
      ),
    );
  }
}

// HOME PAGE

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const SizedBox(height: 20),
        const Text(
          'DROVAX',
          style: TextStyle(
            fontSize: 36,
            fontWeight: FontWeight.w900,
            color: red,
            letterSpacing: 5,
          ),
        ),
        const Text(
          'AI VIDEO GENERATION STUDIO',
          style: TextStyle(
            color: Colors.white54,
            letterSpacing: 2,
            fontSize: 11,
          ),
        ),
        const SizedBox(height: 30),
        Container(
          padding: const EdgeInsets.all(25),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: const LinearGradient(
              colors: [
                Color(0xFF49121B),
                Color(0xFF171111),
              ],
            ),
          ),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.auto_awesome, color: red, size: 42),
              SizedBox(height: 15),
              Text(
                'Your Music. Your AI Video.',
                style: TextStyle(
                  fontSize: 23,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 8),
              Text(
                'Turn songs into anime, cinematic and creative videos.',
                style: TextStyle(color: Colors.white70),
              ),
            ],
          ),
        ),
        const SizedBox(height: 25),
        feature(
          Icons.movie_creation,
          'AI Video Generator',
          'Generator setup is available; video engine is pending',
        ),
        feature(
          Icons.graphic_eq,
          'Beat Sync',
          'Beat analysis engine is not connected yet',
        ),
        feature(
          Icons.lyrics,
          'Lyrics Animation',
          'Manual lyric timeline is available; auto-sync is pending',
        ),
        feature(
          Icons.palette,
          'Mood Detection',
          'Mood selection is available; auto-detection is pending',
        ),
      ],
    );
  }
}

Widget feature(IconData icon, String title, String subtitle) {
  return Container(
    margin: const EdgeInsets.only(bottom: 12),
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      color: panel,
      borderRadius: BorderRadius.circular(16),
    ),
    child: Row(
      children: [
        Icon(icon, color: red, size: 30),
        const SizedBox(width: 15),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                subtitle,
                style: const TextStyle(
                  color: Colors.white54,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

// AI VIDEO GENERATOR

class AiGeneratorPage extends StatefulWidget {
  const AiGeneratorPage({super.key});

  @override
  State<AiGeneratorPage> createState() => _AiGeneratorPageState();
}

class _AiGeneratorPageState extends State<AiGeneratorPage> {
  final TextEditingController lyricsController =
      TextEditingController();

  String sourceName = 'No audio or video selected';
  String sourcePath = '';
  String sourceType = '';

  String selectedMood = 'Auto Detect';
  String selectedStyle = 'Anime';
  String selectedRatio = '9:16';

  bool beatSync = true;
  bool animatedLyrics = true;
  bool useWatermark = true;
  bool loading = false;

  final List<String> moods = [
    'Auto Detect',
    'Sad',
    'Love',
    'Heartbreak',
    'Hype',
    'Chill',
    'Dreamy',
    'Motivational',
  ];

  final List<String> styles = [
    'Anime',
    'Cinematic',
    'Realistic',
    'Fantasy',
    'Auto Style',
  ];

  Future<void> pickMedia(bool isVideo) async {
    try {
      setState(() => loading = true);

      final PlatformFile? file = await FilePicker.pickFile(
        type: isVideo ? FileType.video : FileType.audio,
      );

      if (file == null) {
        if (mounted) {
          setState(() => loading = false);
        }
        return;
      }

      if (file.path == null) {
        throw Exception('File path unavailable');
      }

      if (!isVideo) {
        await sharedPlayer.stop();
        await sharedPlayer.setFilePath(file.path!);
      }

      if (!mounted) return;

      setState(() {
        sourceName = file.name;
        sourcePath = file.path!;
        sourceType = isVideo ? 'Video' : 'Audio';
        loading = false;
      });

      showMessage(
        isVideo
            ? 'Video selected. Audio extraction is a future integration.'
            : 'Audio selected successfully.',
      );
    } catch (e) {
      if (!mounted) return;

      setState(() => loading = false);
      showMessage('Import error: $e');
    }
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Widget sectionTitle(String number, String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 13),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: red.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              number,
              style: const TextStyle(
                color: red,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Text(
            title,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 15,
            ),
          ),
        ],
      ),
    );
  }

  Widget panelBox(Widget child) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(17),
      margin: const EdgeInsets.only(bottom: 17),
      decoration: BoxDecoration(
        color: panel,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: Colors.white10),
      ),
      child: child,
    );
  }

  Widget choiceChips(
    List<String> choices,
    String selected,
    ValueChanged<String> onSelected,
  ) {
    return Wrap(
      spacing: 8,
      runSpacing: 9,
      children: choices.map((choice) {
        final active = choice == selected;

        return ChoiceChip(
          label: Text(choice),
          selected: active,
          selectedColor: red.withValues(alpha: 0.25),
          backgroundColor: Colors.black26,
          side: BorderSide(
            color: active ? red : Colors.white12,
          ),
          labelStyle: TextStyle(
            color: active ? Colors.white : Colors.white70,
            fontWeight:
                active ? FontWeight.bold : FontWeight.normal,
          ),
          onSelected: (_) => onSelected(choice),
        );
      }).toList(),
    );
  }

  Future<String> persistProjectMedia() async {
    final sourceFile = File(sourcePath);
    if (!await sourceFile.exists()) return sourcePath;

    final appDirectory = await getApplicationDocumentsDirectory();
    final projectDirectory = Directory(
      p.join(appDirectory.path, 'drovax_projects'),
    );
    await projectDirectory.create(recursive: true);

    final normalizedSource = p.normalize(sourceFile.path);
    final normalizedProjectDirectory = p.normalize(projectDirectory.path);
    if (normalizedSource.startsWith(
      '$normalizedProjectDirectory${p.separator}',
    )) {
      return sourceFile.path;
    }

    final safeName = sourceName.replaceAll(
      RegExp(r'[^A-Za-z0-9._-]'),
      '_',
    );
    final destination = File(
      p.join(
        projectDirectory.path,
        '${DateTime.now().microsecondsSinceEpoch}_$safeName',
      ),
    );
    return (await sourceFile.copy(destination.path)).path;
  }

  Future<void> saveCurrentProject() async {
    if (sourcePath.isEmpty) {
      showMessage('Upload an audio file or video before saving a project.');
      return;
    }

    try {
      final persistentMediaPath = await persistProjectMedia();
      final now = DateTime.now();
      final project = <String, dynamic>{
        'id': now.microsecondsSinceEpoch.toString(),
        'name': sourceName,
        'sourceName': sourceName,
        'sourcePath': persistentMediaPath,
        'sourceType': sourceType,
        'lyrics': lyricsController.text,
        'mood': selectedMood,
        'style': selectedStyle,
        'ratio': selectedRatio,
        'beatSync': beatSync,
        'animatedLyrics': animatedLyrics,
        'watermark': useWatermark,
        'createdAt': now.toIso8601String(),
        'status': 'Editing setup saved',
      };

      await DrovaxProjectStore.saveProject(project);
      if (!mounted) return;
      showMessage('Project settings saved on this device.');
    } catch (e) {
      if (!mounted) return;
      showMessage('Could not save project: $e');
    }
  }

  Future<void> restoreProject(Map<String, dynamic> project) async {
    final savedPath = project['sourcePath']?.toString() ?? '';
    final savedType = project['sourceType']?.toString() ?? '';
    var mediaAvailable = false;

    if (savedPath.isNotEmpty) {
      try {
        mediaAvailable = await File(savedPath).exists();
        if (mediaAvailable && savedType == 'Audio') {
          await sharedPlayer.stop();
          await sharedPlayer.setFilePath(savedPath);
        }
      } catch (_) {
        mediaAvailable = false;
      }
    }

    if (!mounted) return;
    setState(() {
      sourceName = project['sourceName']?.toString() ??
          project['name']?.toString() ?? 'Saved project';
      sourcePath = mediaAvailable ? savedPath : '';
      sourceType = mediaAvailable ? savedType : '';
      lyricsController.text = project['lyrics']?.toString() ?? '';
      selectedMood = moods.contains(project['mood'])
          ? project['mood'].toString()
          : 'Auto Detect';
      selectedStyle = styles.contains(project['style'])
          ? project['style'].toString()
          : 'Anime';
      const ratios = ['9:16', '16:9', '1:1'];
      selectedRatio = ratios.contains(project['ratio'])
          ? project['ratio'].toString()
          : '9:16';
      beatSync = project['beatSync'] == true;
      animatedLyrics = project['animatedLyrics'] == true;
      useWatermark = project['watermark'] == true;
    });

    showMessage(
      mediaAvailable
          ? 'Project restored. You can continue editing.'
          : 'Project settings restored. Please select the original media again.',
    );
  }

  void prepareGeneration() {
    if (sourcePath.isEmpty) {
      showMessage('Please upload an MP3 or video first.');
      return;
    }

    showMessage(
      'Your settings are ready. The AI generation service '
      'and video rendering engine still need to be connected.',
    );
  }

  @override
  void dispose() {
    lyricsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        const Text(
          'DROVAX AI',
          style: TextStyle(
            color: red,
            fontSize: 30,
            fontWeight: FontWeight.w900,
            letterSpacing: 3,
          ),
        ),
        const Text(
          'VIDEO GENERATOR',
          style: TextStyle(
            color: Colors.white54,
            letterSpacing: 3,
            fontSize: 12,
          ),
        ),
        const SizedBox(height: 22),

        // MEDIA SOURCE

        panelBox(
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              sectionTitle('01', 'CHOOSE YOUR MEDIA'),
              const Text(
                'Upload a song or a video whose sound you want to use.',
                style: TextStyle(color: Colors.white54),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: loading
                          ? null
                          : () => pickMedia(false),
                      icon: const Icon(Icons.music_note),
                      label: const Text('UPLOAD MP3'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: red,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          vertical: 14,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 9),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: loading
                          ? null
                          : () => pickMedia(true),
                      icon: const Icon(Icons.video_library),
                      label: const Text('UPLOAD VIDEO'),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          vertical: 14,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(13),
                decoration: BoxDecoration(
                  color: Colors.black26,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Icon(
                      sourceType == 'Video'
                          ? Icons.video_file
                          : Icons.audio_file,
                      color: red,
                      size: 28,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment:
                            CrossAxisAlignment.start,
                        children: [
                          Text(
                            sourceName,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            sourceType.isEmpty
                                ? 'Waiting for media'
                                : '$sourceType selected',
                            style: const TextStyle(
                              color: Colors.white54,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (sourcePath.isNotEmpty)
                      const Icon(
                        Icons.check_circle,
                        color: Colors.green,
                      ),
                  ],
                ),
              ),
              if (loading)
                const Padding(
                  padding: EdgeInsets.only(top: 12),
                  child: LinearProgressIndicator(
                    color: red,
                  ),
                ),
            ],
          ),
        ),

        // LYRICS

        panelBox(
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              sectionTitle('02', 'SONG LYRICS'),
              const Text(
                'Manual lyrics input only. Automatic Nepali, Hindi and English '
                'recognition is not connected yet, and these lyrics are not '
                'sent to a video renderer in this version.',
                style: TextStyle(
                  color: Colors.white54,
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: lyricsController,
                maxLines: 6,
                decoration: InputDecoration(
                  hintText:
                      'Paste Nepali, English or Hindi lyrics...',
                  filled: true,
                  fillColor: Colors.black26,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: red),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Animated Lyrics'),
                subtitle: const Text(
                  'Plan word-by-word and line-by-line animation',
                  style: TextStyle(fontSize: 11),
                ),
                value: animatedLyrics,
                activeThumbColor: red,
                onChanged: (value) {
                  setState(() => animatedLyrics = value);
                },
              ),
            ],
          ),
        ),

        // MOOD

        panelBox(
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              sectionTitle('03', 'SONG MOOD'),
              const Text(
                'Choose a mood manually. Automatic mood detection is not connected yet.',
                style: TextStyle(color: Colors.white54, fontSize: 12),
              ),
              const SizedBox(height: 15),
              choiceChips(
                moods,
                selectedMood,
                (value) => setState(() => selectedMood = value),
              ),
            ],
          ),
        ),

        // VISUAL STYLE

        panelBox(
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              sectionTitle('04', 'VIDEO STYLE'),
              choiceChips(
                styles,
                selectedStyle,
                (value) => setState(() => selectedStyle = value),
              ),
            ],
          ),
        ),

        // BEAT ENGINE

        panelBox(
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              sectionTitle('05', 'BEAT SYNC ENGINE'),
              const Text(
                'Beat-synced scene planning is a future feature. '
                'The current version does not detect real music beats.',
                style: TextStyle(
                  color: Colors.white54,
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 10),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Beat-Synchronized Effects'),
                subtitle: const Text(
                  'Beat drops, bass pulses, zoom and flash effects',
                  style: TextStyle(fontSize: 11),
                ),
                value: beatSync,
                activeThumbColor: red,
                onChanged: (value) {
                  setState(() => beatSync = value);
                },
              ),
              const Divider(color: Colors.white12),
              const ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(
                  Icons.bolt,
                  color: red,
                ),
                title: Text('Beat Drop Transitions'),
                subtitle: Text(
                  'Plan quick cuts and visual changes on beat drops',
                  style: TextStyle(fontSize: 11),
                ),
              ),
              const ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(
                  Icons.blur_on,
                  color: red,
                ),
                title: Text('Mood-Based Effects'),
                subtitle: Text(
                  'Match effects to the selected song mood',
                  style: TextStyle(fontSize: 11),
                ),
              ),
            ],
          ),
        ),

        // VIDEO FORMAT

        panelBox(
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              sectionTitle('06', 'VIDEO FORMAT'),
              choiceChips(
                ['9:16', '16:9', '1:1'],
                selectedRatio,
                (value) => setState(() => selectedRatio = value),
              ),
              const SizedBox(height: 12),
              const Text(
                '9:16 for Reels and TikTok • 16:9 for YouTube',
                style: TextStyle(
                  color: Colors.white54,
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ),

        // WATERMARK

        panelBox(
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            secondary: const Icon(
              Icons.local_fire_department,
              color: red,
              size: 32,
            ),
            title: const Text('DROVAX Watermark'),
            subtitle: const Text(
              'Preference saved on this screen; watermark rendering is not connected yet',
              style: TextStyle(fontSize: 11),
            ),
            value: useWatermark,
            activeThumbColor: red,
            onChanged: (value) {
              setState(() => useWatermark = value);
            },
          ),
        ),

        // SAVE PROJECT

        SizedBox(
          height: 52,
          child: OutlinedButton.icon(
            onPressed: loading ? null : saveCurrentProject,
            icon: const Icon(Icons.save_outlined),
            label: const Text('SAVE PROJECT SETTINGS'),
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.white,
              side: const BorderSide(color: red),
            ),
          ),
        ),
        const SizedBox(height: 12),

        // GENERATE

        SizedBox(
          height: 58,
          child: ElevatedButton.icon(
            onPressed: loading ? null : prepareGeneration,
            icon: const Icon(Icons.auto_awesome),
            label: const Text(
              'CHECK GENERATION SETUP',
              style: TextStyle(
                fontWeight: FontWeight.w900,
                letterSpacing: 1,
              ),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: red,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
        ),

        const SizedBox(height: 18),
        const Center(
          child: Text(
            'DROVAX AI STUDIO',
            style: TextStyle(
              color: Colors.white30,
              letterSpacing: 3,
              fontSize: 10,
            ),
          ),
        ),
        const SizedBox(height: 20),
      ],
    );
  }
}

// MUSIC LAB

class MusicLab extends StatefulWidget {
  const MusicLab({super.key});

  @override
  State<MusicLab> createState() => _MusicLabState();
}

class _MusicLabState extends State<MusicLab> {
  String songName = 'No Song Selected';
  String? songPath;
  bool loading = false;

  Future<void> pickSong() async {
    try {
      setState(() => loading = true);

      final PlatformFile? file = await FilePicker.pickFile(
        type: FileType.audio,
      );

      if (file == null) {
        if (mounted) setState(() => loading = false);
        return;
      }

      if (file.path == null) {
        throw Exception('Audio file path unavailable');
      }

      await sharedPlayer.stop();
      await sharedPlayer.setFilePath(file.path!);

      if (!mounted) return;

      setState(() {
        songName = file.name;
        songPath = file.path!;
        loading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() => loading = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Audio error: $e')),
      );
    }
  }

  String formatTime(Duration duration) {
    final minutes =
        duration.inMinutes.toString().padLeft(2, '0');
    final seconds =
        (duration.inSeconds % 60).toString().padLeft(2, '0');

    return '$minutes:$seconds';
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text(
          'MUSIC LAB',
          style: TextStyle(
            fontSize: 29,
            fontWeight: FontWeight.w900,
            color: red,
            letterSpacing: 3,
          ),
        ),
        const Text(
          'Your music. Your creativity.',
          style: TextStyle(color: Colors.white54),
        ),
        const SizedBox(height: 25),
        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: panel,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            children: [
              const Icon(
                Icons.graphic_eq,
                size: 100,
                color: red,
              ),
              const SizedBox(height: 15),
              Text(
                songName,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 20),
              StreamBuilder<Duration?>(
                stream: sharedPlayer.durationStream,
                builder: (context, snapshot) {
                  final duration = snapshot.data ?? Duration.zero;

                  return StreamBuilder<Duration>(
                    stream: sharedPlayer.positionStream,
                    builder: (context, positionSnapshot) {
                      final position =
                          positionSnapshot.data ?? Duration.zero;

                      final maxValue =
                          duration.inMilliseconds > 0
                              ? duration.inMilliseconds.toDouble()
                              : 1.0;

                      final currentValue = position
                          .inMilliseconds
                          .toDouble()
                          .clamp(0.0, maxValue);

                      return Column(
                        children: [
                          Slider(
                            min: 0,
                            max: maxValue,
                            value: currentValue,
                            activeColor: red,
                            onChanged: duration == Duration.zero
                                ? null
                                : (value) {
                                    sharedPlayer.seek(
                                      Duration(
                                        milliseconds: value.round(),
                                      ),
                                    );
                                  },
                          ),
                          Row(
                            mainAxisAlignment:
                                MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                formatTime(position),
                                style: const TextStyle(
                                  color: Colors.white54,
                                ),
                              ),
                              Text(
                                formatTime(duration),
                                style: const TextStyle(
                                  color: Colors.white54,
                                ),
                              ),
                            ],
                          ),
                        ],
                      );
                    },
                  );
                },
              ),
              const SizedBox(height: 15),
              StreamBuilder<PlayerState>(
                stream: sharedPlayer.playerStateStream,
                builder: (context, snapshot) {
                  final playing =
                      snapshot.data?.playing ?? false;

                  final completed =
                      snapshot.data?.processingState ==
                          ProcessingState.completed;

                  return Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      IconButton(
                        onPressed: () {
                          sharedPlayer.seek(Duration.zero);
                        },
                        icon: const Icon(Icons.replay),
                      ),
                      IconButton(
                        iconSize: 55,
                        color: red,
                        onPressed: () async {
                          if (playing) {
                            await sharedPlayer.pause();
                          } else if (completed) {
                            await sharedPlayer.seek(Duration.zero);
                            await sharedPlayer.play();
                          } else {
                            await sharedPlayer.play();
                          }
                        },
                        icon: Icon(
                          playing
                              ? Icons.pause_circle
                              : Icons.play_circle,
                        ),
                      ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        SizedBox(
          height: 55,
          child: ElevatedButton.icon(
            onPressed: loading ? null : pickSong,
            icon: const Icon(Icons.upload_file),
            label: Text(
              loading ? 'LOADING...' : 'UPLOAD YOUR SONG',
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: red,
              foregroundColor: Colors.white,
            ),
          ),
        ),
        const SizedBox(height: 20),
        SizedBox(
          height: 55,
          child: OutlinedButton.icon(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => BeatLyricsEngine(
                    player: sharedPlayer,
                    audioFile: songPath == null ? null : File(songPath!),
                  ),
                ),
              );
            },
            icon: const Icon(Icons.graphic_eq),
            label: const Text('OPEN BEAT & LYRICS ENGINE'),
          ),
        ),
      ],
    );
  }
}

// PROJECTS

class ProjectsPage extends StatefulWidget {
  final ValueChanged<Map<String, dynamic>> onRestore;

  const ProjectsPage({super.key, required this.onRestore});

  @override
  State<ProjectsPage> createState() => _ProjectsPageState();
}

class _ProjectsPageState extends State<ProjectsPage> {
  late Future<List<Map<String, dynamic>>> projectsFuture;

  @override
  void initState() {
    super.initState();
    projectsFuture = DrovaxProjectStore.getProjects();
  }

  void refreshProjects() {
    setState(() {
      projectsFuture = DrovaxProjectStore.getProjects();
    });
  }

  Future<void> deleteProject(String id) async {
    await DrovaxProjectStore.deleteProject(id);
    if (!mounted) return;
    refreshProjects();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Project removed from this device.')),
    );
  }

  Future<void> renameProject(Map<String, dynamic> project) async {
    final id = project['id']?.toString() ?? '';
    if (id.isEmpty) return;

    final controller = TextEditingController(
      text: project['name']?.toString() ?? '',
    );
    final newName = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: panel,
        title: const Text('Rename project'),
        content: TextField(
          controller: controller,
          autofocus: true,
          maxLength: 60,
          decoration: const InputDecoration(
            labelText: 'Project name',
            hintText: 'Enter a project name',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('CANCEL'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, controller.text.trim()),
            style: ElevatedButton.styleFrom(backgroundColor: red),
            child: const Text('SAVE'),
          ),
        ],
      ),
    );
    controller.dispose();

    if (newName == null || newName.trim().isEmpty) return;
    await DrovaxProjectStore.renameProject(id, newName);
    if (!mounted) return;
    refreshProjects();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Project renamed.')),
    );
  }

  Future<void> duplicateProject(String id) async {
    final copy = await DrovaxProjectStore.duplicateProject(id);
    if (!mounted || copy == null) return;
    refreshProjects();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Project duplicated.')),
    );
  }

  void showProjectDetails(Map<String, dynamic> project) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: panel,
        title: Text(
          project['name']?.toString() ?? 'Saved project',
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _detail('Media', project['sourceType']),
              _detail('Mood', project['mood']),
              _detail('Style', project['style']),
              _detail('Format', project['ratio']),
              _detail('Beat sync', project['beatSync'] == true ? 'On' : 'Off'),
              _detail('Animated lyrics', project['animatedLyrics'] == true ? 'On' : 'Off'),
              _detail('Watermark preference', project['watermark'] == true ? 'On' : 'Off'),
              const SizedBox(height: 10),
              const Text(
                'This saves project settings and file location only. '
                'It does not create or export a video.',
                style: TextStyle(color: Colors.white54, fontSize: 12),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('CLOSE'),
          ),
        ],
      ),
    );
  }

  Widget _detail(String label, dynamic value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 112,
            child: Text(label, style: const TextStyle(color: Colors.white54)),
          ),
          Expanded(child: Text(value?.toString() ?? 'Not set')),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: () async => refreshProjects(),
      color: red,
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            'MY PROJECTS',
            style: TextStyle(
              color: red,
              fontSize: 27,
              fontWeight: FontWeight.w900,
              letterSpacing: 2,
            ),
          ),
          const Text(
            'Saved editing setups on this device',
            style: TextStyle(color: Colors.white54),
          ),
          const SizedBox(height: 20),
          FutureBuilder<List<Map<String, dynamic>>>(
            future: projectsFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(
                  child: Padding(
                    padding: EdgeInsets.all(35),
                    child: CircularProgressIndicator(color: red),
                  ),
                );
              }

              if (snapshot.hasError) {
                return const Text(
                  'Could not load saved projects.',
                  style: TextStyle(color: Colors.white54),
                );
              }

              final projects = snapshot.data ?? [];
              if (projects.isEmpty) {
                return Container(
                  padding: const EdgeInsets.all(25),
                  decoration: BoxDecoration(
                    color: panel,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Column(
                    children: [
                      Icon(Icons.folder_open, color: red, size: 52),
                      SizedBox(height: 12),
                      Text(
                        'No saved projects yet',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      SizedBox(height: 6),
                      Text(
                        'Open AI Create, choose your media and tap SAVE PROJECT SETTINGS.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.white54, fontSize: 12),
                      ),
                    ],
                  ),
                );
              }

              return Column(
                children: projects.map((project) {
                  final id = project['id']?.toString() ?? '';
                  final created = DateTime.tryParse(
                    project['createdAt']?.toString() ?? '',
                  );
                  final dateText = created == null
                      ? 'Saved project'
                      : 'Saved ${created.toLocal().toString().substring(0, 16)}';

                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    decoration: BoxDecoration(
                      color: panel,
                      borderRadius: BorderRadius.circular(15),
                      border: Border.all(color: Colors.white10),
                    ),
                    child: ListTile(
                      onTap: () => showProjectDetails(project),
                      leading: const Icon(Icons.movie_creation_outlined, color: red, size: 30),
                      title: Text(
                        project['name']?.toString() ?? 'Untitled project',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      subtitle: Text(
                        '$dateText\n${project['style'] ?? 'Style not set'} • ${project['ratio'] ?? 'Ratio not set'}',
                        style: const TextStyle(color: Colors.white54, fontSize: 11),
                      ),
                      isThreeLine: true,
                      trailing: PopupMenuButton<String>(
                        icon: const Icon(Icons.more_vert, color: Colors.white70),
                        onSelected: (action) {
                          switch (action) {
                            case 'restore':
                              widget.onRestore(project);
                              break;
                            case 'rename':
                              renameProject(project);
                              break;
                            case 'duplicate':
                              duplicateProject(id);
                              break;
                            case 'delete':
                              deleteProject(id);
                              break;
                          }
                        },
                        itemBuilder: (context) => const [
                          PopupMenuItem(
                            value: 'restore',
                            child: ListTile(
                              dense: true,
                              leading: Icon(Icons.edit_outlined),
                              title: Text('Restore in editor'),
                            ),
                          ),
                          PopupMenuItem(
                            value: 'rename',
                            child: ListTile(
                              dense: true,
                              leading: Icon(Icons.drive_file_rename_outline),
                              title: Text('Rename'),
                            ),
                          ),
                          PopupMenuItem(
                            value: 'duplicate',
                            child: ListTile(
                              dense: true,
                              leading: Icon(Icons.copy_outlined),
                              title: Text('Duplicate'),
                            ),
                          ),
                          PopupMenuItem(
                            value: 'delete',
                            child: ListTile(
                              dense: true,
                              leading: Icon(Icons.delete_outline),
                              title: Text('Delete'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              );
            },
          ),
        ],
      ),
    );
  }
}

// SETTINGS

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const SimplePage(
      title: 'SETTINGS',
      subtitle: 'DROVAX AI STUDIO',
      icon: Icons.settings,
    );
  }
}

// COMMON PAGE

class SimplePage extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;

  const SimplePage({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: red, size: 65),
          const SizedBox(height: 20),
          Text(
            title,
            style: const TextStyle(
              fontSize: 25,
              fontWeight: FontWeight.bold,
              color: red,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            subtitle,
            style: const TextStyle(color: Colors.white54),
          ),
        ],
      ),
    );
  }
}
