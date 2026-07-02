class TimeEntry {
  final String id;
  final String projectId;
  final String taskId;
  final double totalTime;
  final DateTime date;
  final String note;

  TimeEntry({
    required this.id,
    required this.projectId,
    required this.taskId,
    required this.totalTime,
    required this.date,
    required this.note,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'projectId': projectId,
        'taskId': taskId,
        'totalTime': totalTime,
        'date': date.toIso8601String(),
        'note': note,
      };

  factory TimeEntry.fromJson(Map<String, dynamic> json) => TimeEntry(
        id: json['id'] as String,
        projectId: json['projectId'] as String,
        taskId: json['taskId'] as String,
        totalTime: (json['totalTime'] as num).toDouble(),
        date: DateTime.parse(json['date'] as String),
        note: json['note'] as String? ?? '',
      );
}
