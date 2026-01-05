import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:audio_service/audio_service.dart';

import '../../core/audio_provider.dart';
import 'audio_handler.dart';

class PlayerScreen extends ConsumerWidget {
  const PlayerScreen({super.key});

  String _fmt(Duration d) {
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    final h = d.inHours;
    if (h > 0) return '$h:$m:$s';
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final baseHandler = ref.watch(audioHandlerProvider);
    final audioHandler = baseHandler as PodcastAudioHandler;

    return Scaffold(
      appBar: AppBar(title: const Text('Lecture')),
      body: StreamBuilder<MediaItem?>(
        stream: audioHandler.mediaItem,
        builder: (context, mediaSnap) {
          final item = mediaSnap.data;

          if (item == null) {
            return const Center(child: Text('Aucun épisode en cours.'));
          }

          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // ✅ IMAGE DE DÉTAIL
                  ClipRRect(
                    borderRadius: BorderRadius.circular(18),
                    child: AspectRatio(
                      aspectRatio: 1, // carré type Spotify
                      child: Image.network(
                        (item.artUri ?? Uri.parse('')).toString(),
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                          color: Colors.black12,
                          alignment: Alignment.center,
                          child: const Icon(Icons.podcasts, size: 64),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // ✅ TITRE + AUTEUR
                  Text(
                    item.title,
                    style: Theme.of(context).textTheme.titleLarge,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    item.artist ?? '',
                    style: Theme.of(context).textTheme.bodyMedium,
                    textAlign: TextAlign.center,
                  ),

                  const SizedBox(height: 20),

                  // ✅ BARRE DE PROGRESSION + TEMPS
                  StreamBuilder<Duration?>(
                    stream: audioHandler.durationStream,
                    builder: (context, durSnap) {
                      final total = durSnap.data ?? item.duration ?? Duration.zero;

                      return StreamBuilder<Duration>(
                        stream: audioHandler.positionStream,
                        builder: (context, posSnap) {
                          var pos = posSnap.data ?? Duration.zero;

                          // Sécurité : éviter slider > duration
                          if (total != Duration.zero && pos > total) {
                            pos = total;
                          }

                          final maxSeconds = total.inSeconds > 0 ? total.inSeconds.toDouble() : 1.0;
                          final valueSeconds = pos.inSeconds.clamp(0, total.inSeconds > 0 ? total.inSeconds : 1).toDouble();

                          return Column(
                            children: [
                              Slider(
                                value: valueSeconds,
                                max: maxSeconds,
                                onChanged: (v) {
                                  audioHandler.seek(Duration(seconds: v.toInt()));
                                },
                              ),
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 6),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(_fmt(pos)),
                                    Text(_fmt(total)),
                                  ],
                                ),
                              ),
                            ],
                          );
                        },
                      );
                    },
                  ),

                  const SizedBox(height: 12),

                  // ✅ CONTROLES
                  StreamBuilder<PlaybackState>(
                    stream: audioHandler.playbackState,
                    builder: (context, stateSnap) {
                      final playing = stateSnap.data?.playing ?? false;

                      return Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          IconButton(
                            iconSize: 38,
                            icon: const Icon(Icons.replay_10),
                            onPressed: () async {
                              final pos = await audioHandler.positionStream.first;
                              final newPos = pos - const Duration(seconds: 10);
                              audioHandler.seek(newPos < Duration.zero ? Duration.zero : newPos);
                            },
                          ),
                          const SizedBox(width: 12),
                          IconButton(
                            iconSize: 70,
                            icon: Icon(
                              playing ? Icons.pause_circle : Icons.play_circle,
                            ),
                            onPressed: () => playing ? audioHandler.pause() : audioHandler.play(),
                          ),
                          const SizedBox(width: 12),
                          IconButton(
                            iconSize: 38,
                            icon: const Icon(Icons.forward_30),
                            onPressed: () async {
                              final pos = await audioHandler.positionStream.first;
                              audioHandler.seek(pos + const Duration(seconds: 30));
                            },
                          ),
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
