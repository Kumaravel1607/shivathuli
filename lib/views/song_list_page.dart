import 'package:audio_service/audio_service.dart';
import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart'; // ✅ 1. Import the Lottie package
import 'package:shivathuli/models/songDetails_model.dart';
import 'package:shivathuli/models/songList_model.dart';
import 'package:shivathuli/services/api_service.dart';
import 'package:shivathuli/services/my_audio_handler.dart';
import 'package:shivathuli/views/play_page.dart';
import 'package:shivathuli/widgets/mini_player_controller.dart';
import 'package:shivathuli/widgets/song_item.dart';

class SongListPage extends StatefulWidget {
  final int? type;
  final int? id;
  final String collectionTitle;
  final MyAudioHandler audioHandler;

  const SongListPage({
    super.key,
    this.type,
    this.id,
    this.collectionTitle = "பாடல்கள்",
    required this.audioHandler,
  });

  @override
  State<SongListPage> createState() => _SongListPageState();
}

class _SongListPageState extends State<SongListPage> {
  // --- All your state and data-fetching logic remains exactly the same ---
  final ApiService apiService = ApiService();
  List<SongList> songs = [];
  bool isLoading = true;
  final ScrollController _scrollController = ScrollController();
  bool isFetchingMore = false;
  String? nextCursor;
  bool hasMore = true;

  @override
  void initState() {
    super.initState();
    _fetchSongs();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      if (!isFetchingMore && hasMore) {
        _loadMoreSongs();
      }
    }
  }

  Future<void> _fetchSongs() async {
    try {
      if (widget.type != null && widget.id != null) {
        final result = await apiService.fetchSongList(
          type: widget.type!,
          id: widget.id!,
          perPage: 10,
        );
        if (mounted) {
          setState(() {
            songs = result['songs'];
            nextCursor = result['nextCursor'];
            hasMore = nextCursor != null;
            isLoading = false;
          });
        }
      }
    } catch (e) {
      print("Failed to load songs: $e");
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  Future<void> _loadMoreSongs() async {
    if (nextCursor == null) return;
    setState(() => isFetchingMore = true);
    try {
      final result = await apiService.fetchSongList(
        type: widget.type!,
        id: widget.id!,
        perPage: 10,
        cursor: nextCursor,
      );
      if (mounted) {
        setState(() {
          songs.addAll(result['songs']);
          nextCursor = result['nextCursor'];
          hasMore = nextCursor != null;
        });
      }
    } catch (e) {
      print("Error loading more songs: $e");
    } finally {
      if (mounted) {
        setState(() => isFetchingMore = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      
      appBar: AppBar(title: Text(widget.collectionTitle),titleSpacing: 0,),
      body: Stack(
        children: [
          isLoading
              ? const Center(child: CircularProgressIndicator())
              // ✅ 2. MODIFIED THIS SECTION for the empty state
              : songs.isEmpty
                  ? _buildEmptyState() // Use the new empty state widget
                  : _buildSongListView(), // The existing list view

          // The mini player logic remains exactly the same
          _buildMiniPlayer(),
        ],
      ),
    );
  }

  /// ✅ 3. NEW WIDGET for the empty state with Lottie animation
  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Lottie.asset(
            'assets/json/ShivaGod.json', // Path to your Lottie file
            width: 250,
            height: 150,
            fit: BoxFit.contain,
          ),
          const SizedBox(height: 24),
          const Text(
            "பாடல்கள் எதுவும் இல்லை",
            style: TextStyle(fontSize: 16, color: Colors.grey),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
  
  /// ✅ 4. Extracted the existing song list builder into its own method for clarity
  Widget _buildSongListView() {
    return StreamBuilder<MediaItem?>(
      stream: widget.audioHandler.mediaItem,
      builder: (context, mediaItemSnapshot) {
        return StreamBuilder<PlaybackState>(
          stream: widget.audioHandler.playbackState,
          builder: (context, playbackSnapshot) {
            final isPlaying = playbackSnapshot.data?.playing ?? false;
            final currentId = mediaItemSnapshot.data?.id;

            return ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.only(bottom: 80),
              itemCount: songs.length + (isFetchingMore ? 1 : 0),
              itemBuilder: (context, index) {
                if (index == songs.length) {
                  return const Center(child: CircularProgressIndicator());
                }
                final song = songs[index];
                final bool isAudioAvailable = song.group.isAudioAvailability == 1;

                return SongItem(
                  title: song.title,
                  subtitle: song.categoryName ?? '',
                  imageUrl: song.coverImageUrl,
                  isPlaying: currentId == song.songId && isPlaying,
                  isAudioAvailable: isAudioAvailable,
                  onPlayPause: isAudioAvailable
                      ? () async {
                          if (currentId == song.songId) {
                            if (isPlaying) {
                              await widget.audioHandler.pause();
                            } else {
                              await widget.audioHandler.play();
                            }
                          } else {
                            await widget.audioHandler.loadAndPlaySong(song.songId);
                          }
                        }
                      : null,
                  onTapCard: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => PlayerPage(
                          songId: song.songId,
                          audioHandler: widget.audioHandler,
                          isAudioAvailable: isAudioAvailable,
                        ),
                      ),
                    );
                  },
                );
              },
            );
          },
        );
      },
    );
  }
  
  /// ✅ 5. Extracted the mini player into its own method
  Widget _buildMiniPlayer() {
    return Positioned(
      left: 0,
      right: 0,
      bottom: 10,
      child: StreamBuilder<SongDetails?>(
        stream: widget.audioHandler.currentSongStream,
        builder: (context, songDetailsSnapshot) {
          final songDetails = songDetailsSnapshot.data;
          if (songDetails == null || songDetails.group.isAudioAvailability != 1) {
            return const SizedBox.shrink();
          }
          return StreamBuilder<MediaItem?>(
            stream: widget.audioHandler.mediaItem,
            builder: (context, mediaItemSnapshot) {
              final mediaItem = mediaItemSnapshot.data;
              if (mediaItem == null) return const SizedBox.shrink();

              return StreamBuilder<PlaybackState>(
                stream: widget.audioHandler.playbackState,
                builder: (context, playbackSnapshot) {
                  final isPlaying = playbackSnapshot.data?.playing ?? false;

                  return BottomMiniPlayerCard(
                    mediaItem: mediaItem,
                    isPlaying: isPlaying,
                    onPlayPause: () {
                      if (isPlaying) {
                        widget.audioHandler.pause();
                      } else {
                        widget.audioHandler.play();
                      }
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
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}