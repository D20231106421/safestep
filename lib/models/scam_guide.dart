import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../app_theme.dart';

class ScamDetail {
  final int? id;
  final String title;
  final String sectionType; // 'scam_type' | 'communication_guide'
  final int sortOrder;
  final bool isActive;
  final String iconKey;
  final String themeColorKey;
  final String definition;
  final List<String> howItWorks;
  final List<String> warningSigns;
  final List<String> whatToDo;
  final List<String> ifAlreadyScammed;
  final List<String> reportingContacts;
  final IconData icon;
  final Color themeColor;

  // Media & Situation Example Fields
  final String? youtubeVideoId;
  final String? youtubeVideoTitle;
  final String? exampleImagePath;
  final String? exampleSender;
  final String? exampleMessage;
  final String? exampleWarningNotes;

  const ScamDetail({
    this.id,
    required this.title,
    this.sectionType = 'scam_type',
    this.sortOrder = 0,
    this.isActive = true,
    this.iconKey = 'shield_alert',
    this.themeColorKey = 'muted',
    required this.definition,
    required this.howItWorks,
    required this.warningSigns,
    required this.whatToDo,
    required this.ifAlreadyScammed,
    required this.reportingContacts,
    required this.icon,
    required this.themeColor,
    this.youtubeVideoId,
    this.youtubeVideoTitle,
    this.exampleImagePath,
    this.exampleSender,
    this.exampleMessage,
    this.exampleWarningNotes,
  });

  static IconData iconFromKey(String? key) {
    switch (key) {
      case 'mail':
        return LucideIcons.mail;
      case 'user_check':
        return LucideIcons.userCheck;
      case 'monitor_play':
        return LucideIcons.monitorPlay;
      case 'gift':
        return LucideIcons.gift;
      case 'users':
        return LucideIcons.users;
      case 'message_square':
        return LucideIcons.messageSquare;
      case 'smartphone':
        return LucideIcons.smartphone;
      case 'phone_call':
        return LucideIcons.phoneCall;
      default:
        return LucideIcons.shieldAlert;
    }
  }

  static Color colorFromKey(String? key) {
    switch (key) {
      case 'rose':
        return AppColors.rose;
      case 'amber':
        return AppColors.amber;
      case 'indigo':
        return AppColors.indigo;
      case 'cyan':
        return AppColors.cyan;
      case 'emerald':
        return AppColors.emerald;
      default:
        return AppColors.mutedBadgeBgDark;
    }
  }

  ScamDetail copyWith({
    List<String>? howItWorks,
    List<String>? warningSigns,
    List<String>? whatToDo,
    List<String>? ifAlreadyScammed,
    List<String>? reportingContacts,
  }) {
    return ScamDetail(
      id: id,
      title: title,
      sectionType: sectionType,
      sortOrder: sortOrder,
      isActive: isActive,
      iconKey: iconKey,
      themeColorKey: themeColorKey,
      definition: definition,
      howItWorks: howItWorks ?? this.howItWorks,
      warningSigns: warningSigns ?? this.warningSigns,
      whatToDo: whatToDo ?? this.whatToDo,
      ifAlreadyScammed: ifAlreadyScammed ?? this.ifAlreadyScammed,
      reportingContacts: reportingContacts ?? this.reportingContacts,
      icon: icon,
      themeColor: themeColor,
      youtubeVideoId: youtubeVideoId,
      youtubeVideoTitle: youtubeVideoTitle,
      exampleImagePath: exampleImagePath,
      exampleSender: exampleSender,
      exampleMessage: exampleMessage,
      exampleWarningNotes: exampleWarningNotes,
    );
  }

  Map<String, dynamic> toJson() => {
        if (id != null) 'id': id,
        'title': title,
        'sectionType': sectionType,
        'sortOrder': sortOrder,
        'isActive': isActive,
        'iconKey': iconKey,
        'themeColorKey': themeColorKey,
        'definition': definition,
        'howItWorks': howItWorks,
        'warningSigns': warningSigns,
        'whatToDo': whatToDo,
        'ifAlreadyScammed': ifAlreadyScammed,
        'reportingContacts': reportingContacts,
        'youtubeVideoId': youtubeVideoId,
        'youtubeVideoTitle': youtubeVideoTitle,
        'exampleImagePath': exampleImagePath,
        'exampleSender': exampleSender,
        'exampleMessage': exampleMessage,
        'exampleWarningNotes': exampleWarningNotes,
      };

  factory ScamDetail.fromJson(Map<String, dynamic> json) {
    final iconKey = (json['iconKey'] ?? json['icon_key'] ?? 'shield_alert') as String;
    final themeColorKey = (json['themeColorKey'] ?? json['theme_color_key'] ?? 'muted') as String;

    List<String> parseList(dynamic val) {
      if (val is List) {
        return val.map((e) => e.toString()).toList();
      }
      return const [];
    }

    return ScamDetail(
      id: (json['id'] as num?)?.toInt(),
      title: (json['title'] as String?) ?? '',
      sectionType: (json['sectionType'] ?? json['section_type'] ?? 'scam_type') as String,
      sortOrder: ((json['sortOrder'] ?? json['sort_order']) as num?)?.toInt() ?? 0,
      isActive: (json['isActive'] ?? json['is_active'] ?? true) as bool,
      iconKey: iconKey,
      themeColorKey: themeColorKey,
      icon: iconFromKey(iconKey),
      themeColor: colorFromKey(themeColorKey),
      definition: (json['definition'] as String?) ?? '',
      howItWorks: parseList(json['howItWorks'] ?? json['how_it_works']),
      warningSigns: parseList(json['warningSigns'] ?? json['warning_signs']),
      whatToDo: parseList(json['whatToDo'] ?? json['what_to_do']),
      ifAlreadyScammed: parseList(json['ifAlreadyScammed'] ?? json['if_already_scammed']),
      reportingContacts: parseList(json['reportingContacts'] ?? json['reporting_contacts']),
      youtubeVideoId: (json['youtubeVideoId'] ?? json['youtube_video_id']) as String?,
      youtubeVideoTitle: (json['youtubeVideoTitle'] ?? json['youtube_video_title']) as String?,
      exampleImagePath: (json['exampleImagePath'] ?? json['example_image_path']) as String?,
      exampleSender: (json['exampleSender'] ?? json['example_sender']) as String?,
      exampleMessage: (json['exampleMessage'] ?? json['example_message']) as String?,
      exampleWarningNotes: (json['exampleWarningNotes'] ?? json['example_warning_notes']) as String?,
    );
  }
}
