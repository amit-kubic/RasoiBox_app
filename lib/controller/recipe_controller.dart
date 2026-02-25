import '../services/api_service.dart';
import '../model/recipe_model.dart';

class RecipeController {
  final ApiService _apiService = ApiService();

  Future<List<Recipe>> fetchRecipes() async {
    final data = await _apiService.fetchRecipes(limit: 10);

    return data.map<Recipe>((json) => Recipe.fromJson(json)).toList();
  }
}
