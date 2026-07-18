import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/models.dart';
import '../data/sample_data.dart';

class RecipeService extends ChangeNotifier {
  List<Recipe> _recipes = [];
  bool _isLoading = false;
  String? _error;

  List<Recipe> get recipes => _recipes;
  bool get isLoading => _isLoading;
  String? get error => _error;

  static const String _storageKey = 'deliflori_recipes';
  static const int _dataVersion = 3;
  static const String _versionKey = 'deliflori_data_version';

  Future<void> fetchRecipes() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      final storedVersion = prefs.getInt(_versionKey) ?? 0;

      if (storedVersion != _dataVersion) {
        await prefs.remove(_storageKey);
        await prefs.setInt(_versionKey, _dataVersion);
      }

      final raw = prefs.getString(_storageKey);

      if (raw == null) {
        _recipes = List.from(sampleRecipes);
        await _persist();
      } else {
        final list = jsonDecode(raw) as List;
        _recipes = list.map((json) => _recipeFromJson(json)).toList();
      }
    } catch (e) {
      _error = 'Error inesperado: $e';
      if (kDebugMode) print('Unexpected error: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<Recipe?> getRecipeById(String id) async {
    try {
      return _recipes.firstWhere((r) => r.id == id);
    } catch (e) {
      if (kDebugMode) print('Recipe $id not found: $e');
      return null;
    }
  }

  Future<String?> createRecipe(Recipe recipe) async {
    try {
      _recipes.insert(0, recipe);
      await _persist();
      notifyListeners();
      return null;
    } catch (e) {
      return 'Error al guardar: $e';
    }
  }

  Future<void> deleteRecipe(String id) async {
    _recipes.removeWhere((r) => r.id == id);
    await _persist();
    notifyListeners();
  }

  List<Recipe> get videos => _recipes.where((r) => r.mediaType != MediaType.image).toList();

  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    final list = _recipes.map(_recipeToJson).toList();
    await prefs.setString(_storageKey, jsonEncode(list));
  }

  Map<String, dynamic> _recipeToJson(Recipe r) => {
        'id': r.id,
        'title': r.title,
        'description': r.description,
        'image_url': r.imageUrl,
        'category': r.category,
        'duration_minutes': r.durationMinutes,
        'author': r.author,
        'ingredients': r.ingredients,
        'steps': r.steps,
        'media_type': r.mediaType.name,
        'video_url': r.videoUrl,
      };

  Recipe _recipeFromJson(Map<String, dynamic> json) {
    final mediaType = MediaType.values.firstWhere(
      (m) => m.name == (json['media_type'] as String? ?? 'image'),
      orElse: () => MediaType.image,
    );
    return Recipe(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      imageUrl: json['image_url'] as String,
      category: json['category'] as String,
      durationMinutes: json['duration_minutes'] as int,
      author: json['author'] as String,
      ingredients: List<String>.from(json['ingredients'] as List),
      steps: List<String>.from(json['steps'] as List),
      mediaType: mediaType,
      videoUrl: json['video_url'] as String?,
    );
  }

  Future<void> refresh() => fetchRecipes();
}
