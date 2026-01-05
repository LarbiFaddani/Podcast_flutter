import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:audio_service/audio_service.dart';

import 'core/router.dart';
import 'core/audio_provider.dart';
import 'features/player/audio_handler.dart';
import 'features/player/mini_player_bar.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final PodcastAudioHandler audioHandler = await AudioService.init(
    builder: () => PodcastAudioHandler(),
    config: const AudioServiceConfig(
      androidNotificationChannelId: 'com.podcast.player.channel',
      androidNotificationChannelName: 'Podcast Player',
      androidNotificationOngoing: true,
    ),
  );

  runApp(
    ProviderScope(
      overrides: [
        audioHandlerProvider.overrideWithValue(audioHandler),
      ],
      child: const PodcastApp(),
    ),
  );
}

class PodcastApp extends StatelessWidget {
  const PodcastApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Podcast Player',
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.deepPurple,
      ),
      routerConfig: appRouter,
      debugShowCheckedModeBanner: false,

      // ✅ Mini-player global
      builder: (context, child) {
        return Stack(
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: 78),
              child: child ?? const SizedBox.shrink(),
            ),
            const Align(
              alignment: Alignment.bottomCenter,
              child: MiniPlayerBar(),
            ),
          ],
        );
      },
    );
  }
}
