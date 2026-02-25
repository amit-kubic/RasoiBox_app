import 'dart:developer';

import 'package:flutter/material.dart';
import '../controller/recipe_controller.dart';
import '../model/recipe_model.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  _DashboardScreenState createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final RecipeController controller = RecipeController();
  List<Recipe> recipes = [];
  bool isLoading = true;

  // Meal time filter options
  final List<String> mealTimes = [
    "All",
    "Breakfast",
    "Lunch",
    "Dinner",
    "Snack",
  ];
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

  List<Recipe> get filteredRecipes {
    if (selectedMealTime == "All") return recipes;
    return recipes
        .where(
          (r) => r.mealType
              .map((e) => e.toLowerCase())
              .contains(selectedMealTime.toLowerCase()),
        )
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("WISH DISH"),
        actions: [
          IconButton(
            icon: Icon(Icons.search),
            onPressed: () {
              // TODO: implement search functionality
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Meal time filter options
          Container(
            height: 50,
            padding: EdgeInsets.symmetric(vertical: 8),
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: mealTimes.length,
              itemBuilder: (context, index) {
                String meal = mealTimes[index];
                bool isSelected = meal == selectedMealTime;
                return Padding(
                  padding: EdgeInsets.symmetric(horizontal: 8),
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
                ? Center(child: CircularProgressIndicator())
                : filteredRecipes.isEmpty
                ? Center(child: Text("No recipes found"))
                : ListView.builder(
                    itemCount: filteredRecipes.length,
                    itemBuilder: (context, index) {
                      final recipe = filteredRecipes[index];
                      // log("${recipe.id}");
                      // log("${recipe.images}");

                      // log("${recipe.title}");

                      // log("${recipe.rating}");

                      return Card(
                        margin: EdgeInsets.all(8),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            recipe.images.isNotEmpty
                                ? Image.network(
                                    recipe.images.first,
                                    height: 200,
                                    width: double.infinity,
                                    fit: BoxFit.cover,
                                    errorBuilder: (context, error, stackTrace) {
                                      print("Image error: $error");
                                      return Container(
                                        height: 200,
                                        color: Colors.red,
                                        child: Center(
                                          child: Text("Image Failed"),
                                        ),
                                      );
                                    },
                                  )
                                : Container(
                                    height: 200,
                                    color: Colors.grey[300],
                                    child: Center(child: Text("No Image")),
                                  ),
                            Padding(
                              padding: EdgeInsets.all(8),
                              child: Text(
                                recipe.title,
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            Padding(
                              padding: EdgeInsets.symmetric(horizontal: 8),
                              child: Text("Rating: ${recipe.rating}"),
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
        onPressed: () {
          // TODO: Navigate to Add Dish screen
        },
        child: Icon(Icons.add),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 0,
        onTap: (index) {
          // Handle home / other navigation
        },
        items: [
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
