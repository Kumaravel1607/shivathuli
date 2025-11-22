import 'package:flutter/material.dart';
import 'package:shivathuli/models/category_model.dart';
import 'package:shivathuli/models/group_model.dart';
import 'package:shivathuli/services/api_service.dart';
import 'package:shivathuli/services/my_audio_handler.dart';
import 'package:shivathuli/views/song_list_page.dart';

class SideMenuDrawer extends StatefulWidget {
  final MyAudioHandler audioHandler;

  const SideMenuDrawer({
    super.key,
    required this.audioHandler,
  });

  @override
  State<SideMenuDrawer> createState() => _SideMenuDrawerState();
}

class _SideMenuDrawerState extends State<SideMenuDrawer> {
  final ApiService apiService = ApiService();
  List<Group> _groups = [];
  List<Category> _categories = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  Future<void> _fetchData() async {
    try {
      // Fetch both groups and categories in parallel
      final results = await Future.wait([
        apiService.fetchGroups(),
        apiService.fetchCategories(),
      ]);

      if (mounted) {
        setState(() {
          _groups = results[0] as List<Group>;
          _categories = results[1] as List<Category>;
          _isLoading = false;
        });
      }
    } catch (e) {
      print("Error fetching side menu data: $e");
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

@override
  Widget build(BuildContext context) {
    const Color primaryColor = Color(0xFFF47C20);
    return Drawer(
      child: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: EdgeInsets.zero,
              children: [
                // ✅ REPLACED DrawerHeader with a Container for custom height
                Container(
                  height: 120.0, // <-- ✅ SET YOUR DESIRED HEIGHT HERE
                  padding: const EdgeInsets.fromLTRB(16.0, 0, 16.0, 8.0), // Add some padding
                  decoration: const BoxDecoration(
                    color: primaryColor,
                  ),
                  // Align the text to the bottom-left corner
                  child: const Align(
                    alignment: Alignment.bottomLeft,
                    child: Text(
                      'Shivathuli Music',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                // The rest of your code remains exactly the same
                ..._groups.map((group) {
                  return ExpansionTile(
                    title: Text(group.name),
                    leading: const Icon(Icons.music_note),
                    children: _categories.map((category) {
                      return ListTile(
                        title: Padding(
                          padding: const EdgeInsets.only(left: 16.0),
                          child: Text(category.name),
                        ),
                        onTap: () {
                          // Close the drawer first
                          Navigator.pop(context);

                          // Then navigate to the song list page for that category
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => SongListPage(
                                audioHandler: widget.audioHandler,
                                type: 3, // Type 3 is for Categories
                                id: category.id,
                                collectionTitle: category.name,
                              ),
                            ),
                          );
                        },
                      );
                    }).toList(),
                  );
                }).toList(),
              ],
            ),
    );
  }}