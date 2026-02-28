import 'package:recipe/services/api_service.dart';

import '../model/recipe_model.dart';

class RecipeController {
  final ApiService api = ApiService();

  Future<Map<String, dynamic>> fetchRecipes({
    int page = 1,
    int limit = 10,
    String? tag,
    String? sort,
  }) async {
    int skip = (page - 1) * limit;

    final response = await api.fetchRecipes(
      limit: limit,
      skip: skip,
      tag: tag,
      sort: sort,
    );

    List<Recipe> recipes = (response["recipes"] as List)
        .map((e) => Recipe.fromJson(e))
        .toList();

    return {"recipes": recipes, "total": response["total"]};
  }

  Future<void> addRecipe(Recipe recipe) async {
    await api.addRecipe(recipe.toJson());
  }

  Future<void> updateRecipe(int id, Recipe recipe) async {
    await api.updateRecipe(id, recipe.toJson());
  }

  Future<void> deleteRecipe(Recipe recipe) async {
    await api.deleteRecipe(recipe.id);
  }
}
