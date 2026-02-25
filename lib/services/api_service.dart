import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  final String baseUrl = "https://dummyjson.com/recipes";

  Future<List<dynamic>> fetchRecipes({int limit = 10}) async {
    final response = await http.get(Uri.parse("$baseUrl?limit=$limit&skip=0"));

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['recipes']; // important
    } else {
      throw Exception("Failed to load recipes");
    }
  }
}
