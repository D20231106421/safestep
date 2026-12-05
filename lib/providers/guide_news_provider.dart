import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/cloud_sync_service.dart';

class GuideNewsItem {
  final int id;
  final String guideTitle;
  final String title;
  final String newsDate;
  final String imageUrl;
  final String articleUrl;
  final DateTime createdAt;

  const GuideNewsItem({
    required this.id,
    required this.guideTitle,
    required this.title,
    required this.newsDate,
    required this.imageUrl,
    required this.articleUrl,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'guideTitle': guideTitle,
        'title': title,
        'newsDate': newsDate,
        'imageUrl': imageUrl,
        'articleUrl': articleUrl,
        'createdAt': createdAt.toIso8601String(),
      };

  factory GuideNewsItem.fromJson(Map<String, dynamic> json) => GuideNewsItem(
        id: (json['id'] as num).toInt(),
        guideTitle: json['guideTitle'] as String,
        title: json['title'] as String,
        newsDate: json['newsDate'] as String,
        imageUrl: json['imageUrl'] as String? ?? '',
        articleUrl: json['articleUrl'] as String,
        createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ??
            DateTime.now(),
      );
}

class GuideNewsProvider with ChangeNotifier {
  static const String _cacheKey = 'safestep_guide_news';
  final CloudSyncService _cloud = CloudSyncService.instance;

  List<GuideNewsItem> _items = [];
  bool _isLoading = false;

  bool get isLoading => _isLoading;

  /// Returns up to [limit] (default 3) latest news items for the given topic.
  List<GuideNewsItem> getLatestNewsForGuide(String guideTitle,
      {int limit = 3}) {
    final matching = _items
        .where((n) => n.guideTitle == guideTitle)
        .toList()
      ..sort((a, b) {
        final cmp = b.createdAt.compareTo(a.createdAt);
        return cmp != 0 ? cmp : b.id.compareTo(a.id);
      });
    return matching.take(limit).toList();
  }

  Future<void> loadNews() async {
    _isLoading = true;
    notifyListeners();

    // Load local cache first
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_cacheKey);
      if (raw != null && raw.isNotEmpty) {
        final List<dynamic> decoded = json.decode(raw);
        _items = decoded
            .map((e) => GuideNewsItem.fromJson(e as Map<String, dynamic>))
            .toList();
      }
    } catch (e) {
      debugPrint('GuideNewsProvider: Cache load error: $e');
    }

    // Fetch latest from Supabase
    try {
      final cloudNews = await _cloud.fetchGuideNews();
      _items = cloudNews;
      await _saveCache();
    } catch (e) {
      debugPrint('GuideNewsProvider: Cloud fetch error: $e');
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<bool> addNews({
    required String guideTitle,
    required String title,
    required String newsDate,
    required String imageUrl,
    required String articleUrl,
    String? adminUserId,
  }) async {
    final created = await _cloud.insertGuideNews(
      guideTitle: guideTitle,
      title: title.trim(),
      newsDate: newsDate.trim(),
      imageUrl: imageUrl.trim(),
      articleUrl: _normalizeUrl(articleUrl),
      adminUserId: adminUserId,
    );
    if (created == null) return false;

    _items.insert(0, created);
    notifyListeners();
    await _saveCache();
    return true;
  }

  Future<bool> updateNews({
    required GuideNewsItem existing,
    required String title,
    required String newsDate,
    required String imageUrl,
    required String articleUrl,
  }) async {
    final updated = GuideNewsItem(
      id: existing.id,
      guideTitle: existing.guideTitle,
      title: title.trim(),
      newsDate: newsDate.trim(),
      imageUrl: imageUrl.trim(),
      articleUrl: _normalizeUrl(articleUrl),
      createdAt: existing.createdAt,
    );

    final ok = await _cloud.updateGuideNews(updated);
    if (!ok) return false;

    final idx = _items.indexWhere((n) => n.id == existing.id);
    if (idx != -1) {
      _items[idx] = updated;
      notifyListeners();
      await _saveCache();
    }
    return true;
  }

  Future<void> deleteNews(int id) async {
    _items.removeWhere((n) => n.id == id);
    notifyListeners();
    await _saveCache();
    await _cloud.deleteGuideNews(id);
  }

  String _normalizeUrl(String url) {
    final trimmed = url.trim();
    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      return trimmed;
    }
    return 'https://$trimmed';
  }

  Future<void> _saveCache() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final encoded = json.encode(_items.map((n) => n.toJson()).toList());
      await prefs.setString(_cacheKey, encoded);
    } catch (e) {
      debugPrint('GuideNewsProvider: Cache save error: $e');
    }
  }
}
