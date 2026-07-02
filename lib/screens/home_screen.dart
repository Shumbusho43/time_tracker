import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:collection/collection.dart';
import 'package:intl/intl.dart';
import '../providers/time_entry_provider.dart';
import '../models/time_entry.dart';
import 'add_time_entry_screen.dart';
import 'project_task_management_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: const Color(0xFF3B8C7E),
          foregroundColor: Colors.white,
          title: const Text('Time Tracking'),
          centerTitle: true,
          bottom: const TabBar(
            indicatorColor: Color(0xFFF2C230),
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            tabs: [
              Tab(text: 'All Entries'),
              Tab(text: 'Grouped by Projects'),
            ],
          ),
        ),
        drawer: const _AppDrawer(),
        body: const TabBarView(
          children: [
            _AllEntriesTab(),
            _GroupedTab(),
          ],
        ),
        floatingActionButton: FloatingActionButton(
          backgroundColor: const Color(0xFFF2C230),
          onPressed: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => const AddTimeEntryScreen(),
              ),
            );
          },
          child: const Icon(Icons.add, color: Colors.white),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.hourglass_empty, size: 90, color: Colors.grey),
          const SizedBox(height: 16),
          Text(
            'No time entries yet!',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.grey[700],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Tap the + button to add your first entry.',
            style: TextStyle(fontSize: 16, color: Colors.grey[500]),
          ),
        ],
      ),
    );
  }
}

class _AllEntriesTab extends StatelessWidget {
  const _AllEntriesTab();

  @override
  Widget build(BuildContext context) {
    return Consumer<TimeEntryProvider>(
      builder: (context, provider, _) {
        final entries = provider.timeEntries;
        if (entries.isEmpty) return const _EmptyState();
        return ListView.builder(
          itemCount: entries.length,
          itemBuilder: (context, index) {
            final entry = entries[index];
            return _EntryTile(entry: entry);
          },
        );
      },
    );
  }
}

class _GroupedTab extends StatelessWidget {
  const _GroupedTab();

  @override
  Widget build(BuildContext context) {
    return Consumer<TimeEntryProvider>(
      builder: (context, provider, _) {
        final entries = provider.timeEntries;
        if (entries.isEmpty) return const _EmptyState();
        final grouped =
            groupBy(entries, (TimeEntry e) => e.projectId);
        final projectIds = grouped.keys.toList();
        return ListView.builder(
          itemCount: projectIds.length,
          itemBuilder: (context, index) {
            final projectId = projectIds[index];
            final project = provider.projectById(projectId);
            final groupEntries = grouped[projectId]!;
            final total = groupEntries.fold<double>(
                0, (sum, e) => sum + e.totalTime);
            return ExpansionTile(
              initiallyExpanded: true,
              title: Text(
                project?.name ?? 'Unknown Project',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Text('Total: ${total.toStringAsFixed(1)} h'),
              children: groupEntries
                  .map((e) => _EntryTile(entry: e))
                  .toList(),
            );
          },
        );
      },
    );
  }
}

class _EntryTile extends StatelessWidget {
  final TimeEntry entry;
  const _EntryTile({required this.entry});

  @override
  Widget build(BuildContext context) {
    final provider = context.read<TimeEntryProvider>();
    final project = provider.projectById(entry.projectId);
    final task = provider.taskById(entry.taskId);
    return Dismissible(
      key: ValueKey(entry.id),
      direction: DismissDirection.endToStart,
      background: Container(
        color: Colors.red,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      onDismissed: (_) => provider.deleteTimeEntry(entry.id),
      child: ListTile(
        title: Text('${project?.name ?? '—'}  •  ${task?.name ?? '—'}'),
        subtitle: Text(
          '${DateFormat('yyyy-MM-dd').format(entry.date)}'
          '${entry.note.isNotEmpty ? '  —  ${entry.note}' : ''}',
        ),
        trailing: Text(
          '${entry.totalTime.toStringAsFixed(1)} h',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}

class _AppDrawer extends StatelessWidget {
  const _AppDrawer();

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          const DrawerHeader(
            decoration: BoxDecoration(color: Color(0xFF3B8C7E)),
            child: Center(
              child: Text(
                'Menu',
                style: TextStyle(color: Colors.white, fontSize: 28),
              ),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.folder),
            title: const Text('Projects'),
            onTap: () {
              Navigator.of(context).pop();
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => const ProjectTaskManagementScreen(
                    mode: ManagementMode.projects,
                  ),
                ),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.assignment),
            title: const Text('Tasks'),
            onTap: () {
              Navigator.of(context).pop();
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => const ProjectTaskManagementScreen(
                    mode: ManagementMode.tasks,
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
