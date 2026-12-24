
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

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [
      const HomePage(),
      const MusicLab(),
      const EditorPage(),
      const ProjectsPage(),
      const SettingsPage(),
    ];

    return Scaffold(
      body: SafeArea(
        child: pages[selectedIndex],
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
            icon: Icon(Icons.music_note),
            label: 'Music',
          ),
          NavigationDestination(
            icon: Icon(Icons.movie_creation_outlined),
            label: 'Editor',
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
            fontSize: 35,
            fontWeight: FontWeight.w900,
            color: red,
            letterSpacing: 5,
          ),
        ),
        const Text(
          'AI CREATIVE STUDIO',
          style: TextStyle(
            color: Colors.white54,
            letterSpacing: 3,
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
              Icon(Icons.auto_awesome, color: red, size: 40),
              SizedBox(height: 15),
              Text(
                'Create Beyond Limits',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 8),
              Text(
                'Transform your music into cinematic creations.',
                style: TextStyle(color: Colors.white70),
              ),
            ],
          ),
        ),
        const SizedBox(height: 25),
        feature(
          Icons.music_note,
          'Music Lab',
          'Upload and play your songs',
        ),
        feature(
          Icons.graphic_eq,
          'Beat Engine',
          'Analyze music rhythm',
        ),
        feature(
          Icons.lyrics,
          'Lyrics Studio',
          'Synchronize your lyrics',
        ),
        feature(
          Icons.movie,
          'Video Editor',
          'Create cinematic videos',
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
        if (mounted) {
          setState(() => loading = false);
        }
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
        SnackBar(
          content: Text('Audio error: $e'),
        ),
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
                  final duration =
                      snapshot.data ?? Duration.zero;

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
                            onChanged:
                                duration == Duration.zero
                                    ? null
                                    : (value) {
                                        sharedPlayer.seek(
                                          Duration(
                                            milliseconds:
                                                value.round(),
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
            label: const Text(
              'OPEN BEAT & LYRICS ENGINE',
            ),
          ),
        ),
      ],
    );
  }
}

// EDITOR PAGE

class EditorPage extends StatelessWidget {
  const EditorPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const SimplePage(
      title: 'VIDEO EDITOR',
      subtitle: 'Cinematic editing workspace',
      icon: Icons.movie_creation,
    );
  }
}

// PROJECTS PAGE

class ProjectsPage extends StatelessWidget {
  const ProjectsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const SimplePage(
      title: 'MY PROJECTS',
      subtitle: 'Your projects will appear here.',
      icon: Icons.folder,
    );
  }
}

// SETTINGS PAGE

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
          Icon(
            icon,
            color: red,
            size: 65,
          ),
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
            style: const TextStyle(
              color: Colors.white54,
            ),
          ),
        ],
      ),
    );
  }
}
