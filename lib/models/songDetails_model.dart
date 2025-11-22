import 'dart:convert';
import 'package:shivathuli/models/audio_model.dart';
import 'package:shivathuli/models/category_model.dart';
import 'package:shivathuli/models/group_model.dart';

class SongDetails {
  final String songId;
  final String title;
  final int categoryId;
  final int groupId;
  final String lyrics;
  final String? description;
  final String image;
  final String coverImage;
  final String? previousSongId;
  final String? nextSongId;
  final String categoryName;
  final String groupName;
  final String imageUrl;
  final String coverImageUrl;
  final List<Audio> audios;
  final Category category;
  final Group group;

  SongDetails({
    required this.songId,
    required this.title,
    required this.categoryId,
    required this.groupId,
    required this.lyrics,
    this.description,
    required this.image,
    required this.coverImage,
    this.previousSongId,
    this.nextSongId,
    required this.categoryName,
    required this.groupName,
    required this.imageUrl,
    required this.coverImageUrl,
    required this.audios,
    required this.category,
    required this.group,
  });

  // Helper method to parse a raw JSON string
  factory SongDetails.fromRawJson(String str) =>
      SongDetails.fromJson(json.decode(str));

  // Factory constructor to create an instance from a JSON map
  factory SongDetails.fromJson(Map<String, dynamic> json) {
    return SongDetails(
      songId: json["song_id"]?.toString() ?? '',
      title: json["title"] ?? '',
      categoryId: json["category_id"] ?? 0,
      groupId: json["group_id"] ?? 0,
      lyrics: json["lyrics"] ?? '',
      description: json["description"],
      image: json["image"] ?? '',
      coverImage: json["cover_image"] ?? '',
      previousSongId: json["previous_song_id"]?.toString(),
      nextSongId: json["next_song_id"]?.toString(),
      categoryName: json["category_name"] ?? '',
      groupName: json["group_name"] ?? '',
      imageUrl: json["image_url"] ?? '',
      coverImageUrl: json["cover_image_url"] ?? '',
      audios: json["audios"] == null
          ? []
          : List<Audio>.from(json["audios"].map((x) => Audio.fromJson(x))),
      category: Category.fromJson(json["category"] ?? {}),
      group: Group.fromJson(json["group"] ?? {}),
    );
  }
}