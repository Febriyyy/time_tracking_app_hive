import 'package:flutter/foundation.dart';

import '../models/project.dart';
import '../models/task.dart';
import '../models/time_entry.dart';
import '../services/storage_service.dart';

/// Mengelola daftar entri waktu, proyek, dan tugas.
/// Setiap perubahan disimpan ke local storage lalu memanggil
/// notifyListeners() supaya UI ikut ter-update.
class TimeEntryProvider with ChangeNotifier {
  final StorageService _storage = StorageService();

  List<TimeEntry> _entries = [];
  List<Project> _projects = [];
  List<Task> _tasks = [];
  bool _isLoading = true;

  List<TimeEntry> get entries => List.unmodifiable(_entries);
  List<Project> get projects => List.unmodifiable(_projects);
  List<Task> get tasks => List.unmodifiable(_tasks);
  bool get isLoading => _isLoading;

  String _newId() => DateTime.now().microsecondsSinceEpoch.toString();

  /// Ambil semua data dari local storage saat aplikasi dibuka.
  Future<void> loadData() async {
    _isLoading = true;
    notifyListeners();

    await _storage.init();
    _projects = await _storage.getProjects();
    _tasks = await _storage.getTasks();
    _entries = await _storage.getEntries();

    // Isi data awal kalau aplikasi baru pertama kali dibuka.
    if (_projects.isEmpty && _tasks.isEmpty) {
      await _seedDefaultData();
    }

    _entries.sort((a, b) => b.date.compareTo(a.date));
    _isLoading = false;
    notifyListeners();
  }

  Future<void> _seedDefaultData() async {
    final defaultProjects = ['Project Alpha', 'Project Beta', 'Project Gamma'];
    final defaultTasks = ['Task A', 'Task B', 'Task C'];

    for (var i = 0; i < defaultProjects.length; i++) {
      final p = Project(id: 'p${i + 1}', name: defaultProjects[i], isDefault: true);
      await _storage.insertProject(p);
      _projects.add(p);
    }
    for (var i = 0; i < defaultTasks.length; i++) {
      final t = Task(id: 't${i + 1}', name: defaultTasks[i], isDefault: true);
      await _storage.insertTask(t);
      _tasks.add(t);
    }
  }

  // ---------------- Time Entry ----------------

  Future<void> addTimeEntry({
    required String projectId,
    required String taskId,
    required double totalTime,
    required DateTime date,
    required String notes,
  }) async {
    final entry = TimeEntry(
      id: _newId(),
      projectId: projectId,
      taskId: taskId,
      totalTime: totalTime,
      date: date,
      notes: notes,
    );
    await _storage.insertEntry(entry);
    _entries.add(entry);
    _entries.sort((a, b) => b.date.compareTo(a.date));
    notifyListeners();
  }

  Future<void> deleteTimeEntry(String id) async {
    // Hapus dari list dulu supaya UI (Dismissible) langsung ter-update.
    _entries.removeWhere((e) => e.id == id);
    notifyListeners();
    await _storage.deleteEntry(id);
  }

  // ---------------- Project ----------------

  Future<void> addProject(String name) async {
    final project = Project(id: _newId(), name: name);
    await _storage.insertProject(project);
    _projects.add(project);
    notifyListeners();
  }

  /// Menghapus proyek beserta entri waktu yang memakai proyek tsb.
  Future<void> deleteProject(String id) async {
    await _storage.deleteProject(id);
    await _storage.deleteEntriesWhere('projectId', id);
    _projects.removeWhere((p) => p.id == id);
    _entries.removeWhere((e) => e.projectId == id);
    notifyListeners();
  }

  // ---------------- Task ----------------

  Future<void> addTask(String name) async {
    final task = Task(id: _newId(), name: name);
    await _storage.insertTask(task);
    _tasks.add(task);
    notifyListeners();
  }

  /// Menghapus tugas beserta entri waktu yang memakai tugas tsb.
  Future<void> deleteTask(String id) async {
    await _storage.deleteTask(id);
    await _storage.deleteEntriesWhere('taskId', id);
    _tasks.removeWhere((t) => t.id == id);
    _entries.removeWhere((e) => e.taskId == id);
    notifyListeners();
  }

  // ---------------- Helper ----------------

  String projectName(String id) {
    for (final p in _projects) {
      if (p.id == id) return p.name;
    }
    return 'Unknown Project';
  }

  String taskName(String id) {
    for (final t in _tasks) {
      if (t.id == id) return t.name;
    }
    return 'Unknown Task';
  }
}
