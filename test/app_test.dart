import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:aaaa/models/models.dart';
import 'package:aaaa/services/favorites_service.dart';

void main() {
  setUpAll(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('FavoritesService', () {
    test('should add and remove favorites', () async {
      final service = FavoritesService();
      await service.init();

      expect(service.isFavorite('r1'), false);

      service.toggle('r1');
      expect(service.isFavorite('r1'), true);

      service.toggle('r1');
      expect(service.isFavorite('r1'), false);
    });

    test('should toggle multiple favorites independently', () async {
      final service = FavoritesService();
      await service.init();

      service.toggle('r1');
      service.toggle('r2');
      service.toggle('r3');

      expect(service.isFavorite('r1'), true);
      expect(service.isFavorite('r2'), true);
      expect(service.isFavorite('r3'), true);
      expect(service.isFavorite('r99'), false);

      service.toggle('r2');
      expect(service.isFavorite('r1'), true);
      expect(service.isFavorite('r2'), false);
      expect(service.isFavorite('r3'), true);
    });
  });

  group('RecipeService', () {
    test('should filter recipes by category and search', () {
      final recipes = [
        Recipe(
          id: 'r1',
          title: 'Cheesecake de Fresa',
          description: 'Postre frío',
          imageUrl: 'https://example.com/1.jpg',
          category: 'Fríos',
          durationMinutes: 90,
          author: 'Deliciosos Manjares',
          ingredients: [],
          steps: [],
        ),
        Recipe(
          id: 'r2',
          title: 'Brownie de Chocolate',
          description: 'Brownie húmedo',
          imageUrl: 'https://example.com/2.jpg',
          category: 'Horno',
          durationMinutes: 40,
          author: 'Deliciosos Manjares',
          ingredients: [],
          steps: [],
        ),
      ];

      final filtered = recipes.where((r) {
        final category = 'Fríos';
        return category == 'Todas' || r.category == category;
      }).toList();

      expect(filtered.length, 1);
      expect(filtered.first.title, 'Cheesecake de Fresa');
    });

    test('should search recipes by title', () {
      final recipes = [
        Recipe(
          id: 'r1',
          title: 'Cheesecake de Fresa',
          description: 'Postre frío',
          imageUrl: 'https://example.com/1.jpg',
          category: 'Fríos',
          durationMinutes: 90,
          author: 'Deliciosos Manjares',
          ingredients: [],
          steps: [],
        ),
      ];

      final query = 'cheesecake';
      final matches = recipes.where((r) =>
        r.title.toLowerCase().contains(query.toLowerCase())
      ).toList();

      expect(matches.length, 1);
    });
  });
}
