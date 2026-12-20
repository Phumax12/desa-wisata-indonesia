class UserNote {
  const UserNote({
    required this.villageId,
    required this.text,
    required this.updatedAt,
  });

  final String villageId;
  final String text;
  final DateTime updatedAt;

  Map<String, dynamic> toJson() => {
    'villageId': villageId,
    'text': text,
    'updatedAt': updatedAt.toIso8601String(),
  };

  factory UserNote.fromJson(Map<String, dynamic> json) => UserNote(
    villageId: json['villageId'] as String,
    text: json['text'] as String,
    updatedAt: DateTime.parse(json['updatedAt'] as String),
  );
}
