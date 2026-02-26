import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  final String baseUrl = "https://dummyjson.com/recipes";

  Future<List<dynamic>> fetchRecipes({int limit = 20}) async {
    final response =
        await http.get(Uri.parse("$baseUrl?limit=$limit&skip=0"));

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['recipes'];
    } else {
      throw Exception("Failed to load recipes");
    }
  }

  Future<void> addRecipe(Map<String, dynamic> recipeData) async {
    final response = await http.post(
      Uri.parse(baseUrl),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode(recipeData),
    );

    if (response.statusCode != 200 &&
        response.statusCode != 201) {
      throw Exception("Failed to add recipe");
    }
  }
}