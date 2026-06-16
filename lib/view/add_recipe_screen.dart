import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../controller/recipe_controller.dart';
import '../model/recipe_model.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;

class AddRecipeScreen extends StatefulWidget {
  final Function(Recipe) onRecipeAdded;
  final Recipe? recipe; // null = add mode, not null = edit mode

  const AddRecipeScreen({super.key, required this.onRecipeAdded, this.recipe});

  @override
  State<AddRecipeScreen> createState() => _AddRecipeScreenState();
}

class _AddRecipeScreenState extends State<AddRecipeScreen> {
  final RecipeController controller = RecipeController();
  final _formKey = GlobalKey<FormState>();

  final TextEditingController titleController = TextEditingController();
  final TextEditingController ingredientsController = TextEditingController();
  final TextEditingController instructionsController = TextEditingController();
  final TextEditingController prepTimeController = TextEditingController();
  final TextEditingController cookTimeController = TextEditingController();
  final TextEditingController cuisineController = TextEditingController();
  final TextEditingController caloriesController = TextEditingController();
  final TextEditingController ratingController = TextEditingController();

  File? pickedImage;

  String selectedDifficulty = "Easy";
  String selectedMealType = "Breakfast";
  String selectedServing = "1-2";

  final List<String> difficultyList = ["Easy", "Medium", "Hard"];
  final List<String> mealTypeList = ["Breakfast", "Lunch", "Dinner", "Snack"];
  final List<String> servingList = ["1-2", "5-10", "10+"];

  @override
  void initState() {
    super.initState();

    // If editing, prefill data
    if (widget.recipe != null) {
      final r = widget.recipe!;

      titleController.text = r.title;
      ratingController.text = r.rating.toString();
      prepTimeController.text = r.prepTimeMinutes.toString();
      cookTimeController.text = r.cookTimeMinutes.toString();
      cuisineController.text = r.cuisine;
      caloriesController.text = r.caloriesPerServing.toString();
      ingredientsController.text = r.ingredients.join("\n");
      instructionsController.text = r.instructions.join("\n");

      selectedDifficulty = r.difficulty;
      selectedMealType = r.mealType.isNotEmpty
          ? r.mealType.first
          : selectedMealType;

      if (r.servings <= 2) {
        selectedServing = "1-2";
      } else if (r.servings <= 10) {
        selectedServing = "5-10";
      } else {
        selectedServing = "10+";
      }

      if (r.images.isNotEmpty) {
        File imageFile = File(r.images.first);
        if (imageFile.existsSync()) {
          pickedImage = imageFile;
        }
      }
    }
  }

  Future<void> pickImage() async {
    final picked = await ImagePicker().pickImage(source: ImageSource.gallery);

    if (picked == null) return;

    final appDir = await getApplicationDocumentsDirectory();
    final fileName = path.basename(picked.path);

    final savedImage = await File(picked.path).copy('${appDir.path}/$fileName');

    setState(() {
      pickedImage = savedImage;
    });
  }

  int getServingNumber() {
    switch (selectedServing) {
      case "1-2":
        return 2;
      case "5-10":
        return 8;
      case "10+":
        return 12;
      default:
        return 1;
    }
  }

  void submit() {
    if (_formKey.currentState!.validate()) {
      final ingredients = ingredientsController.text
          .split("\n")
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList();

      final instructions = instructionsController.text
          .split("\n")
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList();

      Recipe newRecipe = Recipe(
        id:
            widget.recipe?.id ??
            DateTime.now().millisecondsSinceEpoch, // keep id if editing
        title: titleController.text,
        images: pickedImage != null ? [pickedImage!.path] : [],
        rating: double.tryParse(ratingController.text) ?? 0,
        mealType: [selectedMealType],
        ingredients: ingredients,
        instructions: instructions,
        prepTimeMinutes: int.tryParse(prepTimeController.text) ?? 0,
        cookTimeMinutes: int.tryParse(cookTimeController.text) ?? 0,
        servings: getServingNumber(),
        difficulty: selectedDifficulty,
        cuisine: cuisineController.text,
        caloriesPerServing: int.tryParse(caloriesController.text) ?? 0,
        tags: widget.recipe?.tags ?? [],
        isFavorite: widget.recipe?.isFavorite ?? false,
      );

      widget.onRecipeAdded(newRecipe);
      Navigator.pop(context, newRecipe);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.recipe != null ? "Edit Recipe" : "Add Recipe"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              "Cancel",
              style: TextStyle(color: Color.fromARGB(255, 241, 87, 87)),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              // IMAGE
              GestureDetector(
                onTap: pickImage,
                child: pickedImage != null && pickedImage!.existsSync()
                    ? Image.file(
                        pickedImage!,
                        height: 200,
                        width: double.infinity,
                        fit: BoxFit.cover,
                      )
                    : Container(
                        height: 200,
                        color: Colors.grey[300],
                        child: const Center(child: Text("Tap to select image")),
                      ),
              ),

              const SizedBox(height: 15),

              // TITLE
              TextFormField(
                controller: titleController,
                decoration: const InputDecoration(labelText: "Recipe Name"),
                validator: (val) =>
                    val == null || val.isEmpty ? "Required" : null,
              ),

              const SizedBox(height: 15),

              // RATING
              TextFormField(
                controller: ratingController,
                decoration: const InputDecoration(labelText: "Rating (0 - 5)"),
                keyboardType: TextInputType.number,
              ),

              const SizedBox(height: 15),

              // DIFFICULTY
              DropdownButtonFormField<String>(
                // ignore: deprecated_member_use
                value: selectedDifficulty,
                decoration: const InputDecoration(labelText: "Difficulty"),
                items: difficultyList
                    .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                    .toList(),
                onChanged: (val) {
                  setState(() {
                    selectedDifficulty = val!;
                  });
                },
              ),

              const SizedBox(height: 15),

              // MEAL TYPE
              DropdownButtonFormField<String>(
                // ignore: deprecated_member_use
                value: selectedMealType,
                decoration: const InputDecoration(labelText: "Meal Type"),
                items: mealTypeList
                    .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                    .toList(),
                onChanged: (val) {
                  setState(() {
                    selectedMealType = val!;
                  });
                },
              ),

              const SizedBox(height: 15),

              // SERVINGS
              DropdownButtonFormField<String>(
                // ignore: deprecated_member_use
                value: selectedServing,
                decoration: const InputDecoration(labelText: "Servings"),
                items: servingList
                    .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                    .toList(),
                onChanged: (val) {
                  setState(() {
                    selectedServing = val!;
                  });
                },
              ),

              const SizedBox(height: 15),

              // INGREDIENTS
              TextFormField(
                controller: ingredientsController,
                decoration: const InputDecoration(
                  labelText: "Ingredients (one per line)",
                ),
                minLines: 3,
                maxLines: null,
              ),

              const SizedBox(height: 15),

              // INSTRUCTIONS
              TextFormField(
                controller: instructionsController,
                decoration: const InputDecoration(
                  labelText: "Instructions (one per line)",
                ),
                minLines: 4,
                maxLines: null,
              ),

              const SizedBox(height: 15),

              TextFormField(
                controller: prepTimeController,
                decoration: const InputDecoration(labelText: "Prep Time (min)"),
                keyboardType: TextInputType.number,
              ),

              const SizedBox(height: 15),

              TextFormField(
                controller: cookTimeController,
                decoration: const InputDecoration(labelText: "Cook Time (min)"),
                keyboardType: TextInputType.number,
              ),

              const SizedBox(height: 15),

              TextFormField(
                controller: cuisineController,
                decoration: const InputDecoration(labelText: "Cuisine"),
              ),

              const SizedBox(height: 25),

              ElevatedButton(
                onPressed: submit,
                child: Text(
                  widget.recipe != null ? "Update Recipe" : "Add Recipe",
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
