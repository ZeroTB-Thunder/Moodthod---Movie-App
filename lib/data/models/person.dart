
class Person {
  final int id;
  final String name;
  final String? character; // Vai diễn
  final String? job; // Chức vụ (cho đạo diễn)
  final String? profilePath;

  Person({
    required this.id,
    required this.name,
    this.character,
    this.job,
    this.profilePath,
  });

  factory Person.fromJson(Map<String, dynamic> json) {
    return Person(
      id: json['id'],
      name: json['name'] ?? '',
      character: json['character'],
      job: json['job'],
      profilePath: json['profile_path'],
    );
  }
}