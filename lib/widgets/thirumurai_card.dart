// You can create a new file, e.g., lib/widgets/thirumurai_card.dart
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

class ThirumuraiCard extends StatelessWidget {
  final String imageUrl;
  final String title;
  final VoidCallback onTap;

  const ThirumuraiCard({
    super.key,
    required this.imageUrl,
    required this.title,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 90, // Set the fixed width for the entire card
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16), // Match the image's border radius
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // --- Enhanced Image with Caching ---
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: CachedNetworkImage(
                  imageUrl: imageUrl,
                  height: 90,
                  width: 90,
                  fit: BoxFit.cover,
                  // Show a shimmer or spinner while loading
                  placeholder: (context, url) => Container(
                    height: 90,
                    width: 90,
                    color: Colors.grey[200],
                  ),
                  // Show an icon if the image fails
                  errorWidget: (context, url, error) => Container(
                    height: 90,
                    width: 90,
                    color: Colors.grey[200],
                    child: const Icon(Icons.music_note, color: Colors.grey),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              // --- Text using App Theme ---
              SizedBox(
                width: 90,
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                  textAlign: TextAlign.center,
                  maxLines: 2, // Allow for two lines to prevent awkward wrapping
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}