class Singer {
  final int id;
  final String name;
  final String imageUrl; // Use a descriptive name for the full URL

  Singer({required this.id, required this.name, required this.imageUrl});

  factory Singer.fromJson(Map<String, dynamic> json) {
  
    return Singer(
      id: json['id'] ?? 0,
      name: json['name'] ?? 'Unknown Artist',
      imageUrl: json['image'] ?? '',
    );
  }
}