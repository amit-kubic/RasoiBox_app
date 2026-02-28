class Recipe {
  final int id;
  final String title;
  final List<String> images;
  final double rating;
  final List<String> mealType;
  final List<String> ingredients;
  final List<String> instructions;
  final int prepTimeMinutes;
  final int cookTimeMinutes;
  final int servings;
  final String difficulty;
  final String cuisine;
  final int caloriesPerServing;
  final List<String> tags;
  bool isFavorite;

  Recipe({
    required this.id,
    required this.title,
    required this.images,
    required this.rating,
    required this.mealType,
    required this.ingredients,
    required this.instructions,
    required this.prepTimeMinutes,
    required this.cookTimeMinutes,
    required this.servings,
    required this.difficulty,
    required this.cuisine,
    required this.caloriesPerServing,
    required this.tags,
    this.isFavorite = false,
  });

  factory Recipe.fromJson(Map<String, dynamic> json) {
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
      ingredients: List<String>.from(json['ingredients'] ?? []),
      instructions: List<String>.from(json['instructions'] ?? []),
      prepTimeMinutes: json['prepTimeMinutes'] ?? 0,
      cookTimeMinutes: json['cookTimeMinutes'] ?? 0,
      servings: json['servings'] ?? 0,
      difficulty: json['difficulty'] ?? "",
      cuisine: json['cuisine'] ?? "",
      caloriesPerServing: json['caloriesPerServing'] ?? 0,
      tags: List<String>.from(json['tags'] ?? []),
    );
  }

  // ✅ Convert Recipe object back to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': title,
      'images': images,
      'rating': rating,
      'mealType': mealType,
      'ingredients': ingredients,
      'instructions': instructions,
      'prepTimeMinutes': prepTimeMinutes,
      'cookTimeMinutes': cookTimeMinutes,
      'servings': servings,
      'difficulty': difficulty,
      'cuisine': cuisine,
      'caloriesPerServing': caloriesPerServing,
      'tags': tags,
      'isFavorite': isFavorite,
    };
  }
}
