import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart'; // ✅ 1. Import package
import 'package:lottie/lottie.dart'; // ✅ 2. Import package
import 'package:shivathuli/models/category_model.dart';
import 'package:shivathuli/models/group_model.dart';
import 'package:shivathuli/models/singer_model.dart';
import 'package:shivathuli/services/api_service.dart';
import 'package:shivathuli/services/my_audio_handler.dart';
import 'package:shivathuli/views/song_list_page.dart';

class FilterListPage extends StatefulWidget {
  final int type; // 1 = Songs, 2 = Speeches, 3 = Thirumuraikal
  final MyAudioHandler audioHandler;

  const FilterListPage({
    super.key,
    required this.type,
    required this.audioHandler,
  });

  @override
  State<FilterListPage> createState() => _FilterListPageState();
}

class _FilterListPageState extends State<FilterListPage> {
  final ApiService apiService = ApiService();
  List<dynamic> items = [];
  
  // ✅ 3. Add states for loading and errors
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadItems();
  }

  Future<void> _loadItems() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      List<dynamic> result = [];
      switch (widget.type) {
        case 1: // Songs as groups
          result = await apiService.fetchGroups();
          break;
        case 2: // Speeches as singers
          result = await apiService.fetchSingers();
          break;
        case 3: // Thitrumuraikal as categories
          result = await apiService.fetchCategories();
          break;
      }
      if (mounted) setState(() => items = result);
    } catch (e) {
      print("Failed to load items: $e");
      if (mounted) {
        setState(() {
          _errorMessage = "Could not load items. Please try again later.";
        });
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: Text(_getPageTitle()),
      ),
      // ✅ 4. Use a helper to build the body based on state
      body: _buildBody(),
    );
  }

  String _getPageTitle() {
    switch (widget.type) {
      case 1:
        return "Groups";
      case 2:
        return "Speeches";
      case 3:
        return "Thirumuraikal";
      default:
        return "Library";
    }
  }

  /// Builds the body content based on the current state (loading, error, empty, or data).
  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_errorMessage != null) {
      return Center(child: Text(_errorMessage!));
    }
    if (items.isEmpty) {
      // ✅ 5. Call the new empty state widget
      return _buildEmptyState();
    }
    return _buildGridView();
  }

  /// ✅ 6. NEW WIDGET: Shows a Lottie animation when no items are found.
  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Lottie.asset(
            'assets/json/ShivaGod.json', // Path to your Lottie file
            width: 250,
            height: 150,
          ),
          const SizedBox(height: 24),
          Text(
            'No items found in this category.',
            style: TextStyle(fontSize: 16, color: Colors.grey[600]),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  /// Builds the main GridView when data is available.
  Widget _buildGridView() {
    return GridView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: items.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2, // Changed to 2 columns for better image display
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 0.85, // Adjusted for a taller appearance
      ),
      itemBuilder: (context, index) {
        final item = items[index];
        String title = "";
        String imageUrl = "";
        int id = 0;

        // Simplified data mapping
        if (item is Group) {
          title = item.name;
          imageUrl = item.imageUrl;
          id = item.id;
        } else if (item is Singer) {
          title = item.name;
          imageUrl = item.imageUrl;
          id = item.id;
        } else if (item is Category) {
          title = item.name;
          imageUrl = item.imageUrl;
          id = item.id;
        }

        return GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => SongListPage(
                  audioHandler: widget.audioHandler,
                  type: widget.type,
                  id: id,
                  collectionTitle: title,
                ),
              ),
            );
          },
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Card(
                  clipBehavior: Clip.antiAlias,
                  elevation: 3,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: imageUrl.isNotEmpty
                      // ✅ 7. Replaced Image.network with CachedNetworkImage
                      ? CachedNetworkImage(
                          imageUrl: imageUrl,
                          fit: BoxFit.cover,
                          width: double.infinity,
                          placeholder: (context, url) => const Center(
                            child: CircularProgressIndicator(strokeWidth: 2.0),
                          ),
                          errorWidget: (context, url, error) =>
                              const Icon(Icons.broken_image, color: Colors.grey),
                        )
                      : _buildGradientCard(title), // Fallback for groups
                ),
              ),
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4.0),
                child: Text(
                  title,
                  textAlign: TextAlign.start,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  /// Helper to build the gradient card for items without an image (like Groups).
  Widget _buildGradientCard(String title) {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Colors.orange, Colors.deepOrangeAccent],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}