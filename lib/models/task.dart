/// Model untuk data Tugas.
class Task {
  final String id;
  final String name;
  final bool isDefault;

  Task({
    required this.id,
    required this.name,
    this.isDefault = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'isDefault': isDefault ? 1 : 0,
    };
  }

  factory Task.fromMap(Map<dynamic, dynamic> map) {
    return Task(
      id: map['id'] as String,
      name: map['name'] as String,
      isDefault: map['isDefault'] == 1 || map['isDefault'] == true,
    );
  }
}
