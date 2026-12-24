
import 'package:flutter/material.dart';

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

  final List<Widget> pages = const [
    HomePage(),
    CreatePage(),
    EditorPage(),
    ProjectsPage(),
    SettingsPage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(child: pages[selectedIndex]),
      bottomNavigationBar: NavigationBar(
        backgroundColor: panel,
        indicatorColor: red.withOpacity(0.2),
        selectedIndex: selectedIndex,
        onDestinationSelected: (index) {
          setState(() => selectedIndex = index);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home, color: red),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.auto_awesome_outlined),
            selectedIcon: Icon(Icons.auto_awesome, color: red),
            label: 'Create',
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
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});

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
          'AI STUDIO  /  CREATE BEYOND LIMITS',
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
                'Turn your ideas\\ninto something powerful.',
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
          icon: Icons.auto_awesome,
          title: 'AI VIDEO CREATOR',
          subtitle: 'Create videos from your media',
          onTap: () => openPage(context, 1),
        ),
        FeatureCard(
          icon: Icons.graphic_eq,
          title: 'MUSIC LAB',
          subtitle: 'Explore your music projects',
          onTap: () => openPage(context, 1),
        ),
        FeatureCard(
          icon: Icons.movie_creation_outlined,
          title: 'VIDEO EDITOR',
          subtitle: 'Edit and arrange your clips',
          onTap: () => openPage(context, 2),
        ),
      ],
    );
  }

  void openPage(BuildContext context, int index) {
    final state = context.findAncestorStateOfType<_MainScreenState>();
    state?.setState(() => state.selectedIndex = index);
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

class CreatePage extends StatelessWidget {
  const CreatePage({super.key});

  @override
  Widget build(BuildContext context) {
    return ToolPage(
      title: 'AI CREATOR',
      subtitle: 'Start a new creative project.',
      items: const [
        'Create video from photos',
        'Create video from clips',
        'Music and beat analysis',
        'Lyrics and subtitles',
      ],
    );
  }
}

class EditorPage extends StatelessWidget {
  const EditorPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ToolPage(
      title: 'VIDEO EDITOR',
      subtitle: 'Your editing workspace.',
      items: const [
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
    return ToolPage(
      title: 'MY PROJECTS',
      subtitle: 'Your creative projects will appear here.',
      items: const ['No projects yet. Start creating!'],
    );
  }
}

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ToolPage(
      title: 'SETTINGS',
      subtitle: 'DROVAX AI STUDIO',
      items: const [
        'App information',
        'Language: Nepali / English',
        'Theme: Dark',
        'Version 1.0.0',
      ],
    );
  }
}

class ToolPage extends StatelessWidget {
  final String title;
  final String subtitle;
  final List<String> items;

  const ToolPage({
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
        Text(title,
            style: const TextStyle(
                fontSize: 27, fontWeight: FontWeight.w900)),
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
