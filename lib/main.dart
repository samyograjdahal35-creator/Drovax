
import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'package:file_picker/file_picker.dart';

import 'beat_lyrics_engine.dart';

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

  final List<Widget> pages = const [
    HomePage(),
    AiGeneratorPage(),
    MusicLab(),
    ProjectsPage(),
    SettingsPage(),
  ];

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

class ProjectsPage extends StatelessWidget {
  const ProjectsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const SimplePage(
      title: 'MY PROJECTS',
      subtitle: 'Your generated videos will appear here.',
      icon: Icons.folder,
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
