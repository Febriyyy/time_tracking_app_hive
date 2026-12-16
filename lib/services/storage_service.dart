import 'package:hive_flutter/hive_flutter.dart';

import '../models/project.dart';
import '../models/task.dart';
import '../models/time_entry.dart';

/// Local storage menggunakan Hive (database key-value di perangkat).
/// Setiap data disimpan sebagai Map dengan key = id,
/// jadi tidak perlu generate TypeAdapter.
class StorageService {
  static const _projectBox = 'projects';
  static const _taskBox = 'tasks';
  static const _entryBox = 'timeEntries';

  /// Dipanggil sekali di main() sebelum runApp.
  static Future<void> initHive() async {
    await Hive.initFlutter();
    await Hive.openBox<Map>(_projectBox);
    await Hive.openBox<Map>(_taskBox);
    await Hive.openBox<Map>(_entryBox);
  }

  Box<Map> get _projects => Hive.box<Map>(_projectBox);
  Box<Map> get _tasks => Hive.box<Map>(_taskBox);
  Box<Map> get _entries => Hive.box<Map>(_entryBox);

  Future<void> init() async {
    // Box sudah dibuka di initHive(), jaga-jaga kalau belum.
    if (!Hive.isBoxOpen(_projectBox)) await initHive();
  }

  // ---------------- Projects ----------------
  Future<List<Project>> getProjects() async =>
      _projects.values.map(Project.fromMap).toList();

  Future<void> insertProject(Project p) => _projects.put(p.id, p.toMap());

  Future<void> deleteProject(String id) => _projects.delete(id);

  // ---------------- Tasks ----------------
  Future<List<Task>> getTasks() async =>
      _tasks.values.map(Task.fromMap).toList();

  Future<void> insertTask(Task t) => _tasks.put(t.id, t.toMap());

  Future<void> deleteTask(String id) => _tasks.delete(id);

  // ---------------- Time Entries ----------------
  Future<List<TimeEntry>> getEntries() async =>
      _entries.values.map(TimeEntry.fromMap).toList();

  Future<void> insertEntry(TimeEntry e) => _entries.put(e.id, e.toMap());

  Future<void> deleteEntry(String id) => _entries.delete(id);

  /// [field] hanya 'projectId' atau 'taskId'.
  Future<void> deleteEntriesWhere(String field, String value) async {
    final keys = _entries.keys
        .where((k) => _entries.get(k)?[field] == value)
        .toList();
    await _entries.deleteAll(keys);
  }
}
