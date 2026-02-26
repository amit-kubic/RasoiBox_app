import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../controller/recipe_controller.dart';
import '../model/recipe_model.dart';

class AddRecipeScreen extends StatefulWidget {
  final Function(Recipe) onRecipeAdded; // callback to dashboard

  const AddRecipeScreen({super.key, required this.onRecipeAdded});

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
  final TextEditingController servingsController = TextEditingController();
  final TextEditingController difficultyController = TextEditingController();
  final TextEditingController cuisineController = TextEditingController();
  final TextEditingController caloriesController = TextEditingController();
  final TextEditingController mealTypeController = TextEditingController();
  final TextEditingController tagsController = TextEditingController();
  final TextEditingController ratingController = TextEditingController();

  File? pickedImage;

  Future pickImage() async {
    final picked = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (picked != null) {
      setState(() {
        pickedImage = File(picked.path);
      });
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

      final tags = tagsController.text
          .split(",")
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList();

      

      Recipe newRecipe = Recipe(
  id: DateTime.now().millisecondsSinceEpoch,
  title: titleController.text,
  images: pickedImage != null ? [pickedImage!.path] : [],
  rating: double.tryParse(ratingController.text) ?? 0, // only once
  mealType: [mealTypeController.text],
  ingredients: ingredients,
  instructions: instructions,
  prepTimeMinutes: int.tryParse(prepTimeController.text) ?? 0,
  cookTimeMinutes: int.tryParse(cookTimeController.text) ?? 0,
  servings: int.tryParse(servingsController.text) ?? 0,
  difficulty: difficultyController.text,
  cuisine: cuisineController.text,
  caloriesPerServing: int.tryParse(caloriesController.text) ?? 0,
  tags: tags,
);

      widget.onRecipeAdded(newRecipe); // send back to dashboard
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Add Recipe")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(children: [
            GestureDetector(
              onTap: pickImage,
              child: pickedImage != null
                  ? Image.file(pickedImage!,
                      height: 200, width: double.infinity, fit: BoxFit.cover)
                  : Container(
                      height: 200,
                      color: Colors.grey[300],
                      child: const Center(child: Text("Tap to select image")),
                    ),
            ),
            const SizedBox(height: 10),
            TextFormField(
  controller: ratingController,
  decoration: const InputDecoration(labelText: "Rating (0.0 - 5.0)"),
  keyboardType: TextInputType.number,
  validator: (val) {
    if (val == null || val.isEmpty) return "Required";
    double? r = double.tryParse(val);
    if (r == null || r < 0 || r > 5) return "Enter 0 - 5";
    return null;
  },
),
            TextFormField(
              controller: titleController,
              decoration: const InputDecoration(labelText: "Recipe Name"),
              validator: (val) => val!.isEmpty ? "Required" : null,
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: ingredientsController,
              decoration: const InputDecoration(
                  labelText: "Ingredients (one per line)"),
              maxLines: 4,
              validator: (val) => val!.isEmpty ? "Required" : null,
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: instructionsController,
              decoration: const InputDecoration(
                  labelText: "Instructions (one per line)"),
              maxLines: 6,
              validator: (val) => val!.isEmpty ? "Required" : null,
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: prepTimeController,
              decoration: const InputDecoration(labelText: "Prep Time (min)"),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: cookTimeController,
              decoration: const InputDecoration(labelText: "Cook Time (min)"),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: servingsController,
              decoration: const InputDecoration(labelText: "Servings"),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: difficultyController,
              decoration: const InputDecoration(labelText: "Difficulty"),
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: cuisineController,
              decoration: const InputDecoration(labelText: "Cuisine"),
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: caloriesController,
              decoration: const InputDecoration(labelText: "Calories"),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: mealTypeController,
              decoration: const InputDecoration(labelText: "Meal Type"),
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: tagsController,
              decoration:
                  const InputDecoration(labelText: "Tags (comma separated)"),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
                onPressed: submit, child: const Text("Add Recipe")),
          ]),
        ),
      ),
    );
  }
}