import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/cloud_sync_service.dart';

class GuideVideoData {
  final String guideTitle;
  final String youtubeVideoId;
  final String youtubeVideoTitle;

  const GuideVideoData({
    required this.guideTitle,
    required this.youtubeVideoId,
    required this.youtubeVideoTitle,
  });

  Map<String, dynamic> toJson() => {
        'guideTitle': guideTitle,
        'youtubeVideoId': youtubeVideoId,
        'youtubeVideoTitle': youtubeVideoTitle,
      };

  factory GuideVideoData.fromJson(Map<String, dynamic> json) => GuideVideoData(
        guideTitle: json['guideTitle'] as String,
        youtubeVideoId: json['youtubeVideoId'] as String,
        youtubeVideoTitle: json['youtubeVideoTitle'] as String,
      );
}

class GuideVideoProvider with ChangeNotifier {
  static const String _cacheKey = 'safestep_guide_videos';
  final CloudSyncService _cloud = CloudSyncService.instance;

  final Map<String, GuideVideoData> _overrides = {};
  bool _isLoading = false;

  bool get isLoading => _isLoading;

  GuideVideoData? getVideoForGuide(String guideTitle) => _overrides[guideTitle];

  Future<void> loadVideos() async {
    _isLoading = true;
    notifyListeners();

    // Load local cache first
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_cacheKey);
      if (raw != null && raw.isNotEmpty) {
        final List<dynamic> decoded = json.decode(raw);
        for (final item in decoded) {
          final v = GuideVideoData.fromJson(item as Map<String, dynamic>);
          _overrides[v.guideTitle] = v;
        }
      }
    } catch (e) {
      debugPrint('GuideVideoProvider: Cache load error: $e');
    }

    // Fetch latest from Supabase
    try {
      final cloudVideos = await _cloud.fetchGuideVideos();
      if (cloudVideos.isNotEmpty) {
        _overrides.clear();
        for (final v in cloudVideos) {
          _overrides[v.guideTitle] = v;
        }
        await _saveCache();
      }
    } catch (e) {
      debugPrint('GuideVideoProvider: Cloud fetch error: $e');
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<bool> saveVideo({
    required String guideTitle,
    required String youtubeInput,
    required String videoTitle,
    String? adminUserId,
  }) async {
    final videoId = extractYoutubeId(youtubeInput);
    if (videoId == null || videoId.isEmpty) return false;

    final data = GuideVideoData(
      guideTitle: guideTitle,
      youtubeVideoId: videoId,
      youtubeVideoTitle: videoTitle.trim().isEmpty
          ? 'Video Panduan: $guideTitle'
          : videoTitle.trim(),
    );

    _overrides[guideTitle] = data;
    notifyListeners();
    await _saveCache();
    await _cloud.saveGuideVideo(data, adminUserId: adminUserId);
    return true;
  }

  Future<void> removeVideoOverride(String guideTitle) async {
    _overrides.remove(guideTitle);
    notifyListeners();
    await _saveCache();
    await _cloud.deleteGuideVideo(guideTitle);
  }

  Future<void> _saveCache() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final encoded =
          json.encode(_overrides.values.map((v) => v.toJson()).toList());
      await prefs.setString(_cacheKey, encoded);
    } catch (e) {
      debugPrint('GuideVideoProvider: Cache save error: $e');
    }
  }

  /// Extracts a YouTube video ID from a full URL (watch, youtu.be, shorts, embed)
  /// or returns the trimmed input if it already looks like an 11-char video ID.
  static String? extractYoutubeId(String input) {
    final trimmed = input.trim();
    if (trimmed.isEmpty) return null;

    // Raw video ID (11 chars alphanumeric + _ -)
    final rawIdRegex = RegExp(r'^[a-zA-Z0-9_-]{11}$');
    if (rawIdRegex.hasMatch(trimmed)) return trimmed;

    final uri = Uri.tryParse(trimmed);
    if (uri == null) return null;

    if (uri.host.contains('youtu.be') && uri.pathSegments.isNotEmpty) {
      return uri.pathSegments.first;
    }
    if (uri.queryParameters.containsKey('v')) {
      return uri.queryParameters['v'];
    }
    if (uri.pathSegments.contains('shorts') && uri.pathSegments.length >= 2) {
      final idx = uri.pathSegments.indexOf('shorts');
      if (idx + 1 < uri.pathSegments.length) return uri.pathSegments[idx + 1];
    }
    if (uri.pathSegments.contains('embed') && uri.pathSegments.length >= 2) {
      final idx = uri.pathSegments.indexOf('embed');
      if (idx + 1 < uri.pathSegments.length) return uri.pathSegments[idx + 1];
    }
    return null;
  }
}
