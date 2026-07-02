import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/time_entry_provider.dart';

enum ManagementMode { projects, tasks }

class ProjectTaskManagementScreen extends StatelessWidget {
  final ManagementMode mode;
  const ProjectTaskManagementScreen({super.key, required this.mode});

  bool get _isProjects => mode == ManagementMode.projects;

  void _showAddDialog(BuildContext context) {
    final controller = TextEditingController();
    final provider = context.read<TimeEntryProvider>();
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(_isProjects ? 'Add Project' : 'Add Task'),
          content: TextField(
            controller: controller,
            autofocus: true,
            decoration: InputDecoration(
              labelText: _isProjects ? 'Project Name' : 'Task Name',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                final name = controller.text.trim();
                if (name.isNotEmpty) {
                  if (_isProjects) {
                    provider.addProject(name);
                  } else {
                    provider.addTask(name);
                  }
                }
                Navigator.of(dialogContext).pop();
              },
              child: const Text('Add'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF3A2A6B),
        foregroundColor: Colors.white,
        title: Text(_isProjects ? 'Manage Projects' : 'Manage Tasks'),
        centerTitle: true,
      ),
      body: Consumer<TimeEntryProvider>(
        builder: (context, provider, _) {
          final items = _isProjects
              ? provider.projects
                  .map((p) => (id: p.id, name: p.name))
                  .toList()
              : provider.tasks.map((t) => (id: t.id, name: t.name)).toList();
          return ListView.builder(
            itemCount: items.length,
            itemBuilder: (context, index) {
              final item = items[index];
              return ListTile(
                title: Text(item.name),
                trailing: IconButton(
                  icon: const Icon(Icons.delete, color: Color(0xFF8B1A1A)),
                  onPressed: () {
                    if (_isProjects) {
                      provider.deleteProject(item.id);
                    } else {
                      provider.deleteTask(item.id);
                    }
                  },
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFFB89A2E),
        onPressed: () => _showAddDialog(context),
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}
