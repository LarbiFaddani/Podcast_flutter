import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:audio_service/audio_service.dart';

import '../../data/models/podcast_model.dart';
import '../../data/models/episode_model.dart';
import '../../core/audio_provider.dart';
import '../../core/router.dart';

class PodcastDetailsScreen extends StatelessWidget {
  final Podcast podcast;

  const PodcastDetailsScreen({
    super.key,
    required this.podcast,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(podcast.title)),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Image.network(
            podcast.imageUrl,
            height: 220,
            width: double.infinity,
            fit: BoxFit.cover,
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              podcast.description,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              'Épisodes',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: ListView.separated(
              itemCount: podcast.episodes.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final episode = podcast.episodes[index];
                return EpisodeTile(
                  episode: episode,
                  podcastTitle: podcast.title,
                  podcastImageUrl: podcast.imageUrl,
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class EpisodeTile extends ConsumerWidget {
  final Episode episode;
  final String podcastTitle;
  final String podcastImageUrl;

  const EpisodeTile({
    super.key,
    required this.episode,
    required this.podcastTitle,
    required this.podcastImageUrl,
  });

  MediaItem _toMediaItem() {
    return MediaItem(
      id: episode.audioUrl,
      title: episode.title,
      artist: podcastTitle,
      duration: Duration(minutes: episode.durationMinutes),
      artUri: Uri.parse(podcastImageUrl),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final audioHandler = ref.watch(audioHandlerProvider);

    return StreamBuilder<MediaItem?>(
      stream: audioHandler.mediaItem,
      builder: (context, mediaSnap) {
        final current = mediaSnap.data;
        final isCurrent = current?.id == episode.audioUrl;

        return StreamBuilder<PlaybackState>(
          stream: audioHandler.playbackState,
          builder: (context, stateSnap) {
            final playing = stateSnap.data?.playing ?? false;
            final showPause = isCurrent && playing;

            Future<void> startThisEpisode() async {
              // Si c’est l’épisode courant et qu’il est en pause -> reprendre
              if (isCurrent) {
                if (!playing) {
                  await audioHandler.play();
                }
                return;
              }

              // Sinon : stop ancien + update mediaItem + play (fait dans playEpisode)
              await audioHandler.playEpisode(_toMediaItem());
            }

            return ListTile(
              title: Text(
                episode.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              subtitle: Text('${episode.durationMinutes} min'),

              // ✅ Icône : action play/pause (sans naviguer)
              trailing: IconButton(
                icon: Icon(showPause ? Icons.pause : Icons.play_arrow),
                onPressed: () async {
                  if (isCurrent) {
                    if (showPause) {
                      await audioHandler.pause();
                    } else {
                      await audioHandler.play();
                    }
                  } else {
                    await startThisEpisode();
                  }
                },
              ),

              // ✅ Tap ligne : lance l’épisode cliqué + ouvre /player
              onTap: () async {
  await audioHandler.playEpisode(
    MediaItem(
      id: episode.audioUrl,
      title: episode.title,
      artist: podcastTitle,
      duration: Duration(minutes: episode.durationMinutes),
      artUri: Uri.parse(podcastImageUrl),
    ),
  );

  appRouter.push('/player');
},

            );
          },
        );
      },
    );
  }
}
