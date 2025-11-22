import 'package:flutter/material.dart';
import 'package:audio_service/audio_service.dart';
import 'package:cached_network_image/cached_network_image.dart'; // Using cached image for better performance

class BottomMiniPlayerCard extends StatelessWidget {
  final MediaItem mediaItem;
  final bool isPlaying;
  final VoidCallback onPlayPause;
  final VoidCallback? onTap;
  final VoidCallback? onNext;
  final VoidCallback? onPrevious;
  final VoidCallback? onClose; // ✅ 1. Add a new callback for the close action

  const BottomMiniPlayerCard({
    Key? key,
    required this.mediaItem,
    required this.isPlaying,
    required this.onPlayPause,
    this.onTap,
    this.onNext,
    this.onPrevious,
    this.onClose, // ✅ 2. Add it to the constructor
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      // Using a Card for a consistent look and feel
      child: Card(
        margin: const EdgeInsets.symmetric(horizontal: 10),
        elevation: 6,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Container(
          height: 65, // Slightly smaller height for a sleeker look
          padding: const EdgeInsets.only(left: 8), // Padding only on the left
          color: Colors.white,
          child: Row(
            children: [
              // Artwork
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: CachedNetworkImage(
                  imageUrl: mediaItem.artUri.toString(),
                  width: 48,
                  height: 48,
                  fit: BoxFit.cover,
                  placeholder: (context, url) => Container(color: Colors.grey[200]),
                  errorWidget: (context, url, error) => const Icon(Icons.music_note, color: Colors.grey),
                ),
              ),
              const SizedBox(width: 12),

              // Title & Album
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      mediaItem.title,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      mediaItem.album ?? '',
                      style: const TextStyle(fontSize: 12, color: Colors.grey),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),

              // Playback Controls
              if (onPrevious != null)
                IconButton(
                  icon: const Icon(Icons.skip_previous),
                  onPressed: onPrevious,
                  color: Colors.black54,
                ),
              IconButton(
                icon: Icon(
                  isPlaying ? Icons.pause : Icons.play_arrow,
                  size: 32,
                ),
                onPressed: onPlayPause,
                color: Colors.deepOrange,
              ),
              if (onNext != null)
                IconButton(
                  icon: const Icon(Icons.skip_next),
                  onPressed: onNext,
                  color: Colors.black54,
                ),
              
              // ✅ 3. Add the new Close Button
              if (onClose != null)
                IconButton(
                  icon: const Icon(Icons.close, size: 22),
                  onPressed: onClose,
                  color: Colors.grey,
                ),
            ],
          ),
        ),
      ),
    );
  }
}