import 'package:flutter/foundation.dart';
import 'package:audio_service/audio_service.dart';
import 'package:just_audio/just_audio.dart';

class PodcastAudioHandler extends BaseAudioHandler with QueueHandler, SeekHandler {
  final AudioPlayer _player = AudioPlayer();

  Stream<Duration> get positionStream => _player.positionStream;
  Stream<Duration?> get durationStream => _player.durationStream;

  int _token = 0; // ✅ sert à annuler les anciens appels

  PodcastAudioHandler() {
    _player.playerStateStream.listen((state) {
      debugPrint('playerState: playing=${state.playing} processing=${state.processingState}');
      playbackState.add(
        playbackState.value.copyWith(
          controls: [
            MediaControl.rewind,
            state.playing ? MediaControl.pause : MediaControl.play,
            MediaControl.stop,
            MediaControl.fastForward,
          ],
          playing: state.playing,
          processingState: _mapState(state.processingState),
        ),
      );
    });
  }

  Future<void> playEpisode(MediaItem newItem) async {
    final int myToken = ++_token; // ✅ chaque clic a un token

    try {
      // 1) stop ancien (toujours)
      await _player.stop();

      // Si un clic plus récent est arrivé, on abandonne
      if (myToken != _token) return;

      // 2) update UI/Player immédiatement
      mediaItem.add(newItem);
      queue.add([newItem]);

      playbackState.add(
        playbackState.value.copyWith(
          processingState: AudioProcessingState.loading,
          playing: false,
        ),
      );

      // 3) charge + play
      await _player.setAudioSource(
        AudioSource.uri(Uri.parse(newItem.id)),
        preload: true,
      );

      if (myToken != _token) return;

      await _player.seek(Duration.zero);
      await _player.play();
    } catch (e, st) {
      debugPrint('Audio load error: $e');
      debugPrint('$st');
      await _player.stop();
    }
  }

  @override
  Future<void> play() => _player.play();

  @override
  Future<void> pause() => _player.pause();

  @override
  Future<void> stop() async {
    ++_token;
    await _player.stop();
  }

  @override
  Future<void> seek(Duration position) => _player.seek(position);

  AudioProcessingState _mapState(ProcessingState state) {
    switch (state) {
      case ProcessingState.idle:
        return AudioProcessingState.idle;
      case ProcessingState.loading:
        return AudioProcessingState.loading;
      case ProcessingState.buffering:
        return AudioProcessingState.buffering;
      case ProcessingState.ready:
        return AudioProcessingState.ready;
      case ProcessingState.completed:
        return AudioProcessingState.completed;
    }
  }
}
