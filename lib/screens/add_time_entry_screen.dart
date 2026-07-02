import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/time_entry_provider.dart';
import '../models/time_entry.dart';

class AddTimeEntryScreen extends StatefulWidget {
  const AddTimeEntryScreen({super.key});

  @override
  State<AddTimeEntryScreen> createState() => _AddTimeEntryScreenState();
}

class _AddTimeEntryScreenState extends State<AddTimeEntryScreen> {
  String? _projectId;
  String? _taskId;
  DateTime _date = DateTime.now();
  final TextEditingController _timeController =
      TextEditingController(text: '1');
  final TextEditingController _noteController = TextEditingController();

  @override
  void dispose() {
    _timeController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (picked != null) {
      setState(() => _date = picked);
    }
  }

  void _save() {
    final provider = context.read<TimeEntryProvider>();
    if (_projectId == null || _taskId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a project and a task.')),
      );
      return;
    }
    final entry = TimeEntry(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      projectId: _projectId!,
      taskId: _taskId!,
      totalTime: double.tryParse(_timeController.text) ?? 0,
      date: _date,
      note: _noteController.text,
    );
    provider.addTimeEntry(entry);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TimeEntryProvider>();
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF3B8C7E),
        foregroundColor: Colors.white,
        title: const Text('Add Time Entry'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Project', style: TextStyle(fontSize: 14)),
            DropdownButton<String>(
              isExpanded: true,
              value: _projectId,
              hint: const Text('Select a project'),
              items: provider.projects
                  .map((p) => DropdownMenuItem(
                        value: p.id,
                        child: Text(p.name),
                      ))
                  .toList(),
              onChanged: (v) => setState(() => _projectId = v),
            ),
            const SizedBox(height: 16),
            const Text('Task', style: TextStyle(fontSize: 14)),
            DropdownButton<String>(
              isExpanded: true,
              value: _taskId,
              hint: const Text('Select a task'),
              items: provider.tasks
                  .map((t) => DropdownMenuItem(
                        value: t.id,
                        child: Text(t.name),
                      ))
                  .toList(),
              onChanged: (v) => setState(() => _taskId = v),
            ),
            const SizedBox(height: 20),
            Text(
              'Date: ${DateFormat('yyyy-MM-dd').format(_date)}',
              style: const TextStyle(fontSize: 20),
            ),
            OutlinedButton(
              onPressed: _pickDate,
              child: const Text('Select Date'),
            ),
            const SizedBox(height: 16),
            const Text('Total Time (in hours)',
                style: TextStyle(fontSize: 14)),
            TextField(
              controller: _timeController,
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 16),
            const Text('Note', style: TextStyle(fontSize: 14)),
            TextField(controller: _noteController),
            const SizedBox(height: 16),
            OutlinedButton(
              onPressed: _save,
              child: const Text('Save Time Entry'),
            ),
          ],
        ),
      ),
    );
  }
}
