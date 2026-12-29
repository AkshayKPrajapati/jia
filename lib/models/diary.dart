class Diary {
  final int? id;
  final String title;
  final String content;
  final String category;
  final String date;
  final int favorite;
  final String? imagePath;

  Diary({
    this.id,
    required this.title,
    required this.content,
    required this.category,
    required this.date,
    this.favorite = 0,
    this.imagePath,
  });

  // Convert Diary object to SQLite Map
  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'title': title,
      'content': content,
      'category': category,
      'date': date,
      'favorite': favorite,
      'imagePath': imagePath,
    };
  }

  // Convert SQLite Map to Diary object
  factory Diary.fromMap(Map<String, dynamic> map) {
    return Diary(
      id: map['id'] as int?,
      title: map['title'] as String,
      content: map['content'] as String,
      category: map['category'] as String,
      date: map['date'] as String,
      favorite: (map['favorite'] as num?)?.toInt() ?? 0,
      imagePath: map['imagePath'] as String?,
    );
  }

  // Copy existing Diary with updated values
  Diary copyWith({
    int? id,
    String? title,
    String? content,
    String? category,
    String? date,
    int? favorite,
    String? imagePath,
  }) {
    return Diary(
      id: id ?? this.id,
      title: title ?? this.title,
      content: content ?? this.content,
      category: category ?? this.category,
      date: date ?? this.date,
      favorite: favorite ?? this.favorite,
      imagePath: imagePath ?? this.imagePath,
    );
  }
}
