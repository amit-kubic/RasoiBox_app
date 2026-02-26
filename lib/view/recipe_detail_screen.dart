import 'package:flutter/material.dart';
import 'package:recipe/view/dashborad_screen.dart';
import 'package:recipe/view/widgets/rating_stars.dart';
import '../model/recipe_model.dart';

class RecipeDetailScreen extends StatefulWidget {
  final Recipe recipe;

  const RecipeDetailScreen({super.key, required this.recipe});

  @override
  State<RecipeDetailScreen> createState() => _RecipeDetailScreenState();
}

class _RecipeDetailScreenState extends State<RecipeDetailScreen> {
  @override
  Widget build(BuildContext context) {
    final recipe = widget.recipe;

    return Scaffold(
      appBar: AppBar(
        title: Text(recipe.title),
        actions: [
          IconButton(
            icon: Icon(
              recipe.isFavorite ? Icons.favorite : Icons.favorite_border,
              color: Colors.red,
            ),
            onPressed: () {
              setState(() {
                recipe.isFavorite = !recipe.isFavorite;
              });
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            // Recipe Image
            recipe.images.isNotEmpty
                ? Image.network(
                    recipe.images.first,
                    height: 250,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  )
                : Container(
                    height: 250,
                    color: Colors.grey[300],
                    child: const Center(child: Text("No Image")),
                  ),

            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  // Title and rating
                  Text(recipe.title,
                      style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  RatingStars(rating: recipe.rating),
                  const SizedBox(height: 12),

                  // Horizontal Row with icons for time, difficulty, servings, cuisine
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.timer, size: 20, color: Colors.orange),
                          const SizedBox(width: 4),
                          Text("${recipe.prepTimeMinutes + recipe.cookTimeMinutes} min"),
                        ],
                      ),
                      Row(
                        children: [
                          const Icon(Icons.bar_chart, size: 20, color: Colors.orange),
                          const SizedBox(width: 4),
                          Text(recipe.difficulty),
                        ],
                      ),
                      Row(
                        children: [
                          const Icon(Icons.restaurant, size: 20, color: Colors.orange),
                          const SizedBox(width: 4),
                          Text("${recipe.servings}"),
                        ],
                      ),
                      Row(
                        children: [
                          const Icon(Icons.public, size: 20, color: Colors.orange),
                          const SizedBox(width: 4),
                          Text(recipe.cuisine),
                        ],
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  // Ingredients
                  Text("Ingredients:",
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 18)),
                  const SizedBox(height: 6),
                  ...recipe.ingredients.map((i) => Text("• $i")),

                  const SizedBox(height: 16),

                  // Instructions
                  Text("Instructions:",
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 18)),
                  const SizedBox(height: 6),
                  ...recipe.instructions
                      .asMap()
                      .entries
                      .map((e) => Text("${e.key + 1}. ${e.value}")),

                  const SizedBox(height: 16),

                  // Tags
                  Wrap(
                    spacing: 8,
                    children: recipe.tags
                        .map((t) => Chip(
                              label: Text(t),
                              backgroundColor: Colors.orange.shade100,
                            ))
                        .toList(),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}