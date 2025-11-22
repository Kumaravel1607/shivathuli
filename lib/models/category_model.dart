class Category {
  final int id;
  final String name;
  final String imageUrl; // We will always construct a full URL

  // --- All other fields are now nullable (optional) ---
  final String? slug;
  final int? songCount;
  final String? description;
  final int? order;
  final int? isAvailable;
  final int? status;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  Category({
    required this.id,
    required this.name,
    required this.imageUrl, // This is now required
    // Nullable fields
    this.slug,
    this.songCount,
    this.description,
    this.order,
    this.isAvailable,
    this.status,
    this.createdAt,
    this.updatedAt,
  });

  factory Category.fromJson(Map<String, dynamic> json) {
   
 

    return Category(
      id: json["id"] ?? 0,
      name: json["name"] ?? 'Unnamed Category',
      imageUrl: json["image"] ?? '',
      // Safely parse nullable fields
      slug: json["slug"],
      songCount: json["song_count"],
      description: json["description"],
      order: json["order"],
      isAvailable: json["is_available"],
      status: json["status"],
      createdAt: json["created_at"] == null ? null : DateTime.tryParse(json["created_at"]),
      updatedAt: json["updated_at"] == null ? null : DateTime.tryParse(json["updated_at"]),
    );
  }
}