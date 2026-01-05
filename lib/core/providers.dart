import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/models/category_model.dart';
import '../data/sources/rss_feed_source.dart';

const bombCityFeed = "https://media.rss.com/bombcitylockerroomtalk/feed.xml";

final rssSourceProvider = Provider((ref) => RssFeedSource());

final categoriesProvider = FutureProvider<List<Category>>((ref) {
  return ref.read(rssSourceProvider).loadFromRss(bombCityFeed);
});
