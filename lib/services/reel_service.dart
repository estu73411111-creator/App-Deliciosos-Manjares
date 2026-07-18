import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/sample_data.dart';
import '../models/models.dart';

class ReelService extends ChangeNotifier {
  List<Reel> _reels = [];
  bool _isLoading = false;

  List<Reel> get reels => _reels;
  bool get isLoading => _isLoading;

  static const String _storageKey = 'deliflori_reels';
  static const int _dataVersion = 2;
  static const String _versionKey = 'deliflori_reels_version';

  Future<void> fetchReels() async {
    _isLoading = true;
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
        _reels = List.from(sampleReels);
        await _persist();
      } else {
        final list = jsonDecode(raw) as List;
        _reels = list.map((json) => Reel.fromJson(json)).toList();
      }
    } catch (e) {
      if (kDebugMode) print('Error loading reels: $e');
      _reels = List.from(sampleReels);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Reel _reelById(String id) =>
      _reels.firstWhere((r) => r.id == id, orElse: () => _reels.first);

  bool isLiked(String reelId, String userEmail) {
    try {
      return _reelById(reelId).likedBy.contains(userEmail);
    } catch (_) {
      return false;
    }
  }

  int likeCount(String reelId) {
    try {
      return _reelById(reelId).likedBy.length;
    } catch (_) {
      return 0;
    }
  }

  List<ReelComment> comments(String reelId) {
    try {
      return _reelById(reelId).comments;
    } catch (_) {
      return [];
    }
  }

  Future<void> toggleLike(String reelId, String userEmail) async {
    final index = _reels.indexWhere((r) => r.id == reelId);
    if (index < 0) return;
    final reel = _reels[index];
    final likedBy = List<String>.from(reel.likedBy);
    if (likedBy.contains(userEmail)) {
      likedBy.remove(userEmail);
    } else {
      likedBy.add(userEmail);
    }
    _reels[index] = reel.copyWith(likedBy: likedBy);
    notifyListeners();
    await _persist();
  }

  Future<void> addComment(String reelId, String userEmail, String text) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;
    final index = _reels.indexWhere((r) => r.id == reelId);
    if (index < 0) return;
    final reel = _reels[index];
    final comment = ReelComment(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      author: userEmail,
      text: trimmed,
      createdAt: DateTime.now(),
    );
    final comments = List<ReelComment>.from(reel.comments)..add(comment);
    _reels[index] = reel.copyWith(comments: comments);
    notifyListeners();
    await _persist();
  }

  Future<void> deleteComment(String reelId, String commentId) async {
    final index = _reels.indexWhere((r) => r.id == reelId);
    if (index < 0) return;
    final reel = _reels[index];
    final comments = reel.comments.where((c) => c.id != commentId).toList();
    _reels[index] = reel.copyWith(comments: comments);
    notifyListeners();
    await _persist();
  }

  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    final list = _reels.map((r) => r.toJson()).toList();
    await prefs.setString(_storageKey, jsonEncode(list));
  }
}
