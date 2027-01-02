import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:drovax_ai_studio/project_store.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('saves and reads a project with lifecycle timestamps', () async {
    await DrovaxProjectStore.saveProject({
      'id': 'one',
      'name': 'First project',
      'createdAt': '2026-12-29T10:00:00.000',
    });

    final projects = await DrovaxProjectStore.getProjects();
    expect(projects, hasLength(1));
    expect(projects.single['name'], 'First project');
    expect(projects.single['createdAt'], '2026-12-29T10:00:00.000');
    expect(DateTime.tryParse(projects.single['updatedAt']), isNotNull);
  });

  test('saving the same ID updates without losing original creation time', () async {
    await DrovaxProjectStore.saveProject({
      'id': 'one',
      'name': 'Old',
      'createdAt': '2026-12-29T10:00:00.000',
    });
    await DrovaxProjectStore.saveProject({'id': 'one', 'name': 'New'});

    final projects = await DrovaxProjectStore.getProjects();
    expect(projects, hasLength(1));
    expect(projects.single['name'], 'New');
    expect(projects.single['createdAt'], '2026-12-29T10:00:00.000');
    expect(DateTime.tryParse(projects.single['updatedAt']), isNotNull);
  });

  test('rejects a project without an ID', () async {
    expect(
      () => DrovaxProjectStore.saveProject({'name': 'Missing ID'}),
      throwsArgumentError,
    );
  });

  test('trims names when renaming and ignores blank names', () async {
    await DrovaxProjectStore.saveProject({'id': 'one', 'name': 'Old'});
    await DrovaxProjectStore.renameProject('one', '  New name  ');
    await DrovaxProjectStore.renameProject('one', '   ');

    final projects = await DrovaxProjectStore.getProjects();
    expect(projects.single['name'], 'New name');
  });

  test('duplicates a project with a new ID and copied settings', () async {
    await DrovaxProjectStore.saveProject({
      'id': 'one',
      'name': 'Original',
      'style': 'Anime',
    });

    final copy = await DrovaxProjectStore.duplicateProject('one');
    expect(copy, isNotNull);
    expect(copy!['id'], isNot('one'));
    expect(copy['name'], 'Copy of Original');
    expect(copy['style'], 'Anime');
    expect(await DrovaxProjectStore.getProjects(), hasLength(2));
  });

  test('returns null when duplicating a missing project', () async {
    expect(await DrovaxProjectStore.duplicateProject('missing'), isNull);
  });

  test('deletes only the selected project', () async {
    await DrovaxProjectStore.saveProject({'id': 'one', 'name': 'One'});
    await DrovaxProjectStore.saveProject({'id': 'two', 'name': 'Two'});
    await DrovaxProjectStore.deleteProject('one');

    final projects = await DrovaxProjectStore.getProjects();
    expect(projects, hasLength(1));
    expect(projects.single['id'], 'two');
  });

  test('ignores malformed records and projects without IDs', () async {
    SharedPreferences.setMockInitialValues({
      'drovax_saved_projects_v1': jsonEncode([
        {'id': 'valid', 'name': 'Valid'},
        {'name': 'No ID'},
        'not a project',
      ]),
    });

    final projects = await DrovaxProjectStore.getProjects();
    expect(projects, hasLength(1));
    expect(projects.single['id'], 'valid');
  });

  test('handles corrupt stored JSON without crashing', () async {
    SharedPreferences.setMockInitialValues({
      'drovax_saved_projects_v1': '{broken json',
    });

    expect(await DrovaxProjectStore.getProjects(), isEmpty);
  });
}
