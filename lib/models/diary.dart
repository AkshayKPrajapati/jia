class Diary {
  final int? id;
  final String title;
  final String content;
  final String category;
  final String date;
  final int favorite;

  Diary({
    this.id,
    required this.title,
    required this.content,
    required this.category,
    required this.date,
    this.favorite = 0,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'content': content,
      'category': category,
      'date': date,
      'favorite': favorite,
    };
  }

  factory Diary.fromMap(Map<String, dynamic> map) {
    return Diary(
      id: map['id'],
      title: map['title'],
      content: map['content'],
      category: map['category'],
      date: map['date'],
      favorite: map['favorite'],
    );
  }
}