import 'dart:io';
import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import 'package:recipe/view/widgets/rating_stars.dart';
import 'add_recipe_screen.dart';
import '../model/recipe_model.dart';

class RecipeDetailScreen extends StatefulWidget {
  final Recipe recipe;

  const RecipeDetailScreen({super.key, required this.recipe});

  @override
  State<RecipeDetailScreen> createState() => _RecipeDetailScreenState();
}

class _RecipeDetailScreenState extends State<RecipeDetailScreen> {
  late Recipe recipe;
  void shareRecipe() {
    final recipe = widget.recipe;

    final String apkLink = "https://Rasoibox.com/app.apk";

    final String message =
        '''
🍽 Recipe: ${recipe.title}

⭐ Rating: ${recipe.rating}
🔥 Difficulty: ${recipe.difficulty}
🥘 Meal Type: ${recipe.mealType.join(", ")}

📝 Ingredients:
${recipe.ingredients.join("\n")}

👨‍🍳 Instructions:
${recipe.instructions.join("\n")}

📲 Download App Here:
$apkLink
''';

    Share.share(message);
  }

  @override
  void initState() {
    super.initState();
    recipe = widget.recipe;
  }

  void openEdit() async {
    final updatedRecipe = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AddRecipeScreen(recipe: recipe, onRecipeAdded: (r) {}),
      ),
    );

    if (updatedRecipe is Recipe) {
      setState(() {
        recipe = updatedRecipe;
      });
      // ignore: use_build_context_synchronously
      Navigator.pop(context, updatedRecipe);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(recipe.title),
        actions: [
          // SHARE BUTTON
          IconButton(icon: const Icon(Icons.share), onPressed: shareRecipe),

          // FAVORITE BUTTON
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
            // IMAGE (Network + File support)
            recipe.images.isNotEmpty
                ? recipe.images.first.startsWith("http")
                      ? Image.network(
                          recipe.images.first,
                          height: 250,
                          width: double.infinity,
                          fit: BoxFit.cover,
                        )
                      : Image.file(
                          File(recipe.images.first),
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
                  // TITLE + RATING + EDIT + DELETE
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Row(
                          children: [
                            RatingStars(rating: recipe.rating),
                            const SizedBox(width: 8),
                            IconButton(
                              icon: const Icon(Icons.edit, color: Colors.blue),
                              onPressed: openEdit,
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () {
                          showDialog(
                            context: context,
                            builder: (_) => AlertDialog(
                              title: const Text("Delete Recipe"),
                              content: const Text(
                                "Are you sure you want to delete this recipe?",
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(context),
                                  child: const Text("Cancel"),
                                ),
                                TextButton(
                                  onPressed: () {
                                    Navigator.pop(context);
                                    Navigator.pop(context, "delete");
                                  },
                                  child: const Text(
                                    "Delete",
                                    style: TextStyle(color: Colors.red),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  // INFO ROW
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.timer,
                            size: 20,
                            color: Colors.orange,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            "${recipe.prepTimeMinutes + recipe.cookTimeMinutes} min",
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          const Icon(
                            Icons.bar_chart,
                            size: 20,
                            color: Colors.orange,
                          ),
                          const SizedBox(width: 4),
                          Text(recipe.difficulty),
                        ],
                      ),
                      Row(
                        children: [
                          const Icon(
                            Icons.restaurant,
                            size: 20,
                            color: Colors.orange,
                          ),
                          const SizedBox(width: 4),
                          Text("${recipe.servings}"),
                        ],
                      ),
                      Row(
                        children: [
                          const Icon(
                            Icons.public,
                            size: 20,
                            color: Colors.orange,
                          ),
                          const SizedBox(width: 4),
                          SizedBox(
                            width: 80,
                            child: Text(
                              recipe.cuisine,
                              overflow: TextOverflow.ellipsis,
                              maxLines: 1,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  // INGREDIENTS
                  const Text(
                    "Ingredients:",
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                  ),
                  const SizedBox(height: 6),
                  ...recipe.ingredients.map((i) => Text("• $i")),

                  const SizedBox(height: 20),

                  // INSTRUCTIONS
                  const Text(
                    "Instructions:",
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                  ),
                  const SizedBox(height: 6),
                  ...recipe.instructions.asMap().entries.map(
                    (e) => Text("${e.key + 1}. ${e.value}"),
                  ),

                  const SizedBox(height: 20),

                  // TAGS
                  Wrap(
                    spacing: 8,
                    children: recipe.tags
                        .map(
                          (t) => Chip(
                            label: Text(t),
                            backgroundColor: Colors.orange.shade100,
                          ),
                        )
                        .toList(),
                  ),

                  const SizedBox(height: 40), // extra bottom padding
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
