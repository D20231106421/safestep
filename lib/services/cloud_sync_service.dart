import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/history_log.dart';
import '../models/scam_guide.dart';
import '../models/scenario.dart';
import '../providers/guide_news_provider.dart';
import '../providers/guide_video_provider.dart';
import '../providers/user_management_provider.dart';
import '../supabase_options.dart';

/// CloudSyncService manages synchronization between SafeStep's local storage
/// and Supabase PostgreSQL.
class CloudSyncService {
  CloudSyncService._internal();
  static final CloudSyncService instance = CloudSyncService._internal();

  static const String _usersTable = 'users';
  static const String _historyTable = 'history_logs';
  static const String _scenariosTable = 'scenarios';
  static const String _scamGuidesTable = 'scam_guides';
  static const String _guideVideosTable = 'scam_guide_videos';
  static const String _guideNewsTable = 'scam_guide_news';
  static const String _moduleScoresTable = 'user_module_scores';

  SupabaseClient? get _client =>
      SupabaseOptions.isConfigured ? Supabase.instance.client : null;

  Future<void> _updateUserActivity(SupabaseClient client, String userId) async {
    await client.from(_usersTable).upsert({
      'id': userId,
      'last_active': DateTime.now().toUtc().toIso8601String(),
      'app_version': '0.1.0',
      'platform': defaultTargetPlatform.name,
    }, onConflict: 'id');
  }

  Map<String, dynamic> _historyToRow(String userId, HistoryLog log) => {
        'user_id': userId,
        'id': log.id,
        'date': log.date,
        'score': log.score,
        'total': log.total,
        'shields': log.shields,
        'status': log.status,
        'results': log.results.map((r) => r.toJson()).toList(),
      };

  HistoryLog _rowToHistory(Map<String, dynamic> row) => HistoryLog.fromJson({
        'id': (row['id'] as num).toInt(),
        'date': row['date'],
        'score': (row['score'] as num).toInt(),
        'total': (row['total'] as num).toInt(),
        'shields': (row['shields'] as num).toInt(),
        'status': row['status'],
        'results': row['results'],
      });

  Map<String, dynamic> _scenarioToRow(String userId, Scenario scenario) => {
        'user_id': userId,
        'id': scenario.id,
        'is_active': scenario.isActive,
        'difficulty': scenario.difficulty,
        'type': scenario.type,
        'category': scenario.category,
        'technique': scenario.technique,
        'sender': scenario.sender,
        'timestamp': scenario.timestamp,
        'message': scenario.message,
        'is_scam': scenario.isScam,
        'explanation': scenario.explanation,
        'recommended_actions': scenario.recommendedActions,
        'reply_options': scenario.replyOptions.map((o) => o.toJson()).toList(),
      };

  Scenario _rowToScenario(Map<String, dynamic> row) => Scenario.fromJson({
        'id': (row['id'] as num).toInt(),
        'isActive': row['is_active'],
        'difficulty': row['difficulty'],
        'type': row['type'],
        'category': row['category'],
        'technique': row['technique'],
        'sender': row['sender'],
        'timestamp': row['timestamp'],
        'message': row['message'],
        'isScam': row['is_scam'],
        'explanation': row['explanation'],
        'recommendedActions': row['recommended_actions'],
        'replyOptions': row['reply_options'],
      });

  // ---------------------------------------------------------------------------
  // HISTORY LOGS (SIMULATION REPORTS - USER SCOPED)
  // ---------------------------------------------------------------------------

  Future<void> saveHistoryLog(String userId, HistoryLog log) async {
    final client = _client;
    if (client == null) return;
    try {
      await client
          .from(_historyTable)
          .upsert(_historyToRow(userId, log), onConflict: 'user_id,id');
      debugPrint('CloudSyncService: Saved history log #${log.id} to Supabase.');
    } catch (e) {
      debugPrint('CloudSyncService: Error saving history log to Supabase: $e');
    }
  }

  Future<void> syncAllHistory(String userId, List<HistoryLog> logs) async {
    final client = _client;
    if (client == null || logs.isEmpty) return;
    try {
      final rows = logs.map((log) => _historyToRow(userId, log)).toList();
      await client.from(_historyTable).upsert(rows, onConflict: 'user_id,id');
      debugPrint('CloudSyncService: Synced ${logs.length} history logs to Supabase.');
    } catch (e) {
      debugPrint('CloudSyncService: Error bulk syncing history logs: $e');
    }
  }

  Future<List<HistoryLog>> fetchHistory(String userId) async {
    final client = _client;
    if (client == null) return [];
    try {
      final rows = await client
          .from(_historyTable)
          .select()
          .eq('user_id', userId)
          .order('id', ascending: false);

      final List<HistoryLog> logs = [];
      for (final row in rows) {
        try {
          logs.add(_rowToHistory(row));
        } catch (parseErr) {
          debugPrint('CloudSyncService: Error parsing history row ${row['id']}: $parseErr');
        }
      }
      debugPrint('CloudSyncService: Fetched ${logs.length} history logs from Supabase.');
      return logs;
    } catch (e) {
      debugPrint('CloudSyncService: Error fetching history from Supabase: $e');
      return [];
    }
  }

  Future<void> deleteHistoryLog(String userId, int logId) async {
    final client = _client;
    if (client == null) return;
    try {
      await client
          .from(_historyTable)
          .delete()
          .eq('user_id', userId)
          .eq('id', logId);
      debugPrint('CloudSyncService: Deleted history log #$logId from Supabase.');
    } catch (e) {
      debugPrint('CloudSyncService: Error deleting history log from Supabase: $e');
    }
  }

  Future<void> clearAllHistory(String userId) async {
    final client = _client;
    if (client == null) return;
    try {
      await client.from(_historyTable).delete().eq('user_id', userId);
      debugPrint('CloudSyncService: Cleared all history logs in Supabase.');
    } catch (e) {
      debugPrint('CloudSyncService: Error clearing history logs: $e');
    }
  }

  // ---------------------------------------------------------------------------
  // CUSTOM SCENARIOS (ADMIN-MANAGED, SHARED)
  // ---------------------------------------------------------------------------

  Future<void> saveCustomScenario(String userId, Scenario scenario) async {
    final client = _client;
    if (client == null) return;
    try {
      await client
          .from(_scenariosTable)
          .upsert(_scenarioToRow(userId, scenario), onConflict: 'id');
      debugPrint('CloudSyncService: Saved custom scenario #${scenario.id} to Supabase.');
    } catch (e) {
      debugPrint('CloudSyncService: Error saving custom scenario to Supabase: $e');
    }
  }

  Future<List<Scenario>> fetchCustomScenarios([String? userId]) async {
    final client = _client;
    if (client == null) return [];
    try {
      final rows = await client
          .from(_scenariosTable)
          .select()
          .order('id', ascending: false);

      final List<Scenario> scenarios = [];
      for (final row in rows) {
        try {
          scenarios.add(_rowToScenario(row));
        } catch (parseErr) {
          debugPrint('CloudSyncService: Error parsing custom scenario ${row['id']}: $parseErr');
        }
      }
      debugPrint('CloudSyncService: Fetched ${scenarios.length} custom scenarios from Supabase.');
      return scenarios;
    } catch (e) {
      debugPrint('CloudSyncService: Error fetching custom scenarios: $e');
      return [];
    }
  }

  Future<void> deleteCustomScenario(int scenarioId) async {
    final client = _client;
    if (client == null) return;
    try {
      await client
          .from(_scenariosTable)
          .delete()
          .eq('id', scenarioId);
      debugPrint('CloudSyncService: Deleted custom scenario #$scenarioId from Supabase.');
    } catch (e) {
      debugPrint('CloudSyncService: Error deleting custom scenario: $e');
    }
  }

  // ---------------------------------------------------------------------------
  // PANDUAN PENIPUAN (SCAM GUIDES - ADMIN-MANAGED, SHARED)
  // ---------------------------------------------------------------------------

  Future<List<ScamDetail>> fetchScamGuides() async {
    final client = _client;
    if (client == null) return [];
    try {
      final rows = await client
          .from(_scamGuidesTable)
          .select()
          .order('sort_order', ascending: true)
          .order('id', ascending: true);

      final guides = rows.map((r) => ScamDetail.fromJson(r)).toList();
      debugPrint('CloudSyncService: Fetched ${guides.length} scam guides from Supabase.');
      return guides;
    } catch (e) {
      debugPrint('CloudSyncService: Error fetching scam guides: $e');
      return [];
    }
  }

  Future<bool> updateScamGuideSection({
    required int? guideId,
    required String guideTitle,
    required String columnName,
    required List<String> items,
  }) async {
    const allowedColumns = {
      'how_it_works',
      'warning_signs',
      'what_to_do',
      'if_already_scammed',
      'reporting_contacts',
    };
    if (!allowedColumns.contains(columnName)) return false;

    final client = _client;
    if (client == null) return false;
    try {
      final query = client.from(_scamGuidesTable).update({columnName: items});
      if (guideId != null) {
        await query.eq('id', guideId);
      } else {
        await query.eq('title', guideTitle);
      }
      debugPrint(
          'CloudSyncService: Updated "$columnName" for "$guideTitle".');
      return true;
    } catch (e) {
      debugPrint('CloudSyncService: Error updating scam guide section: $e');
      return false;
    }
  }

  // ---------------------------------------------------------------------------
  // SCAM GUIDE YOUTUBE VIDEOS (ADMIN-MANAGED, SHARED)
  // ---------------------------------------------------------------------------

  Future<List<GuideVideoData>> fetchGuideVideos() async {
    final client = _client;
    if (client == null) return [];
    try {
      final rows = await client.from(_guideVideosTable).select();
      return rows
          .map((r) => GuideVideoData(
                guideTitle: r['guide_title'] as String,
                youtubeVideoId: r['youtube_video_id'] as String,
                youtubeVideoTitle: r['youtube_video_title'] as String,
              ))
          .toList();
    } catch (e) {
      debugPrint('CloudSyncService: Error fetching guide videos: $e');
      return [];
    }
  }

  Future<void> saveGuideVideo(
    GuideVideoData video, {
    String? adminUserId,
  }) async {
    final client = _client;
    if (client == null) return;
    try {
      await client.from(_guideVideosTable).upsert({
        'guide_title': video.guideTitle,
        'youtube_video_id': video.youtubeVideoId,
        'youtube_video_title': video.youtubeVideoTitle,
        if (adminUserId != null) 'updated_by': adminUserId,
        'updated_at': DateTime.now().toUtc().toIso8601String(),
      }, onConflict: 'guide_title');
      debugPrint('CloudSyncService: Saved guide video for "${video.guideTitle}".');
    } catch (e) {
      debugPrint('CloudSyncService: Error saving guide video: $e');
    }
  }

  Future<void> deleteGuideVideo(String guideTitle) async {
    final client = _client;
    if (client == null) return;
    try {
      await client
          .from(_guideVideosTable)
          .delete()
          .eq('guide_title', guideTitle);
      debugPrint('CloudSyncService: Deleted guide video for "$guideTitle".');
    } catch (e) {
      debugPrint('CloudSyncService: Error deleting guide video: $e');
    }
  }

  // ---------------------------------------------------------------------------
  // SCAM GUIDE NEWS (BERITA TERKINI - ADMIN-MANAGED, SHARED)
  // ---------------------------------------------------------------------------

  GuideNewsItem _rowToGuideNews(Map<String, dynamic> r) => GuideNewsItem(
        id: (r['id'] as num).toInt(),
        guideTitle: r['guide_title'] as String,
        title: r['title'] as String,
        newsDate: r['news_date'] as String,
        imageUrl: r['image_url'] as String? ?? '',
        articleUrl: r['article_url'] as String,
        createdAt: DateTime.tryParse(r['created_at'] as String? ?? '') ??
            DateTime.now(),
      );

  Future<List<GuideNewsItem>> fetchGuideNews() async {
    final client = _client;
    if (client == null) return [];
    try {
      final rows = await client
          .from(_guideNewsTable)
          .select()
          .order('created_at', ascending: false)
          .order('id', ascending: false);
      return rows.map(_rowToGuideNews).toList();
    } catch (e) {
      debugPrint('CloudSyncService: Error fetching guide news: $e');
      return [];
    }
  }

  Future<GuideNewsItem?> insertGuideNews({
    required String guideTitle,
    required String title,
    required String newsDate,
    required String imageUrl,
    required String articleUrl,
    String? adminUserId,
  }) async {
    final client = _client;
    if (client == null) return null;
    try {
      final row = await client
          .from(_guideNewsTable)
          .insert({
            'guide_title': guideTitle,
            'title': title,
            'news_date': newsDate,
            'image_url': imageUrl,
            'article_url': articleUrl,
            if (adminUserId != null) 'created_by': adminUserId,
          })
          .select()
          .single();
      return _rowToGuideNews(row);
    } catch (e) {
      debugPrint('CloudSyncService: Error inserting guide news: $e');
      return null;
    }
  }

  Future<bool> updateGuideNews(GuideNewsItem item) async {
    final client = _client;
    if (client == null) return false;
    try {
      await client.from(_guideNewsTable).update({
        'title': item.title,
        'news_date': item.newsDate,
        'image_url': item.imageUrl,
        'article_url': item.articleUrl,
      }).eq('id', item.id);
      return true;
    } catch (e) {
      debugPrint('CloudSyncService: Error updating guide news: $e');
      return false;
    }
  }

  Future<void> deleteGuideNews(int id) async {
    final client = _client;
    if (client == null) return;
    try {
      await client.from(_guideNewsTable).delete().eq('id', id);
      debugPrint('CloudSyncService: Deleted guide news #$id.');
    } catch (e) {
      debugPrint('CloudSyncService: Error deleting guide news: $e');
    }
  }

  Future<void> recordUserActivity(String userId) async {
    final client = _client;
    if (client == null) return;
    try {
      await _updateUserActivity(client, userId);
    } catch (e) {
      debugPrint('CloudSyncService: Failed to record user activity: $e');
    }
  }

  // ── Super Admin: User & Admin Management ────────────────────────────────────

  Future<List<ManagedUser>> fetchAllUsers() async {
    final client = _client;
    if (client == null) return [];
    final rows = await client
        .from(_usersTable)
        .select('id, email, full_name, role, last_active, created_at')
        .order('created_at', ascending: false);

    return (rows as List)
        .map((r) => r as Map<String, dynamic>)
        .map(
          (row) => ManagedUser(
            id: row['id'] as String,
            email: (row['email'] as String?) ?? '',
            fullName: (row['full_name'] as String?) ?? '',
            role: (row['role'] as String?) ?? 'user',
            lastActive: row['last_active'] != null
                ? DateTime.tryParse(row['last_active'].toString())
                : null,
            createdAt: row['created_at'] != null
                ? DateTime.tryParse(row['created_at'].toString())
                : null,
          ),
        )
        .toList();
  }

  /// Creates an Admin account via a non-persistent SupabaseClient so the
  /// currently logged-in Super Admin session is not overwritten.
  Future<String?> createAdminAccount({
    required String email,
    required String password,
    required String fullName,
  }) async {
    final client = _client;
    if (client == null) return 'Supabase belum dikonfigurasi.';

    final tempClient = SupabaseClient(
      SupabaseOptions.url,
      SupabaseOptions.anonKey,
      authOptions: const AuthClientOptions(
        autoRefreshToken: false,
        authFlowType: AuthFlowType.implicit,
      ),
    );

    try {
      final res = await tempClient.auth.signUp(
        email: email.trim(),
        password: password,
        data: {'full_name': fullName.trim()},
      );

      final createdUser = res.user;
      if (createdUser == null) {
        return 'Gagal mencipta akaun admin.';
      }
      if (createdUser.identities != null && createdUser.identities!.isEmpty) {
        return 'E-mel ini telah berdaftar.';
      }

      await client.rpc(
        'super_admin_promote_created_admin',
        params: {
          'target_user_id': createdUser.id,
          'target_full_name': fullName.trim(),
        },
      );
      return null;
    } on AuthException catch (e) {
      final lower = e.message.toLowerCase();
      if (lower.contains('already registered') ||
          lower.contains('user already exists')) {
        return 'E-mel ini telah berdaftar.';
      }
      if (lower.contains('password should be at least')) {
        return 'Kata laluan mestilah sekurang-kurangnya 6 aksara.';
      }
      if (lower.contains('unable to validate email address')) {
        return 'Format e-mel tidak sah.';
      }
      return e.message;
    } on PostgrestException catch (e) {
      return e.message;
    } catch (e) {
      debugPrint('CloudSyncService: createAdminAccount error: $e');
      return 'Gagal mencipta akaun admin. Sila cuba lagi.';
    } finally {
      await tempClient.dispose();
    }
  }

  Future<String?> updateManagedUser({
    required String userId,
    required String fullName,
    required String role,
  }) async {
    final client = _client;
    if (client == null) return 'Supabase belum dikonfigurasi.';
    try {
      await client.rpc(
        'super_admin_update_user',
        params: {
          'target_user_id': userId,
          'new_full_name': fullName.trim(),
          'new_role': role,
        },
      );
      return null;
    } on PostgrestException catch (e) {
      return e.message;
    } catch (e) {
      debugPrint('CloudSyncService: updateManagedUser error: $e');
      return 'Gagal mengemas kini pengguna.';
    }
  }

  Future<String?> deleteManagedUser(String userId) async {
    final client = _client;
    if (client == null) return 'Supabase belum dikonfigurasi.';
    try {
      await client.rpc(
        'super_admin_delete_user',
        params: {'target_user_id': userId},
      );
      return null;
    } on PostgrestException catch (e) {
      return e.message;
    } catch (e) {
      debugPrint('CloudSyncService: deleteManagedUser error: $e');
      return 'Gagal memadam pengguna.';
    }
  }

  // ---------------------------------------------------------------------------
  // MODULE SCORES & SCOREBOARD (LEADERBOARD)
  // ---------------------------------------------------------------------------

  Future<Map<String, int>> fetchUserModuleScores(String userId) async {
    final client = _client;
    if (client == null) return {};
    try {
      final rows = await client
          .from(_moduleScoresTable)
          .select('module_id, best_score')
          .eq('user_id', userId);
      final Map<String, int> scores = {};
      for (final row in rows) {
        final moduleId = row['module_id'] as String?;
        final bestScore = (row['best_score'] as num?)?.toInt();
        if (moduleId != null && bestScore != null) {
          scores[moduleId] = bestScore;
        }
      }
      return scores;
    } catch (e) {
      debugPrint('CloudSyncService: Error fetching module scores: $e');
      return {};
    }
  }

  Future<void> upsertUserModuleScore(
    String userId,
    String moduleId,
    int bestScore,
  ) async {
    final client = _client;
    if (client == null) return;
    try {
      await client.from(_moduleScoresTable).upsert({
        'user_id': userId,
        'module_id': moduleId,
        'best_score': bestScore,
        'updated_at': DateTime.now().toUtc().toIso8601String(),
      }, onConflict: 'user_id,module_id');
    } catch (e) {
      debugPrint('CloudSyncService: Error saving module score: $e');
    }
  }

  Future<List<Map<String, dynamic>>> fetchScoreboard({int limit = 50}) async {
    final client = _client;
    if (client == null) return [];
    final rows = await client.rpc(
      'get_scoreboard',
      params: {'limit_count': limit},
    );
    if (rows is List) {
      return rows
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList();
    }
    return [];
  }
}
