class MoodEntry {
  int? id;
  String date; // stored as YYYY-MM-DD
  int mood; // 0..4
  String note;
  int createdAt;

  MoodEntry({
    this.id,
    required this.date,
    required this.mood,
    required this.note,
    required this.createdAt,
  });

  factory MoodEntry.fromMap(Map<String, Object?> map) {
    return MoodEntry(
      id: map['id'] as int?,
      date: map['date'] as String,
      mood: map['mood'] as int,
      note: map['note'] as String? ?? '',
      createdAt: map['createdAt'] as int? ?? 0,
    );
  }

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'date': date,
      'mood': mood,
      'note': note,
      'createdAt': createdAt,
    };
  }

  MoodEntry copyWith({
    int? id,
    String? date,
    int? mood,
    String? note,
    int? createdAt,
  }) {
    return MoodEntry(
      id: id ?? this.id,
      date: date ?? this.date,
      mood: mood ?? this.mood,
      note: note ?? this.note,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
