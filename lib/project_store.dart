import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class DrovaxProjectStore {
  static const String _storageKey = 'drovax_saved_projects_v1';

  static Future<List<Map<String, dynamic>>> getProjects() async {
    final preferences = await SharedPreferences.getInstance();
    final raw = preferences.getString(_storageKey);

    if (raw == null || raw.isEmpty) return [];

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return [];

      return decoded
          .whereType<Map>()
          .map((item) => Map<String, dynamic>.from(item))
          .toList()
        ..sort((a, b) {
          final aDate = DateTime.tryParse(a['createdAt']?.toString() ?? '');
          final bDate = DateTime.tryParse(b['createdAt']?.toString() ?? '');
          return (bDate ?? DateTime.fromMillisecondsSinceEpoch(0))
              .compareTo(aDate ?? DateTime.fromMillisecondsSinceEpoch(0));
        });
    } catch (_) {
      return [];
    }
  }

  static Future<void> saveProject(Map<String, dynamic> project) async {
    final preferences = await SharedPreferences.getInstance();
    final projects = await getProjects();

    projects.removeWhere((item) => item['id'] == project['id']);
    projects.insert(0, project);

    await preferences.setString(_storageKey, jsonEncode(projects));
  }

  static Future<void> renameProject(String id, String name) async {
    final cleanName = name.trim();
    if (cleanName.isEmpty) return;

    final preferences = await SharedPreferences.getInstance();
    final projects = await getProjects();
    final index = projects.indexWhere((item) => item['id'] == id);
    if (index < 0) return;

    projects[index]['name'] = cleanName;
    projects[index]['updatedAt'] = DateTime.now().toIso8601String();
    await preferences.setString(_storageKey, jsonEncode(projects));
  }

  static Future<Map<String, dynamic>?> duplicateProject(String id) async {
    final projects = await getProjects();
    final originalIndex = projects.indexWhere((item) => item['id'] == id);
    if (originalIndex < 0) return null;

    final original = projects[originalIndex];
    final now = DateTime.now();
    final copy = Map<String, dynamic>.from(original)
      ..['id'] = now.microsecondsSinceEpoch.toString()
      ..['name'] = 'Copy of ${original['name'] ?? 'Untitled project'}'
      ..['createdAt'] = now.toIso8601String()
      ..['updatedAt'] = now.toIso8601String()
      ..['status'] = 'Editing setup duplicated';

    await saveProject(copy);
    return copy;
  }

  static Future<void> deleteProject(String id) async {
    final preferences = await SharedPreferences.getInstance();
    final projects = await getProjects();
    projects.removeWhere((item) => item['id'] == id);
    await preferences.setString(_storageKey, jsonEncode(projects));
  }
}
