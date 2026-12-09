import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../services/cloud_sync_service.dart';
import '../supabase_options.dart';

class LeaderboardEntry {
  final int rank;
  final String userId;
  final String displayName;
  final int totalScore;
  final int modulesPlayed;

  const LeaderboardEntry({
    required this.rank,
    required this.userId,
    required this.displayName,
    required this.totalScore,
    required this.modulesPlayed,
  });

  factory LeaderboardEntry.fromMap(Map<String, dynamic> map) {
    return LeaderboardEntry(
      rank: (map['rank'] as num?)?.toInt() ?? 0,
      userId: (map['user_id'] ?? '').toString(),
      displayName: (map['display_name'] ?? 'Pengguna').toString(),
      totalScore: (map['total_score'] as num?)?.toInt() ?? 0,
      modulesPlayed: (map['modules_played'] as num?)?.toInt() ?? 0,
    );
  }
}

class ScoreboardProvider with ChangeNotifier {
  static const String _localScoresPrefix = 'safestep_module_scores_';
  final CloudSyncService _cloud = CloudSyncService.instance;

  Map<String, int> _myModuleScores = {};
  List<LeaderboardEntry> _entries = [];
  bool _isLoadingScores = false;
  bool _isLoadingBoard = false;
  String? _boardError;

  Map<String, int> get myModuleScores => Map.unmodifiable(_myModuleScores);
  List<LeaderboardEntry> get entries => List.unmodifiable(_entries);
  bool get isLoadingScores => _isLoadingScores;
  bool get isLoadingBoard => _isLoadingBoard;
  String? get boardError => _boardError;

  /// Total best raw score across all modules, excluding 'all'.
  int get totalBestScore {
    int sum = 0;
    _myModuleScores.forEach((moduleId, score) {
      if (moduleId != 'all') {
        sum += score;
      }
    });
    return sum;
  }

  int bestScoreForModule(String moduleId) => _myModuleScores[moduleId] ?? 0;

  String? get _currentUserId {
    if (!SupabaseOptions.isConfigured) return null;
    return Supabase.instance.client.auth.currentUser?.id;
  }

  Future<void> loadMyScores() async {
    final userId = _currentUserId;
    if (userId == null) {
      _myModuleScores = {};
      notifyListeners();
      return;
    }

    _isLoadingScores = true;
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      final localJson = prefs.getString('$_localScoresPrefix$userId');
      if (localJson != null && localJson.isNotEmpty) {
        final decoded = json.decode(localJson) as Map<String, dynamic>;
        _myModuleScores = decoded.map(
          (key, value) => MapEntry(key, (value as num).toInt()),
        );
      } else {
        _myModuleScores = {};
      }

      final cloudScores = await _cloud.fetchUserModuleScores(userId);
      if (cloudScores.isNotEmpty) {
        final merged = Map<String, int>.from(_myModuleScores);
        cloudScores.forEach((moduleId, cloudVal) {
          final current = merged[moduleId] ?? 0;
          if (cloudVal > current) {
            merged[moduleId] = cloudVal;
          }
        });
        _myModuleScores = merged;
        await _saveLocalScores(userId);
      }
    } catch (e) {
      debugPrint('ScoreboardProvider: Error loading scores: $e');
    } finally {
      _isLoadingScores = false;
      notifyListeners();
    }
  }

  Future<void> _saveLocalScores(String userId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        '$_localScoresPrefix$userId',
        json.encode(_myModuleScores),
      );
    } catch (e) {
      debugPrint('ScoreboardProvider: Error saving local scores: $e');
    }
  }

  /// Records a completed module score if it beats the user's previous best.
  /// Returns `true` if a new personal best was achieved.
  /// Admin and Super Admin scores are excluded from recording/ranking.
  Future<bool> recordModuleScore({
    required String moduleId,
    required int score,
    required bool isAdminOrSuperAdmin,
  }) async {
    if (isAdminOrSuperAdmin || score <= 0) return false;
    final userId = _currentUserId;
    if (userId == null) return false;

    final previousBest = _myModuleScores[moduleId] ?? 0;
    if (score <= previousBest) return false;

    _myModuleScores[moduleId] = score;
    notifyListeners();

    await _saveLocalScores(userId);
    await _cloud.upsertUserModuleScore(userId, moduleId, score);
    return true;
  }

  Future<void> loadScoreboard({int limit = 50}) async {
    _isLoadingBoard = true;
    _boardError = null;
    notifyListeners();

    try {
      final rows = await _cloud.fetchScoreboard(limit: limit);
      _entries = rows.map(LeaderboardEntry.fromMap).toList();
    } catch (e) {
      debugPrint('ScoreboardProvider: Error loading scoreboard: $e');
      _boardError = 'Gagal memuatkan papan skor. Pastikan skema pangkalan data telah dikemas kini.';
    } finally {
      _isLoadingBoard = false;
      notifyListeners();
    }
  }
}
