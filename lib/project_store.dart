import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Local persistence for DROVAX project setup metadata.
///
/// Media files are stored separately in the app documents directory; this
/// store only keeps lightweight project metadata and source-file references.
class DrovaxProjectStore {
  static const String _storageKey = 'drovax_saved_projects_v1';

  static Future<List<Map<String, dynamic>>> getProjects() async {
    final preferences = await SharedPreferences.getInstance();
    final raw = preferences.getString(_storageKey);
    if (raw == null || raw.trim().isEmpty) return <Map<String, dynamic>>[];

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return <Map<String, dynamic>>[];

      final projects = <Map<String, dynamic>>[];
      for (final item in decoded) {
        if (item is! Map) continue;
        final project = Map<String, dynamic>.from(item);
        final id = project['id']?.toString().trim() ?? '';
        if (id.isEmpty) continue;
        project['id'] = id;
        projects.add(project);
      }

      projects.sort((a, b) {
        final aDate = DateTime.tryParse(a['updatedAt']?.toString() ??
            a['createdAt']?.toString() ?? '');
        final bDate = DateTime.tryParse(b['updatedAt']?.toString() ??
            b['createdAt']?.toString() ?? '');
        return (bDate ?? DateTime.fromMillisecondsSinceEpoch(0))
            .compareTo(aDate ?? DateTime.fromMillisecondsSinceEpoch(0));
      });
      return projects;
    } on FormatException {
      // A damaged local preference must not crash the Projects screen.
      return <Map<String, dynamic>>[];
    } on TypeError {
      return <Map<String, dynamic>>[];
    }
  }

  static Future<void> _writeProjects(
    List<Map<String, dynamic>> projects,
  ) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(_storageKey, jsonEncode(projects));
  }

  static Future<void> saveProject(Map<String, dynamic> project) async {
    final id = project['id']?.toString().trim() ?? '';
    if (id.isEmpty) {
      throw ArgumentError.value(project['id'], 'id', 'Project ID is required.');
    }

    final projects = await getProjects();
    projects.removeWhere((item) => item['id'] == id);
    projects.insert(0, Map<String, dynamic>.from(project)..['id'] = id);
    await _writeProjects(projects);
  }

  static Future<void> renameProject(String id, String name) async {
    final cleanId = id.trim();
    final cleanName = name.trim();
    if (cleanId.isEmpty || cleanName.isEmpty) return;

    final projects = await getProjects();
    final index = projects.indexWhere((item) => item['id'] == cleanId);
    if (index < 0) return;

    projects[index]['name'] = cleanName;
    projects[index]['updatedAt'] = DateTime.now().toIso8601String();
    await _writeProjects(projects);
  }

  static Future<Map<String, dynamic>?> duplicateProject(String id) async {
    final cleanId = id.trim();
    if (cleanId.isEmpty) return null;

    final projects = await getProjects();
    final originalIndex = projects.indexWhere((item) => item['id'] == cleanId);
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
    final cleanId = id.trim();
    if (cleanId.isEmpty) return;
    final projects = await getProjects();
    projects.removeWhere((item) => item['id'] == cleanId);
    await _writeProjects(projects);
  }
}
