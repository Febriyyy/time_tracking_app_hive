import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../models/time_entry.dart';
import '../providers/time_entry_provider.dart';

/// Satu baris entri waktu. Bisa dihapus dengan geser (swipe)
/// atau dengan tombol hapus.
class TimeEntryTile extends StatelessWidget {
  final TimeEntry entry;
  final bool showProject;

  const TimeEntryTile({super.key, required this.entry, this.showProject = true});

  String _formatHours(double h) =>
      h == h.roundToDouble() ? h.toInt().toString() : h.toString();

  @override
  Widget build(BuildContext context) {
    final provider = context.read<TimeEntryProvider>();
    final projectName = provider.projectName(entry.projectId);
    final taskName = provider.taskName(entry.taskId);
    final dateText = DateFormat('yyyy-MM-dd').format(entry.date);

    return Dismissible(
      key: ValueKey(entry.id),
      direction: DismissDirection.endToStart,
      background: Container(
        color: Colors.red,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      onDismissed: (_) => _delete(context, provider),
      child: Card(
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        child: ListTile(
          title: Text(
            showProject ? '$projectName - $taskName' : taskName,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          subtitle: Text(
            'Total Time: ${_formatHours(entry.totalTime)} hours\n'
            'Date: $dateText'
            '${entry.notes.isNotEmpty ? '\nNote: ${entry.notes}' : ''}',
          ),
          isThreeLine: true,
          trailing: IconButton(
            icon: const Icon(Icons.delete, color: Colors.red),
            tooltip: 'Delete',
            onPressed: () => _confirmDelete(context, provider),
          ),
        ),
      ),
    );
  }

  void _delete(BuildContext context, TimeEntryProvider provider) {
    provider.deleteTimeEntry(entry.id);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Time entry deleted')),
    );
  }

  Future<void> _confirmDelete(
      BuildContext context, TimeEntryProvider provider) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Entry'),
        content: const Text('Yakin mau hapus entri ini?'),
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
    if (ok == true && context.mounted) {
      _delete(context, provider);
    }
  }
}
