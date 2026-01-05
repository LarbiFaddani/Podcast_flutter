import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:audio_service/audio_service.dart';

import '../../core/audio_provider.dart';
import '../../core/router.dart';

class MiniPlayerBar extends ConsumerWidget {
  const MiniPlayerBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final audioHandler = ref.watch(audioHandlerProvider);

    return StreamBuilder<MediaItem?>(
      stream: audioHandler.mediaItem,
      builder: (context, snapshot) {
        final item = snapshot.data;
        if (item == null) return const SizedBox.shrink();

        return StreamBuilder<PlaybackState>(
          stream: audioHandler.playbackState,
          builder: (context, stateSnap) {
            final playing = stateSnap.data?.playing ?? false;
            final art = item.artUri?.toString();

            return GestureDetector(
              behavior: HitTestBehavior.opaque, // ✅ CAPTE TOUJOURS LE TAP
              onTap: () {
                // ✅ Navigation via GoRouter
                appRouter.push('/player');
              },
              child: Material(
                elevation: 10,
                color: Theme.of(context).colorScheme.surface,
                child: SizedBox(
                  height: 72,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Row(
                      children: [
                        // Image podcast
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: SizedBox(
                            width: 48,
                            height: 48,
                            child: (art != null && art.startsWith('http'))
                                ? Image.network(
                                    art,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, __, ___) =>
                                        const Icon(Icons.podcasts),
                                  )
                                : const Icon(Icons.podcasts),
                          ),
                        ),

                        const SizedBox(width: 12),

                        // Titre
                        Expanded(
                          child: Text(
                            item.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),

                        // Bouton play/pause (indépendant)
                        GestureDetector(
                          onTap: () {
                            playing
                                ? audioHandler.pause()
                                : audioHandler.play();
                          },
                          child: Padding(
                            padding: const EdgeInsets.all(8),
                            child: Icon(
                              playing
                                  ? Icons.pause_circle
                                  : Icons.play_circle,
                              size: 34,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}
