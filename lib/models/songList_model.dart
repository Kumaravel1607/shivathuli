
import 'package:shivathuli/models/audio_model.dart';
import 'package:shivathuli/models/category_model.dart';
import 'package:shivathuli/models/group_model.dart';

class SongList {
  final String songId;
  final String title;
  final int categoryId;
  final int groupId;
  final String? description;
  final String? image;
  final String? coverImage;
  final String categoryName;
  final String groupName;
  final String imageUrl;
  final String coverImageUrl;
  final Category category;
  final Group group;
  final String? lyrics;
  final List<Audio> audios; 
  final String? previousSongId;
  final String? nextSongId;

 SongList({
    required this.songId,
    required this.title,
    required this.categoryId,
    required this.groupId,
    this.description,
    this.image,
    this.coverImage,
    required this.categoryName,
    required this.groupName,
    required this.imageUrl,
    required this.coverImageUrl,
    required this.category,
    required this.group,
    this.lyrics,
    this.audios = const [], 
    this.previousSongId,
    this.nextSongId,
  });

  factory SongList.fromJson(Map<String, dynamic> json) {
    return SongList(
      songId: json["song_id"]?.toString() ?? '',
      title: json["title"] ?? '',
      categoryId: json["category_id"] ?? 0,
      groupId: json["group_id"] ?? 0,
      description: json["description"],
      image: json["image"],
      coverImage: json["cover_image"],
      categoryName: json["category_name"] ?? '',
      groupName: json["group_name"] ?? '',
      imageUrl: json["image_url"] ?? '',
      coverImageUrl: json["cover_image_url"] ?? '',
      category: Category.fromJson(json["category"] ?? {}),
      group: Group.fromJson(json["group"] ?? {}),
      lyrics: json["lyrics"],
      audios: json["audios"] == null
          ? []
          : List<Audio>.from(json["audios"].map((x) => Audio.fromJson(x))),
      previousSongId: json["previous_song_id"]?.toString(),
      nextSongId: json["next_song_id"]?.toString(),
    );
  }
}