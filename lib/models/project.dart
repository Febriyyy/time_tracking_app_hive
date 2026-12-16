/// Model untuk data Proyek.
class Project {
  final String id;
  final String name;
  final bool isDefault;

  Project({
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

  factory Project.fromMap(Map<dynamic, dynamic> map) {
    return Project(
      id: map['id'] as String,
      name: map['name'] as String,
      isDefault: map['isDefault'] == 1 || map['isDefault'] == true,
    );
  }
}
