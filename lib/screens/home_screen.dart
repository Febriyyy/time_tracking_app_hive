import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/time_entry_provider.dart';
import '../widgets/empty_state.dart';
import '../widgets/time_entry_tile.dart';
import 'add_time_entry_screen.dart';
import 'project_task_management_screen.dart';

/// Layar utama: 2 tab (All Entries & Grouped by Projects) + menu drawer.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Time Tracking'),
          bottom: const TabBar(
            indicatorColor: Colors.amber,
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            tabs: [
              Tab(text: 'All Entries'),
              Tab(text: 'Grouped by Projects'),
            ],
          ),
        ),
        drawer: const _AppDrawer(),
        body: Consumer<TimeEntryProvider>(
          builder: (context, provider, _) {
            if (provider.isLoading) {
              return const Center(child: CircularProgressIndicator());
            }
            return TabBarView(
              children: [
                _AllEntriesTab(provider: provider),
                _GroupedByProjectTab(provider: provider),
              ],
            );
          },
        ),
        floatingActionButton: FloatingActionButton(
          backgroundColor: Colors.amber,
          foregroundColor: Colors.white,
          tooltip: 'Add Time Entry',
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddTimeEntryScreen()),
          ),
          child: const Icon(Icons.add),
        ),
      ),
    );
  }
}

class _AllEntriesTab extends StatelessWidget {
  final TimeEntryProvider provider;
  const _AllEntriesTab({required this.provider});

  @override
  Widget build(BuildContext context) {
    if (provider.entries.isEmpty) {
      return const EmptyState(
        title: 'No time entries yet!',
        subtitle: 'Tap the + button to add your first entry.',
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.only(top: 8, bottom: 80),
      itemCount: provider.entries.length,
      itemBuilder: (_, i) => TimeEntryTile(entry: provider.entries[i]),
    );
  }
}

class _GroupedByProjectTab extends StatelessWidget {
  final TimeEntryProvider provider;
  const _GroupedByProjectTab({required this.provider});

  @override
  Widget build(BuildContext context) {
    if (provider.entries.isEmpty) {
      return const EmptyState(
        title: 'No time entries yet!',
        subtitle: 'Entries will be grouped by project here.',
      );
    }

    // groupBy dari package collection
    final grouped = groupBy(provider.entries, (e) => e.projectId);

    return ListView(
      padding: const EdgeInsets.only(top: 8, bottom: 80),
      children: grouped.entries.map((group) {
        final total = group.value.fold<double>(0, (sum, e) => sum + e.totalTime);
        final totalText =
            total == total.roundToDouble() ? total.toInt().toString() : total.toStringAsFixed(1);
        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: ExpansionTile(
            initiallyExpanded: true,
            leading: const Icon(Icons.folder, color: Colors.teal),
            title: Text(
              provider.projectName(group.key),
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Text('Total: $totalText hours • ${group.value.length} entries'),
            children: group.value
                .map((e) => TimeEntryTile(entry: e, showProject: false))
                .toList(),
          ),
        );
      }).toList(),
    );
  }
}

class _AppDrawer extends StatelessWidget {
  const _AppDrawer();

  void _open(BuildContext context, ManageType type) {
    Navigator.pop(context); // tutup drawer
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => ProjectTaskManagementScreen(type: type)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          const DrawerHeader(
            decoration: BoxDecoration(color: Colors.teal),
            child: Center(
              child: Text(
                'Menu',
                style: TextStyle(color: Colors.white, fontSize: 24),
              ),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.folder),
            title: const Text('Projects'),
            onTap: () => _open(context, ManageType.project),
          ),
          ListTile(
            leading: const Icon(Icons.assignment),
            title: const Text('Tasks'),
            onTap: () => _open(context, ManageType.task),
          ),
        ],
      ),
    );
  }
}
