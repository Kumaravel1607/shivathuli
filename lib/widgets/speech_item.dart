import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

class SpeechItem extends StatelessWidget {
  final String imageUrl;
  final String title;
  final VoidCallback onTap;

  const SpeechItem({
    super.key,
    required this.imageUrl,
    required this.title,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 85,
        margin: const EdgeInsets.only(right: 10),
        child: Column(
          children: [
            // --- ENHANCED CircleAvatar ---
            CircleAvatar(
              radius: 40,
              backgroundColor: Colors.grey[200], // A lighter fallback color
              child: ClipOval( // Use ClipOval to ensure the image is circular
                child: CachedNetworkImage(
                  imageUrl: imageUrl,
                  fit: BoxFit.cover,
                  width: 80, // Match the diameter of the CircleAvatar
                  height: 80,
                  // Placeholder while the image is loading
                  placeholder: (context, url) => Center(
                    child: CircularProgressIndicator(
                      strokeWidth: 2.0,
                      color: Colors.grey[400],
                    ),
                  ),
                  // Widget to show if the image fails to load
                  errorWidget: (context, url, error) => const Icon(
                    Icons.person, // A fallback icon
                    color: Colors.grey,
                    size: 40,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              title,
              textAlign: TextAlign.center,
              style: textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w500,
                fontSize: 13,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}