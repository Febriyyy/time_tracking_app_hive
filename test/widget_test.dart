import 'package:flutter_test/flutter_test.dart';
import 'package:time_tracker/models/time_entry.dart';

void main() {
  test('TimeEntry toMap / fromMap menghasilkan data yang sama', () {
    final entry = TimeEntry(
      id: '1',
      projectId: 'p1',
      taskId: 't1',
      totalTime: 2.5,
      date: DateTime(2026, 12, 11),
      notes: 'Belajar Flutter',
    );
    final copy = TimeEntry.fromMap(entry.toMap());
    expect(copy.id, entry.id);
    expect(copy.totalTime, 2.5);
    expect(copy.date, entry.date);
    expect(copy.notes, 'Belajar Flutter');
  });
}
