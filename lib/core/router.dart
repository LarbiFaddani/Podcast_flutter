import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../features/home/home_screen.dart';
import '../features/player/podcast_details_screen.dart';
import '../data/models/podcast_model.dart';
import '../features/player/player_screen.dart';

final appRouter = GoRouter(
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const HomeScreen(),
    ),
    GoRoute(
      path: '/podcast',
      builder: (context, state) {
        final podcast = state.extra as Podcast;
        return PodcastDetailsScreen(podcast: podcast);
      },
    ),
    GoRoute(
      path: '/player',
      builder: (context, state) => const PlayerScreen(),
    ),
  ],
);
