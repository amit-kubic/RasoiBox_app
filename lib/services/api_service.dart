import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  final String baseUrl = "https://dummyjson.com/recipes";
  Future<Map<String, dynamic>> login({
    required String username,
    required String password,
  }) async {
    final response = await http.post(
      Uri.parse("https://dummyjson.com/auth/login"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({"username": username, "password": password}),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception("Login failed");
    }
  }

  // Fetch recipes with optional tag and sort
  Future<Map<String, dynamic>> fetchRecipes({
    int limit = 10,
    int skip = 0,
    String? tag,
    String? sort,
  }) async {
    String url = "$baseUrl?limit=$limit&skip=$skip";

    if (tag != null && tag != "All") url += "&tag=$tag";
    if (sort != null) url += "&sort=$sort";

    final response = await http.get(Uri.parse(url));

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      return {"recipes": data['recipes'], "total": data['total']};
    } else {
      throw Exception("Failed to load recipes");
    }
  }

  // Add recipe
  Future<void> addRecipe(Map<String, dynamic> recipeData) async {
    final response = await http.post(
      Uri.parse(baseUrl),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode(recipeData),
    );

    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception("Failed to add recipe");
    }
  }

  // Update recipe
  Future<void> updateRecipe(int id, Map<String, dynamic> recipeData) async {
    final response = await http.put(
      Uri.parse("$baseUrl/$id"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode(recipeData),
    );

    if (response.statusCode != 200) {
      throw Exception("Failed to update recipe");
    }
  }

  // Delete recipe
  Future<void> deleteRecipe(int id) async {
    final response = await http.delete(Uri.parse("$baseUrl/$id"));
    if (response.statusCode != 200 && response.statusCode != 204) {
      throw Exception("Failed to delete recipe");
    }
  }
}
