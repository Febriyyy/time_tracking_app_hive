/// Model untuk satu entri waktu (berapa jam dihabiskan
/// untuk tugas tertentu di proyek tertentu pada tanggal tertentu).
class TimeEntry {
  final String id;
  final String projectId;
  final String taskId;
  final double totalTime; // dalam jam
  final DateTime date;
  final String notes;

  TimeEntry({
    required this.id,
    required this.projectId,
    required this.taskId,
    required this.totalTime,
    required this.date,
    required this.notes,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'projectId': projectId,
      'taskId': taskId,
      'totalTime': totalTime,
      'date': date.toIso8601String(),
      'notes': notes,
    };
  }

  factory TimeEntry.fromMap(Map<dynamic, dynamic> map) {
    return TimeEntry(
      id: map['id'] as String,
      projectId: map['projectId'] as String,
      taskId: map['taskId'] as String,
      totalTime: (map['totalTime'] as num).toDouble(),
      date: DateTime.parse(map['date'] as String),
      notes: (map['notes'] ?? '') as String,
    );
  }
}
