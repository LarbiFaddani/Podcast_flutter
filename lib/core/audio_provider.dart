import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:audio_service/audio_service.dart';

import '../features/player/audio_handler.dart';

final audioHandlerProvider = Provider<PodcastAudioHandler>((ref) {
  throw UnimplementedError(
    'audioHandlerProvider must be overridden in main()',
  );
});
