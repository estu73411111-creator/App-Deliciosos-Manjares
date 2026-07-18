import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/models.dart' as app_models;

class AuthService extends ChangeNotifier {
  app_models.User? _currentUser;

  app_models.User? get currentUser => _currentUser;
  bool get isLoggedIn => _currentUser != null;
  bool get isGuest => _currentUser?.isGuest ?? false;

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    final email = prefs.getString('deliflori_user_email');
    final name = prefs.getString('deliflori_user_name');
    final photoUrl = prefs.getString('deliflori_user_photo');
    if (email != null && name != null) {
      _currentUser = app_models.User(
        name: name,
        email: email,
        password: '',
        photoUrl: photoUrl,
      );
    }
    notifyListeners();
  }

  Future<String?> register(String name, String email, String password) async {
    final normalizedEmail = email.trim().toLowerCase();
    final prefs = await SharedPreferences.getInstance();
    final users = prefs.getStringList('deliflori_users') ?? [];

    if (users.contains(normalizedEmail)) {
      return 'Este correo ya está registrado.';
    }

    final user = app_models.User(
      name: name.trim(),
      email: normalizedEmail,
      password: password,
      photoUrl: null,
    );
    await prefs.setString(
      'deliflori_user_$normalizedEmail',
      jsonEncode(user.toJson()),
    );
    users.add(normalizedEmail);
    await prefs.setStringList('deliflori_users', users);

    _currentUser = user;
    await prefs.setString('deliflori_user_email', normalizedEmail);
    await prefs.setString('deliflori_user_name', name.trim());
    notifyListeners();
    return null;
  }

  Future<String?> login(String email, String password) async {
    final normalizedEmail = email.trim().toLowerCase();
    final prefs = await SharedPreferences.getInstance();
    final stored = prefs.getString('deliflori_user_$normalizedEmail');

    if (stored == null) {
      return 'Correo o contraseña incorrectos.';
    }

    final data = jsonDecode(stored) as Map<String, dynamic>;
    if (data['password'] != password) {
      return 'Correo o contraseña incorrectos.';
    }

    _currentUser = app_models.User(
      name: data['name'] as String,
      email: data['email'] as String,
      password: password,
      photoUrl: data['photo_url'] as String?,
    );
    await prefs.setString('deliflori_user_email', normalizedEmail);
    await prefs.setString('deliflori_user_name', data['name'] as String);
    notifyListeners();
    return null;
  }

  Future<void> loginAsGuest() async {
    _currentUser = app_models.User(
      name: 'Invitado',
      email: 'guest@deliflori.com',
      password: '',
      photoUrl: null,
      isGuest: true,
    );
    notifyListeners();
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('deliflori_user_email');
    await prefs.remove('deliflori_user_name');
    _currentUser = null;
    notifyListeners();
  }

  Future<void> updatePhoto(String? path) async {
    if (_currentUser == null) return;
    final prefs = await SharedPreferences.getInstance();
    _currentUser = app_models.User(
      name: _currentUser!.name,
      email: _currentUser!.email,
      password: _currentUser!.password,
      photoUrl: path,
    );
    await prefs.setString('deliflori_user_photo', path ?? '');
    await prefs.setString(
      'deliflori_user_${_currentUser!.email}',
      jsonEncode(_currentUser!.toJson()),
    );
    notifyListeners();
  }
}
