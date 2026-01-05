class Episode {
  final String id;
  final String title;
  final int durationMinutes;
  final String audioUrl;
  final DateTime publishedAt;

  Episode({
    required this.id,
    required this.title,
    required this.durationMinutes,
    required this.audioUrl,
    required this.publishedAt,
  });

  factory Episode.fromJson(Map<String, dynamic> json) {
    return Episode(
      id: json['id'],
      title: json['title'],
      durationMinutes: json['durationMinutes'],
      audioUrl: json['audioUrl'],
      publishedAt: DateTime.parse(json['publishedAt']),
    );
  }
}
