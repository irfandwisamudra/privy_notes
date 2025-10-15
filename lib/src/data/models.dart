class Note {
  final String id;
  final String title;
  final String body;
  final DateTime createdAt;
  final bool archived;
  final String owner;

  Note({
    required this.id,
    required this.title,
    required this.body,
    required this.createdAt,
    required this.archived,
    required this.owner,
  });

  factory Note.fromJson(Map<String, dynamic> json) {
    return Note(
      id: json['id'] as String,
      title: json['title'] as String,
      body: json['body'] as String? ?? '',
      createdAt: DateTime.parse(json['createdAt'] as String).toLocal(),
      archived: json['archived'] as bool? ?? false,
      owner: json['owner'] as String? ?? '',
    );
  }
}

class UserMe {
  final String id;
  final String name;
  final String email;

  UserMe({required this.id, required this.name, required this.email});

  factory UserMe.fromJson(Map<String, dynamic> json) {
    return UserMe(
      id: json['id'] as String,
      name: json['name'] as String,
      email: json['email'] as String,
    );
  }
}

class ApiException implements Exception {
  final String message;
  final int? code;
  ApiException(this.message, {this.code});
  @override
  String toString() => 'ApiException($code): $message';
}
