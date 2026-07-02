import 'package:flutter/foundation.dart';
import 'package:localstorage/localstorage.dart';
import '../models/project.dart';
import '../models/task.dart';
import '../models/time_entry.dart';

class TimeEntryProvider extends ChangeNotifier {
  // Three separate stores => three separate top-level Local Storage keys,
  // matching the sample: "projects", "tasks", "timeEntries".
  final LocalStorage _projectStorage = LocalStorage('projects');
  final LocalStorage _taskStorage = LocalStorage('tasks');
  final LocalStorage _entryStorage = LocalStorage('timeEntries');
  bool _ready = false;

  List<TimeEntry> _timeEntries = [];
  List<Project> _projects = [];
  List<Task> _tasks = [];

  List<TimeEntry> get timeEntries => List.unmodifiable(_timeEntries);
  List<Project> get projects => List.unmodifiable(_projects);
  List<Task> get tasks => List.unmodifiable(_tasks);
  bool get isReady => _ready;

  TimeEntryProvider() {
    _init();
  }

  Future<void> _init() async {
    await _projectStorage.ready;
    await _taskStorage.ready;
    await _entryStorage.ready;

    // --- Projects ---
    final storedProjects = _projectStorage.getItem('projects');
    if (storedProjects != null) {
      _projects = (storedProjects as List)
          .map((e) => Project.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    } else {
      _projects = [
        Project(id: '1', name: 'Project Alpha'),
        Project(id: '2', name: 'Project Beta'),
        Project(id: '3', name: 'Project Gamma'),
      ];
      _saveProjects();
    }

    // --- Tasks ---
    final storedTasks = _taskStorage.getItem('tasks');
    if (storedTasks != null) {
      _tasks = (storedTasks as List)
          .map((e) => Task.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    } else {
      _tasks = [
        Task(id: '1', name: 'Task A'),
        Task(id: '2', name: 'Task B'),
        Task(id: '3', name: 'Task C'),
      ];
      _saveTasks();
    }

    // --- Time entries ---
    final storedEntries = _entryStorage.getItem('timeEntries');
    if (storedEntries != null) {
      _timeEntries = (storedEntries as List)
          .map((e) => TimeEntry.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    } else {
      _timeEntries = [];
      _saveEntries(); // writes [] so the empty state is visible in storage
    }

    _ready = true;
    notifyListeners();
  }

  // --- Time entries ---
  void addTimeEntry(TimeEntry entry) {
    _timeEntries.add(entry);
    _saveEntries();
    notifyListeners();
  }

  void deleteTimeEntry(String id) {
    _timeEntries.removeWhere((e) => e.id == id);
    _saveEntries();
    notifyListeners();
  }

  void _saveEntries() {
    _entryStorage.setItem(
      'timeEntries',
      _timeEntries.map((e) => e.toJson()).toList(),
    );
  }

  // --- Projects ---
  void addProject(String name) {
    _projects.add(Project(id: DateTime.now().toString(), name: name));
    _saveProjects();
    notifyListeners();
  }

  void deleteProject(String id) {
    _projects.removeWhere((p) => p.id == id);
    _saveProjects();
    notifyListeners();
  }

  void _saveProjects() {
    _projectStorage.setItem(
      'projects',
      _projects.map((p) => p.toJson()).toList(),
    );
  }

  // --- Tasks ---
  void addTask(String name) {
    _tasks.add(Task(id: DateTime.now().toString(), name: name));
    _saveTasks();
    notifyListeners();
  }

  void deleteTask(String id) {
    _tasks.removeWhere((t) => t.id == id);
    _saveTasks();
    notifyListeners();
  }

  void _saveTasks() {
    _taskStorage.setItem(
      'tasks',
      _tasks.map((t) => t.toJson()).toList(),
    );
  }

  // --- Helpers ---
  Project? projectById(String id) =>
      _projects.where((p) => p.id == id).firstOrNull;

  Task? taskById(String id) => _tasks.where((t) => t.id == id).firstOrNull;
}

extension _FirstOrNull<E> on Iterable<E> {
  E? get firstOrNull {
    final it = iterator;
    if (it.moveNext()) return it.current;
    return null;
  }
}