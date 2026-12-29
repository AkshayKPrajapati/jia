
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

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'content': content,
      'category': category,
      'date': date,
      'favorite': favorite,
      'imagePath': imagePath,
    };
  }

  factory Diary.fromMap(Map<String, dynamic> map) {
    return Diary(
      id: map['id'] as int?,
      title: map['title'] as String,
      content: map['content'] as String,
      category: map['category'] as String,
      date: map['date'] as String,
      favorite: map['favorite'] as int? ?? 0,
      imagePath: map['imagePath'] as String?,
    );
  }
}
