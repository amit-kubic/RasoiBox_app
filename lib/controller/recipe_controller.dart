import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:recipe/model/recipe_model.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:recipe/services/api_service.dart';

class AuthController {
  final ApiService api = ApiService();

  Future<bool> login(String username, String password) async {
    try {
      final data = await api.login(username: username, password: password);

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString("accessToken", data["accessToken"]);

      await prefs.setString("refreshToken", data["refreshToken"]);

      await prefs.setString("username", data["username"]);

      print(
        "======================================== TOKEN SAVED =========================================",
      );
      print("ACCESS TOKEN: ${data["accessToken"]}");
      print("REFRESH TOKEN: ${data["refreshToken"]}");
      print(
        "============================================================================================",
      );

      return true;
    } catch (e) {
      print("Login Error: $e");
      return false;
    }
  }

  Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString("accessToken") != null;
  }

  Future<bool> refreshAccessToken() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      String? refreshToken = prefs.getString("refreshToken");

      if (refreshToken == null) return false;

      final response = await http.post(
        Uri.parse("https://dummyjson.com/auth/refresh"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"refreshToken": refreshToken}),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        await prefs.setString("accessToken", data["accessToken"]);
        await prefs.setString("refreshToken", data["refreshToken"]);

        print(" TOKEN REFRESHED SUCCESSFULLY");
        return true;
      } else {
        print(" REFRESH FAILED");
        return false;
      }
    } catch (e) {
      print("Refresh Error: $e");
      return false;
    }
  }

  Future<String?> getAccessToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString("accessToken");
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    print(" LOGGED OUT");
  }
}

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
