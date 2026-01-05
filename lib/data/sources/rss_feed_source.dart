import 'package:dio/dio.dart';
import 'package:xml/xml.dart';

import '../models/category_model.dart';
import '../models/podcast_model.dart';
import '../models/episode_model.dart';

class RssFeedSource {
  final Dio _dio;

  RssFeedSource([Dio? dio]) : _dio = dio ?? Dio();

  Future<List<Category>> loadFromRss(String feedUrl) async {
    final res = await _dio.get<String>(
      feedUrl,
      options: Options(responseType: ResponseType.plain),
    );

    final doc = XmlDocument.parse(res.data ?? "");
    final channel = doc.findAllElements('channel').first;

    String textOf(String name) =>
        channel.findElements(name).isNotEmpty ? channel.findElements(name).first.innerText.trim() : "";

    // Titre / description du podcast
    final podcastTitle = textOf('title');
    final podcastDesc = textOf('description');

    // Image: <itunes:image href="..."/> ou <image><url>...</url></image>
    String imageUrl = "";
    final itunesImage = channel.findAllElements('itunes:image');
    if (itunesImage.isNotEmpty) {
      imageUrl = itunesImage.first.getAttribute('href')?.trim() ?? "";
    } else {
      final imageTag = channel.findElements('image');
      if (imageTag.isNotEmpty) {
        final urlTag = imageTag.first.findElements('url');
        if (urlTag.isNotEmpty) imageUrl = urlTag.first.innerText.trim();
      }
    }

    // Episodes: <item> ... <enclosure url="..."/> ...
    final items = channel.findElements('item');
    final episodes = <Episode>[];

    for (final item in items) {
      final title = item.findElements('title').isNotEmpty
          ? item.findElements('title').first.innerText.trim()
          : 'Episode';

      // pubDate
      DateTime publishedAt = DateTime.now();
      final pub = item.findElements('pubDate');
      if (pub.isNotEmpty) {
        try {
          publishedAt = DateTime.parse(pub.first.innerText.trim());
        } catch (_) {
          // Certains RSS utilisent un format non ISO; on garde DateTime.now()
        }
      }

      // enclosure url (audio)
      final enclosure = item.findElements('enclosure');
      if (enclosure.isEmpty) continue;
      final audioUrl = enclosure.first.getAttribute('url')?.trim() ?? "";
      if (audioUrl.isEmpty) continue;

      // duration (itunes:duration) -> minutes
      int durationMinutes = 30; // fallback
      final dur = item.findAllElements('itunes:duration');
      if (dur.isNotEmpty) {
        durationMinutes = _durationToMinutes(dur.first.innerText.trim()) ?? 30;
      }

      // id: guid sinon audioUrl
      String id = audioUrl;
      final guid = item.findElements('guid');
      if (guid.isNotEmpty) id = guid.first.innerText.trim();

      episodes.add(
        Episode(
          id: id,
          title: title,
          durationMinutes: durationMinutes,
          audioUrl: audioUrl,
          publishedAt: publishedAt,
        ),
      );
    }

    final podcast = Podcast(
      id: "bombcitylockerroomtalk",
      title: podcastTitle.isNotEmpty ? podcastTitle : "Bomb City (Locker Room Talk)",
      author: "Bomb City Locker Room Talk",
      imageUrl: imageUrl.isNotEmpty ? imageUrl : "https://picsum.photos/300",
      description: podcastDesc.isNotEmpty ? podcastDesc : "Podcast RSS",
      episodes: episodes,
    );

    // On le met dans une catégorie (tu peux renommer)
    final category = Category(
      id: "talk",
      name: "Talk",
      podcasts: [podcast],
    );

    return [category];
  }

  int? _durationToMinutes(String raw) {
    // formats possibles: "01:43:50" ou "43:10" ou "1800"
    if (raw.isEmpty) return null;
    if (raw.contains(':')) {
      final parts = raw.split(':').map((e) => int.tryParse(e) ?? 0).toList();
      if (parts.length == 3) {
        final h = parts[0], m = parts[1], s = parts[2];
        return h * 60 + m + ((s >= 30) ? 1 : 0);
      }
      if (parts.length == 2) {
        final m = parts[0], s = parts[1];
        return m + ((s >= 30) ? 1 : 0);
      }
    }
    final seconds = int.tryParse(raw);
    if (seconds != null) return (seconds / 60).round();
    return null;
  }
}
