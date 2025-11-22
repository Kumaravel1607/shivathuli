import 'dart:async';
import 'package:audio_service/audio_service.dart';
import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';
import 'package:rxdart/rxdart.dart';
import 'package:shivathuli/models/songDetails_model.dart';
import 'package:shivathuli/services/api_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MyAudioHandler extends BaseAudioHandler {
  final AudioPlayer player = AudioPlayer();
  final ApiService _apiService = ApiService();

  final _currentSongSubject = BehaviorSubject<SongDetails?>();
  Stream<SongDetails?> get currentSongStream => _currentSongSubject.stream;

  Timer? _saveTimer;
  bool _isLoading = false;

  MyAudioHandler() {
    player.playbackEventStream.map(_transformEvent).pipe(playbackState);

    player.processingStateStream.listen((state) {
      if (state == ProcessingState.completed) skipToNext();
    });

    _loadLastSong();

    player.positionStream.listen((_) {
      _saveTimer?.cancel();
      _saveTimer = Timer(const Duration(seconds: 5), () => _saveCurrentSong());
    });
  }

  Future<void> _loadLastSong() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final songId = prefs.getString('last_song_id');
      final position = prefs.getInt('last_song_position') ?? 0;

      if (songId != null) {
        await loadAndPlaySong(songId);
        if (position > 0) {
          await player.seek(Duration(milliseconds: position));
        }
        pause();
      }
    } catch (e) {
      debugPrint("Failed to load last song: $e");
    }
  }

  Future<void> _saveCurrentSong() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (mediaItem.value != null) {
        await prefs.setString('last_song_id', mediaItem.value!.id);
        await prefs.setInt(
          'last_song_position',
          player.position.inMilliseconds,
        );
      }
    } catch (e) {
      debugPrint("Failed to save current song: $e");
    }
  }

  Future<void> loadAndPlaySong(String songId) async {
    if (_isLoading) {
      debugPrint("Load request ignored: another load is already in progress.");
      return;
    }
    _isLoading = true;

    try {
      // ===================================================================
      // == FIX: Stop the player to ensure it's in a clean state before loading ==
      // ===================================================================
      await player.stop();

      final song = await _apiService.fetchSongById(songId);
      if (song.audios.isEmpty) {
        throw Exception('Song has no available audio tracks.');
      }
      _currentSongSubject.add(song);

      final audioUrl = song.audios.first.url;
      final newMediaItem = MediaItem(
        id: song.songId,
        title: song.title,
        album: song.category.name,
        artUri: Uri.tryParse(song.coverImage) ?? Uri(),
      );
      mediaItem.add(newMediaItem);

      // Now that the player is stopped, this call is safe.
      final duration = await player.setAudioSource(
        AudioSource.uri(Uri.parse(audioUrl), tag: newMediaItem),
      );
      if (duration != null) {
        mediaItem.add(newMediaItem.copyWith(duration: duration));
      }

      play();
      _saveCurrentSong();
    } catch (e) {
      // The PlayerInterruptedException should no longer happen, but other errors are still caught.
      debugPrint("Error in loadAndPlaySong: $e");
      _currentSongSubject.addError(e);
    } finally {
      _isLoading = false;
    }
  }

  Future<void> playNewAudioUrl(String url) async {
    if (mediaItem.value == null || _isLoading) return;

    _isLoading = true;
    try {
      // ===================================================================
      // == FIX: Also stop the player here before changing the audio source ==
      // ===================================================================
      await player.stop();

      await player.setAudioSource(
        AudioSource.uri(Uri.parse(url), tag: mediaItem.value),
      );
      play();
      _saveCurrentSong();
    } catch (e) {
      debugPrint("Failed to play new URL: $e");
    } finally {
      _isLoading = false;
    }
  }

  @override
  Future<void> play() async {
    await player.play();
  }

  @override
  Future<void> pause() async {
    await player.pause();
  }

  @override
  Future<void> seek(Duration position) async {
    await player.seek(position);
  }

  @override
  Future<void> skipToNext() async {
    final currentSong = _currentSongSubject.value;
    if (currentSong?.nextSongId != null &&
        currentSong!.nextSongId!.isNotEmpty) {
      await loadAndPlaySong(currentSong.nextSongId!);
    }
  }

  @override
  Future<void> skipToPrevious() async {
    final currentSong = _currentSongSubject.value;
    if (currentSong?.previousSongId != null &&
        currentSong!.previousSongId!.isNotEmpty) {
      await loadAndPlaySong(currentSong.previousSongId!);
    } else {
      await player.seek(Duration.zero);
    }
  }

  PlaybackState _transformEvent(PlaybackEvent event) {
    return PlaybackState(
      controls: [
        MediaControl.skipToPrevious,
        player.playing ? MediaControl.pause : MediaControl.play,
        MediaControl.skipToNext,
      ],
      systemActions: const {
        MediaAction.seek,
        MediaAction.seekForward,
        MediaAction.seekBackward,
      },
      processingState: const {
        ProcessingState.idle: AudioProcessingState.idle,
        ProcessingState.loading: AudioProcessingState.loading,
        ProcessingState.buffering: AudioProcessingState.buffering,
        ProcessingState.ready: AudioProcessingState.ready,
        ProcessingState.completed: AudioProcessingState.completed,
      }[player.processingState]!,
      playing: player.playing,
      updatePosition: player.position,
      bufferedPosition: player.bufferedPosition,
      speed: player.speed,
    );
  }

  @override
  Future<void> onTaskRemoved() {
    stop();
    return super.onTaskRemoved();
  }

  @override
  Future<void> stop() {
    _currentSongSubject.close();
    player.dispose();
    return super.stop();
  }
}
