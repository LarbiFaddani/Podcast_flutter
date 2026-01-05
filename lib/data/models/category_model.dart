import 'podcast_model.dart';

class Category {
  final String id;
  final String name;
  final List<Podcast> podcasts;

  Category({
    required this.id,
    required this.name,
    required this.podcasts,
  });

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: json['id'],
      name: json['name'],
      podcasts: (json['podcasts'] as List)
          .map((p) => Podcast.fromJson(p))
          .toList(),
    );
  }
}
