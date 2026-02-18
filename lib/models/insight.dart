class Insight {
  final String id;
  final String title;
  final String content;
  final String date;

  Insight({
    required this.id,
    required this.title,
    required this.content,
    required this.date,
  });

  /// Factory constructor to create an Insight from Firestore data
  factory Insight.fromMap(Map<String, dynamic> map, {String id = ''}) {
    return Insight(
      id: id,
      title: map['title'] ?? '',
      content: map['content'] ?? '',
      date: map['date'] ?? '',
    );
  }

  /// Convert Insight to Map (for saving to Firestore)
  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'content': content,
      'date': date,
    };
  }
}
