// ignore_for_file: deprecated_member_use

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:recipe/view/login.dart';
import 'package:recipe/view/recipe_detail_screen.dart';
import 'package:recipe/view/widgets/rating_stars.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../controller/recipe_controller.dart';
import '../model/recipe_model.dart';
import 'add_recipe_screen.dart' as addScreen;
import '../view/recipe_detail_screen.dart' as detailScreen;

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  // ignore: library_private_types_in_public_api
  _DashboardScreenState createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final RecipeController controller = RecipeController();
  List<Recipe> recipes = [];
  bool isLoading = true;
  int bottomNavIndex = 0; // 0 = Home, 1 = Favorites
  String searchQuery = "";
  String selectedSort = "None"; // Sorting option
  String selectedTag = "All"; // Tag filter

  // Meal time filter options
  final List<String> mealTimes = [
    "All",
    "Breakfast",
    "Lunch",
    "Dinner",
    "Snack",
  ];
  String selectedMealTime = "All";
  int totalItems = 0;
  int currentPage = 1;
  final int itemsPerPage = 10;

  // Sorting options
  final List<String> sortOptions = ["None", "Rating Asc", "Rating Desc"];

  @override
  void initState() {
    super.initState();
    loadRecipes();
  }

  void loadRecipes() async {
    setState(() => isLoading = true);

    try {
      final data = await controller.fetchRecipes(page: currentPage, limit: 10);

      setState(() {
        recipes = data["recipes"];
        totalItems = data["total"]; // create this variable
        isLoading = false;
      });
    } catch (e) {
      setState(() => isLoading = false);
    }
  }

  // Open Add Recipe screen
  void openAddRecipe() async {
    final newRecipe = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            addScreen.AddRecipeScreen(onRecipeAdded: (recipe) {}),
      ),
    );

    if (newRecipe != null && newRecipe is Recipe) {
      setState(() {
        recipes.insert(0, newRecipe);
      });
    }
  }

  // Open Edit Recipe screen
  void openEditRecipe(Recipe recipe) async {
    final updatedRecipe = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) =>
            addScreen.AddRecipeScreen(recipe: recipe, onRecipeAdded: (r) {}),
      ),
    );

    if (updatedRecipe is Recipe) {
      setState(() {
        int index = recipes.indexWhere((r) => r.id == updatedRecipe.id);
        if (index != -1) {
          recipes[index] = updatedRecipe;
        }
      });
    }
  }

  // Filter recipes
  List<Recipe> get filteredRecipes {
    var list = recipes;

    if (selectedMealTime != "All") {
      list = list
          .where(
            (r) => r.mealType
                .map((e) => e.toLowerCase())
                .contains(selectedMealTime.toLowerCase()),
          )
          .toList();
    }

    if (bottomNavIndex == 1) {
      list = list.where((r) => r.isFavorite).toList();
    }

    if (searchQuery.isNotEmpty) {
      list = list
          .where(
            (r) => r.title.toLowerCase().contains(searchQuery.toLowerCase()),
          )
          .toList();
    }

    if (selectedSort == "Rating Asc") {
      list.sort((a, b) => a.rating.compareTo(b.rating));
    } else if (selectedSort == "Rating Desc") {
      list.sort((a, b) => b.rating.compareTo(a.rating));
    }

    return list;
  }

  int get totalPages => (totalItems / 10).ceil();

  void deleteRecipe(Recipe recipe) async {
    try {
      await controller.deleteRecipe(recipe);

      setState(() {
        recipes.removeWhere((r) => r.id == recipe.id);
      });
    } catch (e) {
      print("Error deleting recipe: $e");
    }
  }

  void updateRecipeInList(Recipe updatedRecipe) {
    int index = recipes.indexWhere((r) => r.id == updatedRecipe.id);
    if (index != -1) {
      setState(() {
        recipes[index] = updatedRecipe;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Rasoi Box"),

        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {
              showSearch(
                context: context,
                delegate: RecipeSearch(recipes, (query) {
                  setState(() {
                    searchQuery = query;
                    currentPage = 1;
                  });
                }),
              );
            },
          ),
          PopupMenuButton<String>(
            onSelected: (value) {
              setState(() {
                selectedSort = value;

                if (value == "Rating Asc") {
                  recipes.sort((a, b) => a.rating.compareTo(b.rating));
                } else if (value == "Rating Desc") {
                  recipes.sort((a, b) => b.rating.compareTo(a.rating));
                }
              });
            },
            icon: const Icon(Icons.sort),
            itemBuilder: (_) => sortOptions
                .map((e) => PopupMenuItem(value: e, child: Text(e)))
                .toList(),
          ),
          IconButton(
            icon: Icon(Icons.logout),
            onPressed: () async {
              final prefs = await SharedPreferences.getInstance();
              await prefs.remove("token");

              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => LoginScreen()),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Meal filter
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
                        currentPage = 1;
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
                    itemCount: filteredRecipes.length + 1, // +1 for pagination
                    itemBuilder: (context, index) {
                      if (index < filteredRecipes.length) {
                        final recipe = filteredRecipes[index];
                        return Card(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          elevation: 4,
                          margin: const EdgeInsets.all(8),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Stack(
                                children: [
                                  GestureDetector(
                                    onTap: () async {
                                      final result = await Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) =>
                                              detailScreen.RecipeDetailScreen(
                                                recipe: recipe,
                                              ),
                                        ),
                                      );

                                      if (result == "delete") {
                                        await controller.deleteRecipe(recipe);

                                        setState(() {
                                          recipes.removeWhere(
                                            (r) => r.id == recipe.id,
                                          );
                                        });
                                      } else if (result is Recipe) {
                                        updateRecipeInList(result);
                                      }
                                    },
                                    child: ClipRRect(
                                      borderRadius: const BorderRadius.vertical(
                                        top: Radius.circular(12),
                                      ),
                                      child: recipe.images.isNotEmpty
                                          ? (recipe.images.first.startsWith(
                                                  "http",
                                                )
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
                                              child: const Center(
                                                child: Text("No Image"),
                                              ),
                                            ),
                                    ),
                                  ),
                                  Positioned(
                                    top: 8,
                                    right: 8,
                                    child: Container(
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        shape: BoxShape.circle,
                                        boxShadow: [
                                          BoxShadow(
                                            color: Colors.black26,
                                            blurRadius: 4,
                                          ),
                                        ],
                                      ),
                                      child: IconButton(
                                        icon: Icon(
                                          recipe.isFavorite
                                              ? Icons.favorite
                                              : Icons.favorite_border,
                                          color: Colors.red,
                                          size: 20,
                                        ),
                                        onPressed: () {
                                          setState(() {
                                            recipe.isFavorite =
                                                !recipe.isFavorite;
                                          });
                                        },
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      recipe.title,
                                      style: const TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Row(
                                          children: [
                                            const Icon(
                                              Icons.timer,
                                              size: 18,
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
                                              size: 18,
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
                                              size: 18,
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
                                              size: 18,
                                              color: Colors.orange,
                                            ),
                                            const SizedBox(width: 4),
                                            SizedBox(
                                              width: 60,
                                              child: Text(
                                                recipe.cuisine,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                ),
                                child: RatingStars(rating: recipe.rating),
                              ),
                            ],
                          ),
                        );
                      } else {
                        // ✅ Pagination buttons as last item
                        // Pagination buttons as last item
                        return Padding(
                          padding: const EdgeInsets.fromLTRB(0, 10, 0, 80),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              // Previous button
                              IconButton(
                                onPressed: currentPage > 1
                                    ? () {
                                        setState(() {
                                          currentPage--;
                                        });
                                        loadRecipes();
                                      }
                                    : null,
                                icon: const Icon(Icons.arrow_back_ios),
                                color: currentPage > 1
                                    ? Colors.orange
                                    : Colors.grey,
                              ),

                              // Page numbers
                              ...List.generate(
                                totalPages,
                                (i) => GestureDetector(
                                  onTap: () {
                                    setState(() {
                                      currentPage = i + 1;
                                    });
                                    loadRecipes();
                                  },
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 250),
                                    margin: const EdgeInsets.symmetric(
                                      horizontal: 4,
                                    ),
                                    height: 35,
                                    width: 35,
                                    decoration: BoxDecoration(
                                      color: currentPage == i + 1
                                          ? Colors.orange
                                          : Colors.white,
                                      borderRadius: BorderRadius.circular(8),
                                      boxShadow: currentPage == i + 1
                                          ? [
                                              BoxShadow(
                                                color: Colors.orange
                                                    .withOpacity(0.5),
                                                blurRadius: 6,
                                                offset: const Offset(0, 3),
                                              ),
                                            ]
                                          : [
                                              BoxShadow(
                                                // ignore: duplicate_ignore
                                                color: Colors.grey.withOpacity(
                                                  0.2,
                                                ),
                                                blurRadius: 2,
                                                offset: const Offset(0, 2),
                                              ),
                                            ],
                                      border: Border.all(
                                        color: currentPage == i + 1
                                            ? Colors.orange
                                            : Colors.grey,
                                      ),
                                    ),
                                    alignment: Alignment.center,
                                    child: Text(
                                      "${i + 1}",
                                      style: TextStyle(
                                        color: currentPage == i + 1
                                            ? Colors.white
                                            : Colors.black,
                                        fontWeight: currentPage == i + 1
                                            ? FontWeight.bold
                                            : FontWeight.normal,
                                      ),
                                    ),
                                  ),
                                ),
                              ),

                              // Next button
                              IconButton(
                                onPressed: currentPage < totalPages
                                    ? () {
                                        setState(() {
                                          currentPage++;
                                        });
                                        loadRecipes();
                                      }
                                    : null,
                                icon: const Icon(Icons.arrow_forward_ios),
                                color: currentPage < totalPages
                                    ? Colors.orange
                                    : Colors.grey,
                              ),
                            ],
                          ),
                        );
                      }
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
            currentPage = 1;
          });
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: "Home"),
          BottomNavigationBarItem(
            icon: Icon(Icons.favorite),
            label: "Favorites",
          ),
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
        },
      ),
    ];
  }

  @override
  Widget? buildLeading(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.arrow_back),
      onPressed: () {
        close(context, '');
      },
    );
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
              MaterialPageRoute(
                builder: (_) => RecipeDetailScreen(recipe: recipe),
              ),
            );
          },
        );
      },
    );
  }
}
