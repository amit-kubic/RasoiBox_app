class Recipe {
  final int id;
  final String title;
  final List<String> images; // <-- LIST
  final double rating;
  final List<String> mealType;

  Recipe({
    required this.id,
    required this.title,
    required this.images,
    required this.rating,
    required this.mealType,
  });

  factory Recipe.fromJson(Map<String, dynamic> json) {
    // Support both single image and list of images
    List<String> imageList = [];
    if (json['images'] != null) {
      imageList = List<String>.from(json['images']);
    } else if (json['image'] != null) {
      imageList = [json['image']];
    }

    return Recipe(
      id: json['id'],
      title: json['name'] ?? "",
      images: imageList,
      rating: (json['rating'] as num).toDouble(),
      mealType: List<String>.from(json['mealType'] ?? []),
    );
  }
}
