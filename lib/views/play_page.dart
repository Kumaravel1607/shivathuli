// lib/views/play_page.dart

import 'dart:async';
import 'package:audio_service/audio_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:lottie/lottie.dart'; // ✅ 1. Import the Lottie package
import 'package:shivathuli/models/songDetails_model.dart';
import 'package:shivathuli/services/api_service.dart';
import 'package:shivathuli/services/my_audio_handler.dart';
import 'package:shivathuli/widgets/mini_player_controller.dart';
import 'package:shivathuli/widgets/side_menu_drawer.dart';

class PlayerPage extends StatefulWidget {
  final String songId;
  final MyAudioHandler audioHandler;
  final bool isAudioAvailable;

  const PlayerPage({
    super.key,
    required this.songId,
    required this.audioHandler,
    required this.isAudioAvailable,
  });

  @override
  State<PlayerPage> createState() => _PlayerPageState();
}

class _PlayerPageState extends State<PlayerPage> {
  // --- All your state and data logic remains the same ---
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  SongDetails? _currentSong;
  bool _isLoading = true;
  String? _errorMessage;
  int _currentAudioIndex = 0;
  late PageController _pageController;
  bool _isPlaying = false;
  Duration _currentPosition = Duration.zero;
  Duration _totalDuration = Duration.zero;
  StreamSubscription<PlaybackState>? _playbackStateSub;
  StreamSubscription<MediaItem?>? _mediaItemSub;
  StreamSubscription<SongDetails?>? _currentSongSub;

  @override
  void initState() {
    super.initState();
    if (widget.isAudioAvailable) {
      _pageController = PageController(initialPage: 1);
      _subscribeToAudioHandler();
      if (widget.audioHandler.mediaItem.value?.id != widget.songId) {
        widget.audioHandler.loadAndPlaySong(widget.songId);
      }
    } else {
      _pageController = PageController();
      _fetchDetailsForLyrics();
    }
  }

  // --- All your methods (initState, fetch, subscribe, etc.) remain unchanged ---
  Future<void> _fetchDetailsForLyrics() async {
    setState(() => _isLoading = true);
    try {
      final song = await ApiService().fetchSongById(widget.songId);
      if (mounted) {
        setState(() {
          _currentSong = song;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = "Failed to load lyrics.";
          _isLoading = false;
        });
      }
    }
  }

  void _subscribeToAudioHandler() {
    _playbackStateSub = widget.audioHandler.playbackState.listen((state) {
      if (!mounted) return;
      setState(() {
        _isPlaying = state.playing;
        _currentPosition = state.updatePosition;
      });
      if (state.processingState == AudioProcessingState.completed) {
        _skipNext();
      }
    });
    _currentSongSub = widget.audioHandler.currentSongStream.listen(
      (song) {
        if (song != null && mounted) {
          setState(() {
            _currentSong = song;
            _isLoading = false;
            _errorMessage = null;
          });
        }
      },
      onError: (error) {
        if (mounted) {
          setState(() {
            _isLoading = false;
            _errorMessage = "Failed to load song details.";
          });
        }
      },
    );
    _mediaItemSub = widget.audioHandler.mediaItem.listen((mediaItem) {
      if (mediaItem?.duration != null && mounted) {
        setState(() => _totalDuration = mediaItem!.duration!);
      }
    });
  }

  void _togglePlayPause() {
    if (_isPlaying) {
      widget.audioHandler.pause();
    } else {
      widget.audioHandler.play();
    }
  }

  void _skipNext() => widget.audioHandler.skipToNext();
  void _skipPrevious() => widget.audioHandler.skipToPrevious();

  @override
  void dispose() {
    _playbackStateSub?.cancel();
    _mediaItemSub?.cancel();
    _currentSongSub?.cancel();
    _pageController.dispose();
    super.dispose();
  }
  
  // --- The main build method remains the same ---
  @override
  Widget build(BuildContext context) {
    return Scaffold(
   
      key: _scaffoldKey,
      endDrawer: SideMenuDrawer(audioHandler: widget.audioHandler),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          _currentSong?.title ?? "Loading...",
          style: const TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.menu, color: Colors.black),
            onPressed: () => _scaffoldKey.currentState?.openEndDrawer(),
          ),
        ],
        centerTitle: true,
      ),
      body: Stack(
        children: [
          if (!_isLoading && _currentSong != null && _errorMessage == null)
            widget.isAudioAvailable
                ? _buildFullPlayerUI()
                // ✅ 2. MODIFIED to use the new empty state widget
                : _buildLyricsOnlyUI(),
          if (_isLoading) const Center(child: CircularProgressIndicator()),
          if (_errorMessage != null)
            Center(
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Text(
                  _errorMessage!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.red, fontSize: 16),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildFullPlayerUI() {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      children: [
        Expanded(
          child: PageView(
            controller: _pageController,
            // ✅ 3. MODIFIED to use the new empty state widget
            children: [_buildLyricsPage(), _buildPlayerPage(textTheme)],
          ),
        ),
        const SizedBox(height: 8),
        _buildPageIndicator(),
        const SizedBox(height: 8),
      ],
    );
  }

  /// ✅ 4. NEW WIDGET to show the Lottie animation for any empty lyrics state
  Widget _buildEmptyLyricsState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.only(top: 50.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Lottie.asset(
              'assets/json/ShivaGod.json', // Your Lottie file path
              width: 200,
              height: 200,
            ),
            const SizedBox(height: 16),
            const Text(
              'Lyrics not available',
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLyricsOnlyUI() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: (_currentSong?.lyrics != null && _currentSong!.lyrics!.isNotEmpty)
          ? Html(data: _currentSong!.lyrics!)
          // Use the new empty state widget here
          : _buildEmptyLyricsState(),
    );
  }

  Widget _buildLyricsPage() {
    if (_currentSong == null) return const SizedBox.shrink();
    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: (_currentSong!.lyrics != null &&
                    _currentSong!.lyrics!.trim().isNotEmpty)
                ? Html(data: _currentSong!.lyrics!)
                // Use the new empty state widget here too
                : _buildEmptyLyricsState(),
          ),
        ),
        BottomMiniPlayerCard(
          mediaItem: MediaItem(
            id: _currentSong!.songId,
            title: _currentSong!.title,
            album: _currentSong!.category?.name ?? '',
            artUri: Uri.parse(_currentSong!.coverImage.toString()),
          ),
          isPlaying: _isPlaying,
          onPlayPause: _togglePlayPause,
          onNext: _skipNext,
          onPrevious: _skipPrevious,
          onTap: () {
            _pageController.animateToPage(
              1,
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeInOut,
            );
          },
        ),
      ],
    );
  }
  
  // --- No other changes are needed to the rest of the file ---

  Widget _buildPlayerPage(TextTheme textTheme) {
    if (_currentSong == null) return const SizedBox.shrink();
    return SingleChildScrollView(
      padding: const EdgeInsets.all(10.0),
      child: Column(
        children: [
          _buildArtworkSection(textTheme, _currentSong!),
          const SizedBox(height: 20),
          _buildPlaybackControls(),
          _buildProgressBar(),
          const SizedBox(height: 20),
          if (_currentSong!.audios.length > 1) _buildSingersList(),
        ],
      ),
    );
  }

  Widget _buildPlaybackControls() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        IconButton(
          onPressed: _skipPrevious,
          icon: const Icon(Icons.skip_previous, size: 36),
        ),
        IconButton(
          onPressed: _togglePlayPause,
          icon: Icon(
            _isPlaying ? Icons.pause_circle_filled : Icons.play_circle_fill,
            size: 48,
            color: Colors.deepOrange,
          ),
        ),
        IconButton(
          onPressed: _skipNext,
          icon: const Icon(Icons.skip_next, size: 36),
        ),
      ],
    );
  }

  Widget _buildProgressBar() {
    final maxDuration = _totalDuration.inMilliseconds.toDouble();
    final currentValue =
        _currentPosition.inMilliseconds.toDouble().clamp(0.0, maxDuration);
    return Column(
      children: [
        Slider(
          value: maxDuration > 0 ? currentValue : 0.0,
          max: maxDuration > 0 ? maxDuration : 1.0,
          onChanged: (value) {
            widget.audioHandler.seek(Duration(milliseconds: value.toInt()));
          },
          activeColor: Colors.deepOrange,
          inactiveColor: Colors.grey[300],
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(_formatDuration(_currentPosition)),
              Text(_formatDuration(_totalDuration)),
            ],
          ),
        ),
      ],
    );
  }

  String _formatDuration(Duration d) {
    final minutes = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  Widget _buildArtworkSection(TextTheme textTheme, SongDetails song) {
    const double artworkWidth = 300.0;
    const double artworkHeight = 420.0;
    const double gradientHeight = artworkHeight * 0.25;
    const Radius bottomCurveRadius = Radius.circular(150);
    const Radius topCurveRadius = Radius.circular(32);

    return Center(
      child: ClipRRect(
        borderRadius: const BorderRadius.only(
          topLeft: topCurveRadius,
          topRight: topCurveRadius,
          bottomLeft: bottomCurveRadius,
          bottomRight: bottomCurveRadius,
        ),
        child: SizedBox(
          width: artworkWidth,
          height: artworkHeight,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.network(
                song.coverImage.toString(),
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => Container(
                  color: Colors.grey[200],
                  child: const Icon(
                    Icons.broken_image,
                    size: 60,
                    color: Colors.grey,
                  ),
                ),
              ),
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                height: gradientHeight,
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Colors.transparent, const Color.fromARGB(255, 0, 0, 0).withOpacity(0.9)],
                      stops: const [0.0, 0.4],
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0),
                        child: Text(
                          song.title,
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.headlineSmall?.copyWith(
                            color: Colors.deepOrange,
                            fontWeight: FontWeight.bold,
                            fontSize: 22,
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        song.category?.name.toString() ?? '',
                        style: textTheme.bodyLarge?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSingersList() {
    if (_currentSong == null) return const SizedBox.shrink();
    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: _currentSong!.audios.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final audio = _currentSong!.audios[index];
          final isSelected = _currentAudioIndex == index;
          return GestureDetector(
            onTap: () {
              if (!isSelected) {
                setState(() => _currentAudioIndex = index);
                widget.audioHandler.playNewAudioUrl(audio.url);
              }
            },
            child: Chip(
              label: Text(
                audio.singerName,
                style: TextStyle(
                  color: isSelected ? Colors.white : Colors.deepOrange,
                  fontWeight: FontWeight.bold,
                ),
              ),
              backgroundColor: isSelected ? Colors.deepOrange : Colors.white,
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: const BorderSide(color: Colors.deepOrange),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildPageIndicator() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(2, (index) {
        return AnimatedBuilder(
          animation: _pageController,
          builder: (context, child) {
            double selectedness = 0.0;
            if (_pageController.hasClients && _pageController.page != null) {
              selectedness =
                  (1 - ((_pageController.page! - index).abs())).clamp(0.0, 1.0);
            }
            final color = Color.lerp(
              Colors.grey,
              Colors.deepOrange,
              selectedness,
            );
            return Container(
              margin: const EdgeInsets.symmetric(horizontal: 6),
              width: 12,
              height: 12,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            );
          },
        );
      }),
    );
  }
}