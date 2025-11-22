import 'package:flutter/material.dart';
import 'package:shivathuli/models/category_model.dart';
import 'package:shivathuli/models/group_model.dart';
import 'package:shivathuli/models/singer_model.dart';
import 'package:shivathuli/services/api_service.dart';
import 'package:shivathuli/services/my_audio_handler.dart';
import 'package:shivathuli/views/filter_page.dart';
import 'package:shivathuli/views/song_list_page.dart';
import 'package:shivathuli/widgets/speech_item.dart';
import 'package:shivathuli/widgets/thirumurai_card.dart';
// Note: You no longer need to import mini_player_controller.dart or play_page.dart here

class HomePage extends StatefulWidget {
  final MyAudioHandler audioHandler;
  const HomePage({super.key, required this.audioHandler});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  // --- All your data loading logic remains exactly the same ---
  final ApiService apiService = ApiService();
  List<Category> categories = [];
  List<Singer> singers = [];
  List<Group> groups = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadInitialData();
  }

  Future<void> _loadInitialData() async {
    setState(() => isLoading = true);
    try {
      final results = await Future.wait([
        apiService.fetchGroups(),
        apiService.fetchCategories(),
        apiService.fetchSingers(),
      ]);
      if (!mounted) return;
      setState(() {
        groups = results[0] as List<Group>;
        categories = results[1] as List<Category>;
        singers = results[2] as List<Singer>;
        isLoading = false;
      });
    } catch (e) {
      print("Error fetching home data: $e");
      if (mounted) setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(60.0),
        child: _buildCustomAppBar(context),
      ),
      // ✅ THE BODY IS NO LONGER A STACK.
      // It is now just the scrollable content, as the mini player is handled by the parent screen.
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              // Add bottom padding so content doesn't hide behind the persistent mini player
              padding: const EdgeInsets.only(bottom: 80.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 16),
                  _buildFilterChips(),
                  const SizedBox(height: 10),
                  _buildGroupGrid(),
                  const SizedBox(height: 10),
                  _buildSectionHeader(context, "Speeches", 2, textTheme),
                  const SizedBox(height: 10),
                  _buildSpeechesList(),
                  const SizedBox(height: 10),
                  _buildSectionHeader(context, "Thirumuraikal", 3, textTheme),
                  const SizedBox(height: 15),
                  _buildThirumuraikalList(),
                  const SizedBox(height: 10),
                ],
              ),
            ),
    );
  }

  // --- All your _build methods are below ---
  // --- They remain unchanged, except for the complete REMOVAL of _buildMiniPlayerIfNeeded() ---

  Widget _buildCustomAppBar(BuildContext context) {
    return SafeArea(
      child: Container(
        color: Theme.of(context).primaryColor,
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
        child: Row(
          children: [
            Expanded(
              child: Container(
                height: 40,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20.0),
                ),
                child: const TextField(
                  decoration: InputDecoration(
                    hintText: 'Search',
                    prefixIcon: Icon(Icons.search, color: Colors.grey),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(vertical: 10),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            IconButton(
              icon: const Icon(Icons.notifications_outlined, color: Colors.white),
              onPressed: () {},
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterChips() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        _buildFilterChip(Icons.favorite_border, "Favorites"),
        _buildFilterChip(Icons.history, "Recent"),
        _buildFilterChip(Icons.person_outline, "Most Viewed"),
      ],
    );
  }

  Widget _buildFilterChip(IconData icon, String label) {
    return ActionChip(
      avatar: Icon(icon, size: 18, color: Colors.black87),
      label: Text(label),
      onPressed: () {},
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: Colors.grey.shade300),
      ),
    );
  }

  Widget _buildGroupGrid() {
    final displayGroups = groups.length >= 4 ? groups.sublist(0, 4) : groups;
    return Padding(
      padding: const EdgeInsets.all(10.0),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: displayGroups.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
          childAspectRatio: 3,
        ),
        itemBuilder: (context, index) {
          final group = displayGroups[index];
          return GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => SongListPage(
                    audioHandler: widget.audioHandler,
                    type: 1,
                    id: group.id,
                    collectionTitle: group.name,
                  ),
                ),
              );
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12.0),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                gradient: const LinearGradient(
                  colors: [Colors.orange, Colors.deepOrangeAccent],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(6.0),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white.withOpacity(0.8), width: 1.5),
                    ),
                    child: const Icon(Icons.music_note, color: Colors.white, size: 20),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      group.name,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildSectionHeader(
    BuildContext context,
    String title,
    int type,
    TextTheme textTheme,
  ) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => FilterListPage(
              type: type,
              audioHandler: widget.audioHandler,
            ),
          ),
        );
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Container(
          decoration: BoxDecoration(
            color: const Color(0xFFFDEEE2),
            border: Border.all(color: const Color.fromARGB(137, 214, 214, 214)),
            borderRadius: BorderRadius.circular(8.0),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                  color: Colors.black87,
                ),
              ),
              const Icon(
                Icons.arrow_forward_ios,
                size: 16,
                color: Colors.black54,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSpeechesList() {
    return SizedBox(
      height: 130,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: singers.length,
        itemBuilder: (context, index) {
          final singer = singers[index];
          return SpeechItem(
            imageUrl: singer.imageUrl,
            title: singer.name,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => SongListPage(
                    audioHandler: widget.audioHandler,
                    collectionTitle: singer.name,
                    type: 2,
                    id: singer.id,
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildThirumuraikalList() {
    return SizedBox(
      height: 150,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16.0),
        itemCount: categories.length,
        itemBuilder: (context, index) {
          final category = categories[index];
          return Padding(
            padding: const EdgeInsets.only(right: 12.0),
            child: ThirumuraiCard(
              imageUrl: category.imageUrl,
              title: category.name,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => SongListPage(
                      audioHandler: widget.audioHandler,
                      type: 3,
                      id: category.id,
                      collectionTitle: category.name,
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}