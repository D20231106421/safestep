import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/scenario.dart';
import '../models/history_log.dart';
import '../supabase_options.dart';
import 'cloud_sync_service.dart';

class StorageService {
  static const String _scenariosKey = 'safestep_scenarios';
  static const String _historyKeyPrefix = 'safestep_history_';

  final CloudSyncService _cloud = CloudSyncService.instance;

  String? get _currentAuthUserId {
    if (!SupabaseOptions.isConfigured) return null;
    return Supabase.instance.client.auth.currentUser?.id;
  }

  // ---------------------------------------------------------------------------
  // SCENARIOS
  // ---------------------------------------------------------------------------

  /// Load scenarios from storage, fallback to default curated scenarios list,
  /// and automatically restore admin-managed custom scenarios from Supabase.
  Future<List<Scenario>> loadScenarios() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString(_scenariosKey);
    List<Scenario> list = [];

    if (data == null) {
      list = curatedScenarios
          .map((s) => s.copyWith(category: normalizeCategoryLabel(s.category)))
          .toList();
    } else {
      try {
        final List<dynamic> decoded = json.decode(data);
        list = decoded
            .map((e) => Scenario.fromJson(e as Map<String, dynamic>))
            .map((s) => s.copyWith(category: normalizeCategoryLabel(s.category)))
            .toList();

        // Ensure default scenarios are always present
        final existingIds = list.map((s) => s.id).toSet();
        final List<Scenario> missing = curatedScenarios
            .where((s) => !existingIds.contains(s.id))
            .map((s) => s.copyWith(category: normalizeCategoryLabel(s.category)))
            .toList();
        if (missing.isNotEmpty) {
          list = [...list, ...missing];
          await saveScenarios(list);
        }
      } catch (e) {
        list = curatedScenarios
            .map((s) => s.copyWith(category: normalizeCategoryLabel(s.category)))
            .toList();
      }
    }

    // Background restore of shared admin-managed scenarios from Supabase
    _syncCustomScenariosFromCloud(list);

    return list;
  }

  Future<List<Scenario>> _syncCustomScenariosFromCloud(List<Scenario> currentList) async {
    try {
      final cloudCustom = await _cloud.fetchCustomScenarios();
      if (cloudCustom.isNotEmpty) {
        final Map<int, Scenario> byId = {
          for (final s in currentList) s.id: s,
        };
        bool changed = false;
        for (final cloudScen in cloudCustom) {
          byId[cloudScen.id] = cloudScen;
          changed = true;
        }
        if (changed) {
          final merged = byId.values.toList();
          await saveScenarios(merged);
          debugPrint('StorageService: Synced ${cloudCustom.length} scenarios from Supabase.');
          return merged;
        }
      }
    } catch (e) {
      debugPrint('StorageService: Cloud scenario sync error: $e');
    }
    return currentList;
  }

  Future<void> saveScenarios(List<Scenario> list) async {
    final prefs = await SharedPreferences.getInstance();
    final String data = json.encode(list.map((s) => s.toJson()).toList());
    await prefs.setString(_scenariosKey, data);
  }

  Future<void> saveCustomScenarioToCloud(Scenario scenario) async {
    final userId = _currentAuthUserId;
    if (userId == null) return;
    try {
      await _cloud.saveCustomScenario(userId, scenario);
    } catch (e) {
      debugPrint('StorageService: Error saving custom scenario to cloud: $e');
    }
  }

  Future<void> deleteCustomScenarioFromCloud(int id) async {
    if (_currentAuthUserId == null) return;
    try {
      await _cloud.deleteCustomScenario(id);
    } catch (e) {
      debugPrint('StorageService: Error deleting custom scenario from cloud: $e');
    }
  }

  Future<List<Scenario>> resetToDefaultScenarios() async {
    final prefs = await SharedPreferences.getInstance();
    final normalized = curatedScenarios
        .map((s) => s.copyWith(category: normalizeCategoryLabel(s.category)))
        .toList();
    final String data = json.encode(normalized.map((s) => s.toJson()).toList());
    await prefs.setString(_scenariosKey, data);
    return normalized;
  }

  // ---------------------------------------------------------------------------
  // HISTORY LOGS (SIMULATION REPORTS - ONLY FOR LOGGED-IN USERS)
  // ---------------------------------------------------------------------------

  Future<List<HistoryLog>> loadHistory() async {
    final userId = _currentAuthUserId;
    if (userId == null) return [];

    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString('$_historyKeyPrefix$userId');
    List<HistoryLog> localLogs = [];

    if (data != null && data.isNotEmpty) {
      try {
        final List<dynamic> decoded = json.decode(data);
        localLogs = decoded
            .map((e) => HistoryLog.fromJson(e as Map<String, dynamic>))
            .toList();
      } catch (e) {
        localLogs = [];
      }
    }

    try {
      final cloudLogs = await _cloud.fetchHistory(userId);
      if (cloudLogs.isNotEmpty) {
        await saveHistory(cloudLogs);
        return cloudLogs;
      }
    } catch (e) {
      debugPrint('StorageService: Error fetching history from cloud: $e');
    }

    return localLogs;
  }

  Future<void> saveHistory(List<HistoryLog> list) async {
    final userId = _currentAuthUserId;
    if (userId == null) return;
    final prefs = await SharedPreferences.getInstance();
    final String data = json.encode(list.map((l) => l.toJson()).toList());
    await prefs.setString('$_historyKeyPrefix$userId', data);
  }

  Future<void> saveHistoryLogToCloud(HistoryLog log) async {
    final userId = _currentAuthUserId;
    if (userId == null) return;
    try {
      await _cloud.saveHistoryLog(userId, log);
      await _cloud.recordUserActivity(userId);
    } catch (e) {
      debugPrint('StorageService: Error syncing history log to cloud: $e');
    }
  }

  Future<void> deleteHistoryLogFromCloud(int logId) async {
    final userId = _currentAuthUserId;
    if (userId == null) return;
    try {
      await _cloud.deleteHistoryLog(userId, logId);
    } catch (e) {
      debugPrint('StorageService: Error deleting history log from cloud: $e');
    }
  }

  Future<void> clearAllHistoryFromCloud() async {
    final userId = _currentAuthUserId;
    if (userId == null) return;
    try {
      await _cloud.clearAllHistory(userId);
    } catch (e) {
      debugPrint('StorageService: Error clearing all history from cloud: $e');
    }
  }
}
