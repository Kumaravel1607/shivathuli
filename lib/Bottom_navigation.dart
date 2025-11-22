import 'dart:async'; // ✅ 1. Import 'dart:async' for StreamSubscription
import 'package:audio_service/audio_service.dart';
import 'package:flutter/material.dart';
import 'package:shivathuli/services/my_audio_handler.dart';
import 'package:shivathuli/views/event_page.dart';
import 'package:shivathuli/views/home_page.dart';
import 'package:shivathuli/views/notifications_page.dart';
import 'package:shivathuli/views/play_page.dart';
import 'package:shivathuli/views/profile_page.dart';
import 'package:shivathuli/widgets/mini_player_controller.dart';

class BottomNavigationScreen extends StatefulWidget {
  final MyAudioHandler audioHandler;
  const BottomNavigationScreen({super.key, required this.audioHandler});

  @override
  State<BottomNavigationScreen> createState() => _BottomNavigationScreenState();
}

class _BottomNavigationScreenState extends State<BottomNavigationScreen> {
  int _selectedIndex = 0;
  late final List<Widget> _pages;

  // ✅ 2. State variables to manage mini player visibility
  bool _isMiniPlayerVisible = true;
  StreamSubscription<MediaItem?>? _mediaItemSubscription;
  String? _currentSongId;

  @override
  void initState() {
    super.initState();
    _pages = [
      HomePage(audioHandler: widget.audioHandler),
      EventsScreen(),
      const SizedBox.shrink(), // Placeholder for the middle button
      const NotificationsPage(),
      const ProfileSettingsPage(),
    ];

    // ✅ 3. Listen for song changes to automatically show the player again
    _mediaItemSubscription = widget.audioHandler.mediaItem.listen((mediaItem) {
      if (mediaItem != null) {
        // If the song ID changes, it's a new song.
        if (mediaItem.id != _currentSongId) {
          //
          setState(() {
            _isMiniPlayerVisible = true; // Make the player visible for the new song
            _currentSongId = mediaItem.id; // Update the current song ID
          });
        }
      }
    });
  }

  @override
  void dispose() {
    // ✅ 4. Clean up the subscription to prevent memory leaks
    _mediaItemSubscription?.cancel();
    super.dispose();
  }

  void _onItemTapped(int index) {
    if (index == 2) {
      final currentMediaItem = widget.audioHandler.mediaItem.value;
      if (currentMediaItem != null) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => PlayerPage(
              songId: currentMediaItem.id,
              audioHandler: widget.audioHandler,
              isAudioAvailable: true,
            ),
          ),
        );
      }
      return;
    }
    setState(() => _selectedIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          IndexedStack(
            index: _selectedIndex,
            children: _pages,
          ),
          // The single, centralized mini player
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: _buildMiniPlayer(),
          ),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home_outlined), activeIcon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.image_search), activeIcon: Icon(Icons.image_search_rounded), label: 'Events'),
          BottomNavigationBarItem(icon: Icon(Icons.play_circle_outline), activeIcon: Icon(Icons.play_circle_filled), label: 'Play'),
          BottomNavigationBarItem(icon: Icon(Icons.notifications_none), activeIcon: Icon(Icons.notifications), label: 'Updates'),
          BottomNavigationBarItem(icon: Icon(Icons.person_outline), activeIcon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }

  Widget _buildMiniPlayer() {
    return StreamBuilder<MediaItem?>(
      stream: widget.audioHandler.mediaItem,
      builder: (context, snapshot) {
        final mediaItem = snapshot.data;
        
        // ✅ 5. The player is now only visible if a song is loaded AND our visibility flag is true
        if (mediaItem == null || !_isMiniPlayerVisible) {
          return const SizedBox.shrink();
        }

        return StreamBuilder<PlaybackState>(
          stream: widget.audioHandler.playbackState,
          builder: (context, stateSnapshot) {
            final playing = stateSnapshot.data?.playing ?? false;
            return Container(
              margin: EdgeInsets.only(bottom: 10),
              child: BottomMiniPlayerCard(
                mediaItem: mediaItem,
                isPlaying: playing,
                onPlayPause: () {
                  playing
                      ? widget.audioHandler.pause()
                      : widget.audioHandler.play();
                },
                onNext: widget.audioHandler.skipToNext,
                onPrevious: widget.audioHandler.skipToPrevious,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => PlayerPage(
                        songId: mediaItem.id,
                        audioHandler: widget.audioHandler,
                        isAudioAvailable: true,
                      ),
                    ),
                  );
                },
                // ✅ 6. The close button now just updates the local state to hide the player
                onClose: () {
                  setState(() {
                    _isMiniPlayerVisible = false;
                  });
                },
              ),
            );
          },
        );
      },
    );
  }
}