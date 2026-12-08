import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/scam_guide.dart';
import '../services/cloud_sync_service.dart';

class ScamGuideProvider with ChangeNotifier {
  static const String _cacheKey = 'safestep_scam_guides';
  final CloudSyncService _cloud = CloudSyncService.instance;

  List<ScamDetail> _guides = [];
  bool _isLoading = false;

  bool get isLoading => _isLoading;

  List<ScamDetail> get allGuides => _guides;

  List<ScamDetail> get scamTypes => _guides
      .where((g) => g.isActive && g.sectionType == 'scam_type')
      .toList()
    ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));

  List<ScamDetail> get communicationGuides => _guides
      .where((g) => g.isActive && g.sectionType == 'communication_guide')
      .toList()
    ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));

  Future<void> loadGuides() async {
    _isLoading = true;
    notifyListeners();

    // Load local cache first for instant offline/startup rendering
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_cacheKey);
      if (raw != null && raw.isNotEmpty) {
        final List<dynamic> decoded = json.decode(raw);
        _guides = decoded
            .map((e) => ScamDetail.fromJson(e as Map<String, dynamic>))
            .toList();
      }
    } catch (e) {
      debugPrint('ScamGuideProvider: Cache load error: $e');
    }

    // Fetch latest from Supabase
    try {
      final cloudGuides = await _cloud.fetchScamGuides();
      if (cloudGuides.isNotEmpty) {
        _guides = cloudGuides;
        await _saveCache();
      }
    } catch (e) {
      debugPrint('ScamGuideProvider: Cloud fetch error: $e');
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<bool> updateGuideSection({
    required ScamDetail guide,
    required String fieldKey,
    required List<String> items,
  }) async {
    final updated = switch (fieldKey) {
      'how_it_works' => guide.copyWith(howItWorks: items),
      'warning_signs' => guide.copyWith(warningSigns: items),
      'what_to_do' => guide.copyWith(whatToDo: items),
      'if_already_scammed' => guide.copyWith(ifAlreadyScammed: items),
      'reporting_contacts' => guide.copyWith(reportingContacts: items),
      _ => null,
    };
    if (updated == null) return false;

    final idx = _guides.indexWhere((g) =>
        (guide.id != null && g.id == guide.id) || g.title == guide.title);
    if (idx >= 0) {
      _guides = [..._guides]..[idx] = updated;
      notifyListeners();
      await _saveCache();
    }

    return _cloud.updateScamGuideSection(
      guideId: guide.id,
      guideTitle: guide.title,
      columnName: fieldKey,
      items: items,
    );
  }

  Future<void> _saveCache() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final encoded = json.encode(_guides.map((g) => g.toJson()).toList());
      await prefs.setString(_cacheKey, encoded);
    } catch (e) {
      debugPrint('ScamGuideProvider: Cache save error: $e');
    }
  }
}
