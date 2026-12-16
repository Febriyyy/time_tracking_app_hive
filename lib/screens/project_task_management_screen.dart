import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/time_entry_provider.dart';

enum ManageType { project, task }

/// Layar untuk mengelola (tambah & hapus) Proyek atau Tugas.
/// Satu layar dipakai untuk keduanya, dibedakan lewat [type].
class ProjectTaskManagementScreen extends StatelessWidget {
  final ManageType type;

  const ProjectTaskManagementScreen({super.key, required this.type});

  bool get _isProject => type == ManageType.project;
  String get _label => _isProject ? 'Project' : 'Task';

  Future<void> _showAddDialog(BuildContext context) async {
    final controller = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Add $_label'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: InputDecoration(labelText: '$_label Name'),
          onSubmitted: (v) => Navigator.pop(ctx, v),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, controller.text),
            child: const Text('Add'),
          ),
        ],
      ),
    );
    controller.dispose();

    if (name == null || name.trim().isEmpty || !context.mounted) return;
    final provider = context.read<TimeEntryProvider>();
    if (_isProject) {
      await provider.addProject(name.trim());
    } else {
      await provider.addTask(name.trim());
    }
  }

  Future<void> _confirmDelete(
      BuildContext context, String id, String name) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Delete $_label'),
        content: Text(
          'Hapus "$name"? Entri waktu yang memakai ${_label.toLowerCase()} ini juga ikut terhapus.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    final provider = context.read<TimeEntryProvider>();
    if (_isProject) {
      await provider.deleteProject(id);
    } else {
      await provider.deleteTask(id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TimeEntryProvider>();

    // Ubah ke bentuk (id, name) supaya bisa dipakai untuk project maupun task.
    final items = _isProject
        ? provider.projects.map((p) => (id: p.id, name: p.name)).toList()
        : provider.tasks.map((t) => (id: t.id, name: t.name)).toList();

    return Scaffold(
      appBar: AppBar(title: Text('Manage ${_label}s')),
      body: items.isEmpty
          ? Center(child: Text('Belum ada ${_label.toLowerCase()}.'))
          : ListView.separated(
              padding: const EdgeInsets.only(bottom: 80),
              itemCount: items.length,
              separatorBuilder: (context, index) => const Divider(height: 1),
              itemBuilder: (_, i) {
                final item = items[i];
                return ListTile(
                  title: Text(item.name),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    tooltip: 'Delete',
                    onPressed: () => _confirmDelete(context, item.id, item.name),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.amber,
        foregroundColor: Colors.white,
        tooltip: 'Add $_label',
        onPressed: () => _showAddDialog(context),
        child: const Icon(Icons.add),
      ),
    );
  }
}
