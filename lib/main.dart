
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:just_audio/just_audio.dart';

void main() {
  runApp(const DrovaxApp());
}

const Color bg = Color(0xFF080808);
const Color red = Color(0xFFE50925);
const Color panel = Color(0xFF171717);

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
        colorScheme: ColorScheme.fromSeed(
          seedColor: red,
          brightness: Brightness.dark,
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
      HomePage(onNavigate: navigate),
      const MusicLabPage(),
      const EditorPage(),
      const ProjectsPage(),
      const SettingsPage(),
    ];

    return Scaffold(
      body: SafeArea(child: pages[selectedIndex]),
      bottomNavigationBar: NavigationBar(
        backgroundColor: panel,
        indicatorColor: red.withOpacity(0.2),
        selectedIndex: selectedIndex,
        onDestinationSelected: navigate,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home, color: red),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.graphic_eq),
            selectedIcon: Icon(Icons.graphic_eq, color: red),
            label: 'Music Lab',
          ),
          NavigationDestination(
            icon: Icon(Icons.movie_outlined),
            selectedIcon: Icon(Icons.movie, color: red),
            label: 'Editor',
          ),
          NavigationDestination(
            icon: Icon(Icons.folder_outlined),
            selectedIcon: Icon(Icons.folder, color: red),
            label: 'Projects',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings, color: red),
            label: 'Settings',
          ),
        ],
      ),
    );
  }

  void navigate(int index) {
    setState(() => selectedIndex = index);
  }
}

class HomePage extends StatelessWidget {
  final ValueChanged<int> onNavigate;

  const HomePage({super.key, required this.onNavigate});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const SizedBox(height: 15),
        const Text(
          'DROVAX',
          style: TextStyle(
            fontSize: 34,
            fontWeight: FontWeight.w900,
            letterSpacing: 5,
          ),
        ),
        const Text(
          'AI STUDIO / CREATE BEYOND LIMITS',
          style: TextStyle(color: red, letterSpacing: 2, fontSize: 11),
        ),
        const SizedBox(height: 30),
        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: panel,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: red.withOpacity(0.5)),
          ),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('YOUR CREATIVE SPACE',
                  style: TextStyle(color: Colors.white54, fontSize: 12)),
              SizedBox(height: 12),
              Text(
                'Turn your ideas\ninto something powerful.',
                style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 12),
              Text(
                'Create videos. Edit music. Build your style.',
                style: TextStyle(color: Colors.white60),
              ),
            ],
          ),
        ),
        const SizedBox(height: 25),
        const Text('WORKSPACE',
            style: TextStyle(fontSize: 13, color: Colors.white54)),
        const SizedBox(height: 12),
        FeatureCard(
          icon: Icons.graphic_eq,
          title: 'MUSIC LAB',
          subtitle: 'Upload and play your music',
          onTap: () => onNavigate(1),
        ),
        FeatureCard(
          icon: Icons.auto_awesome,
          title: 'AI VIDEO CREATOR',
          subtitle: 'Create videos from your media',
          onTap: () => onNavigate(1),
        ),
        FeatureCard(
          icon: Icons.movie_creation_outlined,
          title: 'VIDEO EDITOR',
          subtitle: 'Edit and arrange your clips',
          onTap: () => onNavigate(2),
        ),
      ],
    );
  }
}

class FeatureCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const FeatureCard({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: panel,
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        onTap: onTap,
        leading: Icon(icon, color: red, size: 30),
        title: Text(title,
            style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
      ),
    );
  }
}

class MusicLabPage extends StatefulWidget {
  const MusicLabPage({super.key});

  @override
  State<MusicLabPage> createState() => _MusicLabPageState();
}

class _MusicLabPageState extends State<MusicLabPage> {
  final AudioPlayer player = AudioPlayer();

  String? songName;
  String? errorMessage;
  bool loading = false;

  @override
  void dispose() {
    player.dispose();
    super.dispose();
  }

  Future<void> pickSong() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.audio,
        allowMultiple: false,
      );

      if (result == null || result.files.isEmpty) return;

      final file = result.files.single;
      final path = file.path;

      if (path == null) {
        setState(() {
          errorMessage = 'Could not access this audio file.';
        });
        return;
      }

      setState(() {
        loading = true;
        errorMessage = null;
      });

      await player.setFilePath(path);

      if (!mounted) return;

      setState(() {
        songName = file.name;
        loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        loading = false;
        errorMessage = 'Unable to load audio. Please try another file.';
      });
    }
  }

  String formatTime(Duration? duration) {
    if (duration == null) return '00:00';

    final minutes = duration.inMinutes;
    final seconds = duration.inSeconds.remainder(60);

    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const SizedBox(height: 15),
        const Text(
          'MUSIC LAB',
          style: TextStyle(fontSize: 29, fontWeight: FontWeight.w900),
        ),
        const SizedBox(height: 7),
        const Text(
          'Your music starts here.',
          style: TextStyle(color: Colors.white54),
        ),
        const SizedBox(height: 28),
        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: panel,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: red.withOpacity(0.5)),
          ),
          child: Column(
            children: [
              const Icon(
                Icons.graphic_eq,
                color: red,
                size: 65,
              ),
              const SizedBox(height: 15),
              const Text(
                'UPLOAD YOUR SONG',
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Choose an audio file from your phone.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white54),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: red,
                    padding: const EdgeInsets.all(15),
                  ),
                  onPressed: loading ? null : pickSong,
                  icon: const Icon(Icons.upload_file),
                  label: const Text('SELECT MUSIC'),
                ),
              ),
              if (loading) ...[
                const SizedBox(height: 15),
                const CircularProgressIndicator(color: red),
              ],
              if (errorMessage != null) ...[
                const SizedBox(height: 12),
                Text(
                  errorMessage!,
                  style: const TextStyle(color: Colors.redAccent),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 25),
        const Text(
          'NOW PLAYING',
          style: TextStyle(color: Colors.white54, fontSize: 12),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: panel,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Column(
            children: [
              const Icon(Icons.album, color: red, size: 55),
              const SizedBox(height: 12),
              Text(
                songName ?? 'No song selected',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 15),
              StreamBuilder<Duration>(
                stream: player.positionStream,
                builder: (context, snapshot) {
                  final position = snapshot.data ?? Duration.zero;
                  final duration = player.duration ?? Duration.zero;

                  final maxValue = duration.inMilliseconds > 0
                      ? duration.inMilliseconds.toDouble()
                      : 1.0;

                  final currentValue = position.inMilliseconds
                      .toDouble()
                      .clamp(0.0, maxValue);

                  return Column(
                    children: [
                      Slider(
                        activeColor: red,
                        inactiveColor: Colors.white24,
                        min: 0,
                        max: maxValue,
                        value: currentValue,
                        onChanged: duration.inMilliseconds == 0
                            ? null
                            : (value) {
                                player.seek(
                                  Duration(milliseconds: value.toInt()),
                                );
                              },
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(formatTime(position)),
                          Text(formatTime(duration)),
                        ],
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 12),
              StreamBuilder<PlayerState>(
                stream: player.playerStateStream,
                builder: (context, snapshot) {
                  final state = snapshot.data;
                  final playing = state?.playing ?? false;

                  return Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      IconButton(
                        iconSize: 35,
                        onPressed: songName == null
                            ? null
                            : () => player.seek(Duration.zero),
                        icon: const Icon(Icons.replay),
                      ),
                      const SizedBox(width: 15),
                      IconButton.filled(
                        style: IconButton.styleFrom(
                          backgroundColor: red,
                          fixedSize: const Size(65, 65),
                        ),
                        iconSize: 34,
                        onPressed: songName == null
                            ? null
                            : () {
                                if (playing) {
                                  player.pause();
                                } else {
                                  player.play();
                                }
                              },
                        icon: Icon(
                          playing ? Icons.pause : Icons.play_arrow,
                        ),
                      ),
                      const SizedBox(width: 15),
                      IconButton(
                        iconSize: 35,
                        onPressed: songName == null
                            ? null
                            : () => player.seek(
                                  player.position + const Duration(seconds: 10),
                                ),
                        icon: const Icon(Icons.forward_10),
                      ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        const Text(
          'NEXT: BEAT ANALYSIS + LYRICS SYNC',
          textAlign: TextAlign.center,
          style: TextStyle(color: red, fontSize: 12),
        ),
      ],
    );
  }
}

class EditorPage extends StatelessWidget {
  const EditorPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const SimplePage(
      title: 'VIDEO EDITOR',
      subtitle: 'Your editing workspace.',
      items: [
        'Import video clips',
        'Arrange timeline',
        'Add transitions',
        'Add text and subtitles',
        'Export video',
      ],
    );
  }
}

class ProjectsPage extends StatelessWidget {
  const ProjectsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const SimplePage(
      title: 'MY PROJECTS',
      subtitle: 'Your creative projects will appear here.',
      items: ['No projects yet. Start creating!'],
    );
  }
}

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const SimplePage(
      title: 'SETTINGS',
      subtitle: 'DROVAX AI STUDIO',
      items: [
        'App information',
        'Language: Nepali / English',
        'Theme: Dark',
        'Version 1.0.0',
      ],
    );
  }
}

class SimplePage extends StatelessWidget {
  final String title;
  final String subtitle;
  final List<String> items;

  const SimplePage({
    super.key,
    required this.title,
    required this.subtitle,
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const SizedBox(height: 20),
        Text(
          title,
          style: const TextStyle(
            fontSize: 27,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 8),
        Text(subtitle, style: const TextStyle(color: Colors.white54)),
        const SizedBox(height: 25),
        for (final item in items)
          Card(
            color: panel,
            child: ListTile(
              leading: const Icon(Icons.circle, color: red, size: 10),
              title: Text(item),
            ),
          ),
      ],
    );
  }
}
