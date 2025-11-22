class Event {
  final int id;
  final String title;
  final String description;
  final String imageUrl;
  final DateTime startDate;

  Event({
    required this.id,
    required this.title,
    required this.description,
    required this.imageUrl,
    required this.startDate,
  });

  factory Event.fromJson(Map<String, dynamic> json) {
    return Event(
      id: json['id'],
      title: json['title'] ?? 'No Title', // Added null safety
      description: json['description'] ?? '', // Added null safety
      
      // ✅ CORRECTED LINE: Use the 'image_url' key which contains the full URL.
      imageUrl: json['image_url'] ?? '', 

      startDate: DateTime.parse(json['start_date']),
    );
  }
}