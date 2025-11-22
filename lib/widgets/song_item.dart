// lib/widgets/song_item.dart

import 'package:flutter/material.dart';

class SongItem extends StatelessWidget {
  final String title;
  final String subtitle;
  final bool isPlaying;
  final bool isAudioAvailable; // ✅ New property to control UI
  final VoidCallback? onPlayPause;
  final VoidCallback? onTapCard;
  final String? imageUrl;

  const SongItem({
    super.key,
    required this.title,
    required this.subtitle,
    required this.isAudioAvailable, // ✅ Accept the new property
    this.isPlaying = false,
    this.onPlayPause,
    this.onTapCard,
    this.imageUrl,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 5),
      child: Container(
        decoration: BoxDecoration(
          color: isPlaying ? const Color(0xFFFFDEC1) : Colors.white,
          borderRadius: BorderRadius.circular(10),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.12),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
            if (isPlaying)
              BoxShadow(
                color: const Color(0xF8F1CD9A).withOpacity(0.3),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
          ],
          border: Border.all(
            color: isPlaying ? const Color(0xFFFDB771) : Colors.grey.shade200,
            width: 1.5,
          ),
        ),
        child: ListTile(
          onTap: onTapCard,
          contentPadding: const EdgeInsets.symmetric(horizontal: 10),
          leading: imageUrl != null && imageUrl!.isNotEmpty
              ? CircleAvatar(
                  radius: 24,
                  backgroundImage: NetworkImage(imageUrl!),
                  backgroundColor: Colors.grey[200],
                )
              : CircleAvatar(
                  radius: 24,
                  backgroundColor: Colors.grey[200],
                  child: const Icon(Icons.music_note, color: Colors.grey),
                ),
          title: Text(
            title,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: isPlaying ? Colors.pink.shade700 : Colors.black87,
              fontSize: 16,
            ),
          ),
          subtitle: Text(
            subtitle,
            style: TextStyle(
              color: isPlaying ? Colors.pink.shade700 : Colors.black54,
              fontSize: 14,
            ),
          ),
          // ✅ CHANGE: Conditionally display the trailing icon
          // If audio is not available, the trailing widget will be null (nothing displayed).
          trailing: isAudioAvailable
              ? Material(
                  color:
                      isPlaying ? Colors.pink.shade400 : Colors.pink.shade200,
                  shape: const CircleBorder(),
                  child: IconButton(
                    icon: Icon(
                      isPlaying ? Icons.pause : Icons.play_arrow,
                      color: Colors.white,
                    ),
                    onPressed: onPlayPause,
                    tooltip: isPlaying ? 'Pause' : 'Play',
                  ),
                )
              : null, // ✅ If audio is not available, show nothing.
        ),
      ),
    );
  }
}