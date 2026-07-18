import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'services/auth_service.dart';
import 'services/favorites_service.dart';
import 'services/recipe_service.dart';
import 'services/reel_service.dart';
import 'screens/reels/reels_screen.dart';
import 'widgets/auth_wrapper.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final auth = AuthService();
  final favorites = FavoritesService();
  final recipes = RecipeService();
  final reels = ReelService();
  await auth.init();
  await favorites.init();
  await recipes.fetchRecipes();
  await reels.fetchReels();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: auth),
        ChangeNotifierProvider.value(value: favorites),
        ChangeNotifierProvider.value(value: recipes),
        ChangeNotifierProvider.value(value: reels),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final lightScheme = ColorScheme(
      brightness: Brightness.light,
      primary: const Color(0xFFE50926),
      onPrimary: const Color(0xFFFFFFFF),
      primaryContainer: const Color(0xFFD1C7BD),
      onPrimaryContainer: const Color(0xFF3A231C),
      secondary: const Color(0xFF8C756C),
      onSecondary: const Color(0xFFFFFFFF),
      secondaryContainer: const Color(0xFFD1C7BD),
      onSecondaryContainer: const Color(0xFF3A231C),
      tertiary: const Color(0xFFE50926),
      onTertiary: const Color(0xFFFFFFFF),
      tertiaryContainer: const Color(0xFFD1C7BD),
      onTertiaryContainer: const Color(0xFF3A231C),
      error: const Color(0xFFE50926),
      onError: const Color(0xFFFFFFFF),
      errorContainer: const Color(0xFFD1C7BD),
      onErrorContainer: const Color(0xFF3A231C),
      surface: const Color(0xFFFCF6E9),
      onSurface: const Color(0xFF3A231C),
      surfaceContainerHighest: const Color(0xFFD1C7BD),
      onSurfaceVariant: const Color(0xFF8C756C),
      outline: const Color(0xFF8C756C),
      shadow: const Color(0xFF3A231C),
      inverseSurface: const Color(0xFF3A231C),
      onInverseSurface: const Color(0xFFFCF6E9),
      inversePrimary: const Color(0xFFE50926),
      surfaceTint: const Color(0xFFD1C7BD),
      outlineVariant: const Color(0xFFD1C7BD),
      scrim: const Color(0xFF3A231C),
    );

    final darkScheme = ColorScheme(
      brightness: Brightness.dark,
      primary: const Color(0xFFE50926),
      onPrimary: const Color(0xFF3A231C),
      primaryContainer: const Color(0xFF3A231C),
      onPrimaryContainer: const Color(0xFFD1C7BD),
      secondary: const Color(0xFF8C756C),
      onSecondary: const Color(0xFF3A231C),
      secondaryContainer: const Color(0xFF3A231C),
      onSecondaryContainer: const Color(0xFFD1C7BD),
      tertiary: const Color(0xFFE50926),
      onTertiary: const Color(0xFF3A231C),
      tertiaryContainer: const Color(0xFF3A231C),
      onTertiaryContainer: const Color(0xFFD1C7BD),
      error: const Color(0xFFE50926),
      onError: const Color(0xFF3A231C),
      errorContainer: const Color(0xFF3A231C),
      onErrorContainer: const Color(0xFFD1C7BD),
      surface: const Color(0xFF3A231C),
      onSurface: const Color(0xFFD1C7BD),
      surfaceContainerHighest: const Color(0xFF3A231C),
      onSurfaceVariant: const Color(0xFF8C756C),
      outline: const Color(0xFF8C756C),
      shadow: const Color(0xFF000000),
      inverseSurface: const Color(0xFFFCF6E9),
      onInverseSurface: const Color(0xFF3A231C),
      inversePrimary: const Color(0xFFE50926),
      surfaceTint: const Color(0xFF3A231C),
      outlineVariant: const Color(0xFF3A231C),
      scrim: const Color(0xFF000000),
    );

    return MaterialApp(
      title: 'Deliciosos Manjares',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: lightScheme,
        useMaterial3: true,
        brightness: Brightness.light,
      ),
      darkTheme: ThemeData(
        colorScheme: darkScheme,
        useMaterial3: true,
        brightness: Brightness.dark,
      ),
      themeMode: ThemeMode.system,
      home: const AuthWrapper(),
      routes: {
        '/reels': (context) => const ReelsScreen(),
      },
    );
  }
}
