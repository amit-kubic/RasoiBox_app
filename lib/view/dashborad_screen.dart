import 'dart:io';
import 'package:flutter/material.dart';
import 'package:recipe/view/widgets/rating_stars.dart';
import '../controller/recipe_controller.dart';
import '../model/recipe_model.dart';
import 'add_recipe_screen.dart';
import 'recipe_detail_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  _DashboardScreenState createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final RecipeController controller = RecipeController();
  List<Recipe> recipes = [];
  bool isLoading = true;
  int bottomNavIndex = 0; // 0 = Home, 1 = Favorites
  String searchQuery = "";

  // Meal time filter options
  final List<String> mealTimes = ["All", "Breakfast", "Lunch", "Dinner", "Snack"];
  String selectedMealTime = "All";

  @override
  void initState() {
    super.initState();
    loadRecipes();
  }

  void loadRecipes() async {
    setState(() => isLoading = true);
    try {
      var data = await controller.fetchRecipes();
      setState(() {
        recipes = data;
        isLoading = false;
      });
    } catch (e) {
      print("Error fetching recipes: $e");
      setState(() => isLoading = false);
    }
  }

  void openAddRecipe() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AddRecipeScreen(
          onRecipeAdded: (newRecipe) {
            setState(() {
              recipes.insert(0, newRecipe);
            });
          },
        ),
      ),
    );
  }

  // Filter recipes based on meal, favorites, and search query
  List<Recipe> get filteredRecipes {
    List<Recipe> list = recipes;

    // Filter by meal type
    if (selectedMealTime != "All") {
      list = list.where((r) =>
          r.mealType.map((e) => e.toLowerCase()).contains(selectedMealTime.toLowerCase())).toList();
    }

    // Filter by favorite tab
    if (bottomNavIndex == 1) {
      list = list.where((r) => r.isFavorite).toList();
    }

    // Filter by search query
    if (searchQuery.isNotEmpty) {
      list = list.where((r) =>
          r.title.toLowerCase().contains(searchQuery.toLowerCase())).toList();
    }

    return list;
  }

  void deleteRecipe(Recipe recipe) {
    setState(() {
      recipes.remove(recipe);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("WISH DISH"),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {
              showSearch(
                context: context,
                delegate: RecipeSearch(recipes, (query) {
                  setState(() {
                    searchQuery = query;
                  });
                }),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Meal time filter
          Container(
            height: 50,
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: mealTimes.length,
              itemBuilder: (context, index) {
                String meal = mealTimes[index];
                bool isSelected = meal == selectedMealTime;
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: ChoiceChip(
                    label: Text(meal),
                    selected: isSelected,
                    onSelected: (_) {
                      setState(() {
                        selectedMealTime = meal;
                      });
                    },
                  ),
                );
              },
            ),
          ),

          // Recipe list
          Expanded(
            child: isLoading
                ? const Center(child: CircularProgressIndicator())
                : filteredRecipes.isEmpty
                    ? const Center(child: Text("No recipes found"))
                    : ListView.builder(
                        itemCount: filteredRecipes.length,
                        itemBuilder: (context, index) {
                          final recipe = filteredRecipes[index];

                          return Card(
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            elevation: 4,
                            margin: const EdgeInsets.all(8),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Stack(
                                  children: [
                                    GestureDetector(
                                      onTap: () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) => RecipeDetailScreen(recipe: recipe),
                                          ),
                                        ).then((_) => setState(() {}));
                                      },
                                      child: ClipRRect(
                                        borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                                        child: recipe.images.isNotEmpty
                                            ? (recipe.images.first.startsWith("http")
                                                ? Image.network(
                                                    recipe.images.first,
                                                    height: 200,
                                                    width: double.infinity,
                                                    fit: BoxFit.cover,
                                                  )
                                                : Image.file(
                                                    File(recipe.images.first),
                                                    height: 200,
                                                    width: double.infinity,
                                                    fit: BoxFit.cover,
                                                  ))
                                            : Container(
                                                height: 200,
                                                color: Colors.grey[300],
                                                child: const Center(child: Text("No Image")),
                                              ),
                                      ),
                                    ),
                                    Positioned(
                                      right: 10,
                                      top: 10,
                                      child: IconButton(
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
                                    ),
                                  ],
                                ),

                                Padding(
                                  padding: const EdgeInsets.all(8.0),
                                  child: Text(
                                    recipe.title,
                                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                                  ),
                                ),

                                Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 8),
                                  child: RatingStars(rating: recipe.rating),
                                ),

                                // Icons row: time, difficulty, servings, cuisine
                                Padding(
                                  padding: const EdgeInsets.all(8.0),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          const Icon(Icons.timer, size: 18, color: Colors.grey),
                                          const SizedBox(width: 4),
                                          Text("${recipe.prepTimeMinutes + recipe.cookTimeMinutes} min"),
                                        ],
                                      ),
                                      const SizedBox(width: 16),
                                      Row(
                                        children: [
                                          const Icon(Icons.bar_chart, size: 18, color: Colors.grey),
                                          const SizedBox(width: 4),
                                          Text(recipe.difficulty),
                                        ],
                                      ),
                                      
                                      const SizedBox(width: 16),
                                      Row(
                                        children: [
                                          const Icon(Icons.public, size: 18, color: Colors.grey),
                                          const SizedBox(width: 4),
                                          Text(recipe.cuisine),
                                        ],
                                      ),
                                      const Spacer(),
                                      IconButton(
                                        icon: const Icon(Icons.delete, color: Colors.grey),
                                        onPressed: () => deleteRecipe(recipe),
                                      ),
                                    ],
                                  ),
                                ),

                                // Tags
                                Padding(
                                  padding: const EdgeInsets.all(8.0),
                                  child: Wrap(
                                    spacing: 6,
                                    children: recipe.tags
                                        .map((t) => Chip(
                                              label: Text(t),
                                              backgroundColor: Colors.orange.shade100,
                                            ))
                                        .toList(),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: openAddRecipe,
        child: const Icon(Icons.add),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: bottomNavIndex,
        onTap: (index) {
          setState(() {
            bottomNavIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: "Home"),
          BottomNavigationBarItem(icon: Icon(Icons.favorite), label: "Favorites"),
        ],
      ),
    );
  }
}

// Search Delegate
class RecipeSearch extends SearchDelegate<String> {
  final List<Recipe> allRecipes;
  final Function(String) onQueryChanged;

  RecipeSearch(this.allRecipes, this.onQueryChanged);

  @override
  List<Widget>? buildActions(BuildContext context) {
    return [
      IconButton(
          icon: const Icon(Icons.clear),
          onPressed: () {
            query = '';
            onQueryChanged(query);
          }),
    ];
  }

  @override
  Widget? buildLeading(BuildContext context) {
    return IconButton(
        icon: const Icon(Icons.arrow_back),
        onPressed: () {
          close(context, '');
        });
  }

  @override
  Widget buildResults(BuildContext context) {
    onQueryChanged(query);
    return const SizedBox.shrink();
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    final suggestions = allRecipes
        .where((r) => r.title.toLowerCase().contains(query.toLowerCase()))
        .toList();

    return ListView.builder(
      itemCount: suggestions.length,
      itemBuilder: (context, index) {
        final recipe = suggestions[index];
        return ListTile(
          title: Text(recipe.title),
          onTap: () {
            close(context, query);
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => RecipeDetailScreen(recipe: recipe)),
            );
          },
        );
      },
    );
  }
}