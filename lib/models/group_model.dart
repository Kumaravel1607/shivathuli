// lib/models/group_model.dart

class Group {
  final int id;
  final String name;
  final String imageUrl; 
  final String? slug;
  final int? songCount;
  final String? description;
  final int? order;
  final int? isAvailable;
  final int? isAudioAvailability;
  final int? status;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  Group({
    required this.id,
    required this.name,
    required this.imageUrl,
    this.slug,
    this.songCount,
    this.description,
    this.order,
    this.isAvailable,
    this.isAudioAvailability,
    this.status,
    this.createdAt,
    this.updatedAt,
  });

  factory Group.fromJson(Map<String, dynamic> json) {
 
    return Group(
      id: json["id"] ?? 0,
      name: json["name"] ?? 'Unnamed Group',
      imageUrl: json["image"] ?? '', 
      slug: json["slug"],
      songCount: json["song_count"],
      description: json["description"],
      order: json["order"],
      isAvailable: json["is_available"],
      isAudioAvailability: json["is_audio_availability"],
      status: json["status"],
      createdAt: json["created_at"] == null ? null : DateTime.tryParse(json["created_at"]),
      updatedAt: json["updated_at"] == null ? null : DateTime.tryParse(json["updated_at"]),
    );
  }
}