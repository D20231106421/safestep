import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../app_theme.dart';
import '../models/scam_guide.dart';
import '../providers/auth_provider.dart';
import '../providers/guide_news_provider.dart';
import '../providers/guide_video_provider.dart';
import '../providers/scam_guide_provider.dart';
import '../widgets/custom_text_field.dart';
import '../widgets/glass_app_bar.dart';
import '../widgets/glass_card.dart';

class ScamDetailView extends StatefulWidget {
  final ScamDetail scamDetail;

  const ScamDetailView({super.key, required this.scamDetail});

  @override
  State<ScamDetailView> createState() => _ScamDetailViewState();
}

class _ScamDetailViewState extends State<ScamDetailView> {
  int _selectedTabIndex = 0;
  final ScrollController _tabScrollController = ScrollController();

  (Color, Color) _getThemeBadgeColors(BuildContext context, Color themeColor) {
    if (themeColor == AppColors.rose) {
      return (AppColors.roseBadgeBgOf(context), AppColors.roseBadgeTextOf(context));
    } else if (themeColor == AppColors.amber) {
      return (AppColors.amberBadgeBgOf(context), AppColors.amberBadgeTextOf(context));
    } else if (themeColor == AppColors.indigo) {
      return (AppColors.indigoBadgeBgOf(context), AppColors.indigoBadgeTextOf(context));
    } else if (themeColor == AppColors.cyan) {
      return (AppColors.cyanBadgeBgOf(context), AppColors.cyanBadgeTextOf(context));
    } else if (themeColor == AppColors.emerald) {
      return (AppColors.emeraldBadgeBgOf(context), AppColors.emeraldBadgeTextOf(context));
    }
    return (AppColors.mutedBadgeBgOf(context), AppColors.mutedBadgeTextOf(context));
  }

  Future<void> _launchExternalUrl(String url) async {
    final uri = Uri.parse(url);
    try {
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!launched) {
        final fallbackLaunched = await launchUrl(
          uri,
          mode: LaunchMode.platformDefault,
        );
        if (!fallbackLaunched && mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Tidak dapat membuka pautan YouTube.')),
          );
        }
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Tidak dapat membuka pautan YouTube.')),
        );
      }
    }
  }


  ScamDetail _currentScam(BuildContext context) {
    final guideProv = Provider.of<ScamGuideProvider>(context);
    final initial = widget.scamDetail;
    for (final g in guideProv.allGuides) {
      if ((initial.id != null && g.id == initial.id) ||
          g.title == initial.title) {
        return g;
      }
    }
    return initial;
  }

  List<_TabConfig> _buildTabs(BuildContext context) {
    final scam = _currentScam(context);
    final auth = Provider.of<AuthProvider>(context);
    final videoProv = Provider.of<GuideVideoProvider>(context);
    final override = videoProv.getVideoForGuide(scam.title);
    final effectiveVideoId = override?.youtubeVideoId ?? scam.youtubeVideoId;
    final effectiveVideoTitle =
        override?.youtubeVideoTitle ?? scam.youtubeVideoTitle;
    final tabs = <_TabConfig>[];

    // 1. YouTube Video Tab (shown if video exists or user is Admin)
    if ((effectiveVideoId != null && effectiveVideoId.isNotEmpty) ||
        auth.isAdmin) {
      tabs.add(
        _TabConfig(
          label: 'Video',
          icon: LucideIcons.playCircle,
          color: AppColors.emerald,
          builder: (ctx) => _buildVideoContent(
            ctx,
            videoId: effectiveVideoId,
            videoTitle: effectiveVideoTitle,
            isAdmin: auth.isAdmin,
            hasOverride: override != null,
          ),
        ),
      );
    }

    // 2. Berita Terkini Tab (shows up to 3 latest news for this topic)
    tabs.add(
      _TabConfig(
        label: 'Berita Terkini',
        icon: LucideIcons.newspaper,
        color: AppColors.emerald,
        builder: (ctx) => _buildNewsContent(ctx),
      ),
    );

    // 3. Cara Ia Berlaku (Original)
    tabs.add(
      _TabConfig(
        label: 'Cara Berlaku',
        icon: LucideIcons.workflow,
        color: AppColors.emerald,
        builder: (ctx) => _buildDetailSection(
          ctx,
          scam: scam,
          fieldKey: 'how_it_works',
          title: 'CARA IA BERLAKU',
          icon: LucideIcons.workflow,
          color: AppColors.emerald,
          items: scam.howItWorks,
          bulletIcon: LucideIcons.chevronRight,
          bulletColor: AppColors.emerald,
        ),
      ),
    );

    // 4. Tanda Amaran (Original)
    tabs.add(
      _TabConfig(
        label: 'Tanda Amaran',
        icon: LucideIcons.alertTriangle,
        color: AppColors.emerald,
        builder: (ctx) => _buildDetailSection(
          ctx,
          scam: scam,
          fieldKey: 'warning_signs',
          title: 'TANDA AMARAN',
          icon: LucideIcons.alertTriangle,
          color: AppColors.emerald,
          items: scam.warningSigns,
          bulletIcon: LucideIcons.alertCircle,
          bulletColor: AppColors.emerald,
        ),
      ),
    );

    // 5. Langkah Pencegahan (Original)
    tabs.add(
      _TabConfig(
        label: 'Pencegahan',
        icon: LucideIcons.shieldCheck,
        color: AppColors.emerald,
        builder: (ctx) => _buildDetailSection(
          ctx,
          scam: scam,
          fieldKey: 'what_to_do',
          title: 'LANGKAH PENCEGAHAN',
          icon: LucideIcons.shieldCheck,
          color: AppColors.emerald,
          items: scam.whatToDo,
          bulletIcon: LucideIcons.checkCircle,
          bulletColor: AppColors.emerald,
        ),
      ),
    );

    // 6. Jika Sudah Terkena (Original)
    tabs.add(
      _TabConfig(
        label: 'Jika Terkena',
        icon: LucideIcons.alertOctagon,
        color: AppColors.emerald,
        builder: (ctx) => _buildDetailSection(
          ctx,
          scam: scam,
          fieldKey: 'if_already_scammed',
          title: 'JIKA SUDAH TERKENA',
          icon: LucideIcons.alertOctagon,
          color: AppColors.emerald,
          items: scam.ifAlreadyScammed,
          bulletIcon: LucideIcons.xCircle,
          bulletColor: AppColors.emerald,
        ),
      ),
    );

    // 7. Saluran Bantuan / Laporan (Original)
    tabs.add(
      _TabConfig(
        label: 'Saluran Bantuan',
        icon: LucideIcons.phoneCall,
        color: AppColors.emerald,
        builder: (ctx) => _buildDetailSection(
          ctx,
          scam: scam,
          fieldKey: 'reporting_contacts',
          title: 'SALURAN BANTUAN / LAPORAN',
          icon: LucideIcons.phoneCall,
          color: AppColors.emerald,
          items: scam.reportingContacts,
          bulletIcon: LucideIcons.helpCircle,
          bulletColor: AppColors.emerald,
        ),
      ),
    );

    return tabs;
  }

  @override
  Widget build(BuildContext context) {
    final (badgeBg, badgeText) = _getThemeBadgeColors(context, widget.scamDetail.themeColor);
    final tabs = _buildTabs(context);

    // Ensure selected tab is within bounds
    final currentIndex = _selectedTabIndex.clamp(0, tabs.length - 1);
    final activeTab = tabs[currentIndex];

    return Scaffold(
      backgroundColor: AppColors.canvasOf(context),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Original Header with back button
            DarkPageHeader(
              title: 'Penjelasan Terperinci',
              subtitle: null,
              onBack: () => Navigator.pop(context),
            ),

            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                children: [
                  // Icon and Title Header Card (Original)
                  GlassCard(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: badgeBg,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(
                                widget.scamDetail.icon,
                                color: badgeText,
                                size: 24,
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Text(
                                widget.scamDetail.title,
                                style: TextStyle(
                                  color: AppColors.textPrimaryOf(context),
                                  fontSize: 14,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Text(
                          widget.scamDetail.definition,
                          style: TextStyle(
                            color: AppColors.textPrimaryOf(context),
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Horizontal Scrollable Tab Bar (Option B)
                  SingleChildScrollView(
                    controller: _tabScrollController,
                    scrollDirection: Axis.horizontal,
                    physics: const BouncingScrollPhysics(),
                    child: Row(
                      children: List.generate(tabs.length, (index) {
                        final tab = tabs[index];
                        final isSelected = index == currentIndex;

                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: InkWell(
                            onTap: () {
                              setState(() {
                                _selectedTabIndex = index;
                              });
                            },
                            borderRadius: BorderRadius.circular(20),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? AppColors.emerald.withValues(alpha: 0.2)
                                    : AppColors.cardFillOf(context).withValues(alpha: 0.5),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: isSelected
                                      ? AppColors.emerald
                                      : AppColors.surfaceBorderOf(context),
                                  width: isSelected ? 1.5 : 1.0,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    tab.icon,
                                    size: 14,
                                    color: isSelected
                                        ? AppColors.emerald
                                        : AppColors.textMutedOf(context),
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    tab.label,
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                                      color: isSelected
                                          ? AppColors.emerald
                                          : AppColors.textMutedOf(context),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      }),
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Active Tab Content Display Card
                  GlassCard(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        activeTab.builder(context),

                        // Next Tab Button
                        if (currentIndex < tabs.length - 1) ...[
                          const SizedBox(height: 18),
                          Align(
                            alignment: Alignment.centerRight,
                            child: TextButton.icon(
                              onPressed: () {
                                setState(() {
                                  _selectedTabIndex = currentIndex + 1;
                                });
                              },
                              style: TextButton.styleFrom(
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                  side: BorderSide(
                                    color: AppColors.emerald.withValues(alpha: 0.4),
                                  ),
                                ),
                              ),
                              icon: Text(
                                'Seterusnya: ${tabs[currentIndex + 1].label}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.emerald,
                                ),
                              ),
                              label: const Icon(
                                LucideIcons.arrowRight,
                                size: 14,
                                color: AppColors.emerald,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // YouTube Video Card Content
  Widget _buildVideoContent(
    BuildContext context, {
    required String? videoId,
    required String? videoTitle,
    required bool isAdmin,
    required bool hasOverride,
  }) {
    if (videoId == null || videoId.isEmpty) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(LucideIcons.video, color: AppColors.emerald, size: 14),
              SizedBox(width: 6),
              Text(
                'VIDEO PENERANGAN RINGKAS',
                style: TextStyle(
                  color: AppColors.emerald,
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.8,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'Tiada video YouTube ditetapkan untuk panduan ini.',
            style: TextStyle(
              color: AppColors.textSecondaryOf(context),
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
          if (isAdmin) ...[
            const SizedBox(height: 12),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF106452),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              onPressed: () => _showManageVideoDialog(
                context,
                currentVideoId: null,
                currentVideoTitle: null,
                hasOverride: false,
              ),
              icon: const Icon(LucideIcons.plus, size: 16),
              label: const Text(
                'Tambah Video YouTube',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
              ),
            ),
          ],
        ],
      );
    }

    final displayTitle = videoTitle ?? 'Video Penerangan Scammer';
    final thumbnailUrl = 'https://img.youtube.com/vi/$videoId/hqdefault.jpg';
    final videoUrl = 'https://www.youtube.com/watch?v=$videoId';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(LucideIcons.video, color: AppColors.emerald, size: 14),
            const SizedBox(width: 6),
            const Expanded(
              child: Text(
                'VIDEO PENERANGAN RINGKAS',
                style: TextStyle(
                  color: AppColors.emerald,
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.8,
                ),
              ),
            ),
            if (isAdmin)
              TextButton.icon(
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.textPrimaryOf(context),
                ),
                onPressed: () => _showManageVideoDialog(
                  context,
                  currentVideoId: videoId,
                  currentVideoTitle: displayTitle,
                  hasOverride: hasOverride,
                ),
                icon: const Icon(LucideIcons.pencil, size: 13),
                label: const Text(
                  'Edit',
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800),
                ),
              ),
          ],
        ),
        const SizedBox(height: 12),
        InkWell(
          onTap: () => _launchExternalUrl(videoUrl),
          borderRadius: BorderRadius.circular(14),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.emerald.withValues(alpha: 0.3)),
              color: AppColors.cardFillOf(context),
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Stack(
                  alignment: Alignment.center,
                  children: [
                    AspectRatio(
                      aspectRatio: 16 / 9,
                      child: Image.network(
                        thumbnailUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) => Container(
                          color: AppColors.cardFillOf(context),
                          child: Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  LucideIcons.playCircle,
                                  size: 40,
                                  color: AppColors.rose,
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'Tekan untuk tonton di YouTube',
                                  style: TextStyle(
                                    color: AppColors.textMutedOf(context),
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.red.withValues(alpha: 0.85),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.4),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: const Icon(
                        LucideIcons.play,
                        color: Colors.white,
                        size: 26,
                      ),
                    ),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              displayTitle,
                              style: TextStyle(
                                color: AppColors.textPrimaryOf(context),
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Sentuh untuk tonton di YouTube',
                              style: TextStyle(
                                color: AppColors.textMutedOf(context),
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Icon(
                        LucideIcons.externalLink,
                        size: 16,
                        color: AppColors.rose,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // Berita Terkini Content (3 latest news for this topic)
  Widget _buildNewsContent(BuildContext context) {
    final scam = widget.scamDetail;
    final auth = Provider.of<AuthProvider>(context);
    final newsProv = Provider.of<GuideNewsProvider>(context);
    final newsList = newsProv.getLatestNewsForGuide(scam.title, limit: 3);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(LucideIcons.newspaper, color: AppColors.emerald, size: 14),
            const SizedBox(width: 6),
            const Expanded(
              child: Text(
                'BERITA TERKINI',
                style: TextStyle(
                  color: AppColors.emerald,
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.8,
                ),
              ),
            ),
            if (auth.isAdmin)
              TextButton.icon(
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.textPrimaryOf(context),
                ),
                onPressed: () => _showNewsEditorDialog(context),
                icon: const Icon(LucideIcons.plus, size: 14),
                label: const Text(
                  'Tambah Berita',
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800),
                ),
              ),
          ],
        ),
        const SizedBox(height: 10),
        if (newsProv.isLoading && newsList.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 24),
            child: Center(
              child: CircularProgressIndicator(
                color: AppColors.emerald,
                strokeWidth: 2.5,
              ),
            ),
          )
        else if (newsList.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.canvasOf(context),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.surfaceBorderOf(context)),
            ),
            child: Text(
              auth.isAdmin
                  ? 'Belum ada berita untuk topik ini. Tekan "Tambah Berita" untuk memuat naik berita terkini.'
                  : 'Belum ada berita terkini untuk topik ini buat masa sekarang.',
              style: TextStyle(
                color: AppColors.textSecondaryOf(context),
                fontSize: 11.5,
                fontWeight: FontWeight.w500,
                height: 1.4,
              ),
            ),
          )
        else
          Column(
            children: List.generate(newsList.length, (index) {
              final item = newsList[index];
              return Column(
                children: [
                  if (index > 0)
                    Divider(
                      height: 18,
                      color: AppColors.surfaceBorderOf(context),
                    ),
                  InkWell(
                    onTap: () => _launchExternalUrl(item.articleUrl),
                    borderRadius: BorderRadius.circular(10),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Thumbnail picture on the left
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Container(
                              width: 108,
                              height: 72,
                              color: AppColors.cardFillOf(context),
                              child: item.imageUrl.trim().isNotEmpty
                                  ? Image.network(
                                      item.imageUrl.trim(),
                                      width: 108,
                                      height: 72,
                                      fit: BoxFit.cover,
                                      headers: kIsWeb
                                          ? null
                                          : const {
                                              'User-Agent': 'Mozilla/5.0',
                                            },
                                      loadingBuilder: (context, child, progress) {
                                        if (progress == null) return child;
                                        return Center(
                                          child: SizedBox(
                                            width: 18,
                                            height: 18,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                              color: AppColors.textMutedOf(
                                                  context),
                                            ),
                                          ),
                                        );
                                      },
                                      errorBuilder: (_, __, ___) => Center(
                                        child: Icon(
                                          LucideIcons.newspaper,
                                          size: 24,
                                          color: AppColors.textMutedOf(context),
                                        ),
                                      ),
                                    )
                                  : Center(
                                      child: Icon(
                                        LucideIcons.newspaper,
                                        size: 24,
                                        color: AppColors.textMutedOf(context),
                                      ),
                                    ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          // Date & Title on the right
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item.newsDate,
                                  style: TextStyle(
                                    color: AppColors.textMutedOf(context),
                                    fontSize: 9.5,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                const SizedBox(height: 5),
                                Text(
                                  item.title,
                                  maxLines: 3,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: AppColors.textPrimaryOf(context),
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w800,
                                    height: 1.3,
                                  ),
                                ),
                                if (auth.isAdmin) ...[
                                  const SizedBox(height: 4),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.end,
                                    children: [
                                      InkWell(
                                        onTap: () => _showNewsEditorDialog(
                                          context,
                                          existing: item,
                                        ),
                                        child: Padding(
                                          padding: const EdgeInsets.all(4),
                                          child: Icon(
                                            LucideIcons.pencil,
                                            size: 13,
                                            color: AppColors.textPrimaryOf(
                                                context),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      InkWell(
                                        onTap: () => _confirmDeleteNews(
                                          context,
                                          item,
                                        ),
                                        child: const Padding(
                                          padding: EdgeInsets.all(4),
                                          child: Icon(
                                            LucideIcons.trash2,
                                            size: 13,
                                            color: AppColors.rose,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              );
            }),
          ),
      ],
    );
  }

  Future<void> _confirmDeleteNews(
      BuildContext context, GuideNewsItem item) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          'Padam Berita?',
          style: TextStyle(
            color: AppColors.textPrimaryOf(context),
            fontWeight: FontWeight.w900,
            fontSize: 14,
          ),
        ),
        content: Text(
          'Berita "${item.title}" akan dipadamkan.',
          style: TextStyle(
            color: AppColors.textSecondaryOf(context),
            fontSize: 11.5,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(
              'Batal',
              style: TextStyle(color: AppColors.textMutedOf(context)),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.rose,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Padam'),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      await Provider.of<GuideNewsProvider>(context, listen: false)
          .deleteNews(item.id);
    }
  }

  Future<void> _showNewsEditorDialog(
    BuildContext context, {
    GuideNewsItem? existing,
  }) async {
    final titleCtrl = TextEditingController(text: existing?.title ?? '');
    final dateCtrl = TextEditingController(text: existing?.newsDate ?? '');
    final imageCtrl = TextEditingController(text: existing?.imageUrl ?? '');
    final urlCtrl = TextEditingController(text: existing?.articleUrl ?? '');
    String? errorMsg;

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text(
            existing == null ? 'Tambah Berita Terkini' : 'Edit Berita Terkini',
            style: TextStyle(
              color: AppColors.textPrimaryOf(context),
              fontWeight: FontWeight.w900,
              fontSize: 14,
            ),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Topik: ${widget.scamDetail.title}',
                  style: const TextStyle(
                    color: AppColors.emerald,
                    fontSize: 10.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 10),
                CustomTextField(
                  controller: titleCtrl,
                  hintText: 'Tajuk Berita (cth: Mangsa rugi RM50,000...)',
                ),
                const SizedBox(height: 10),
                CustomTextField(
                  controller: dateCtrl,
                  hintText: 'Tarikh Berita (cth: Nov 27, 2026)',
                ),
                const SizedBox(height: 10),
                CustomTextField(
                  controller: imageCtrl,
                  hintText: 'URL Gambar Berita (https://...)',
                ),
                const SizedBox(height: 10),
                CustomTextField(
                  controller: urlCtrl,
                  hintText: 'URL Artikel (cth: https://www.bharian.com.my/...)',
                ),
                if (errorMsg != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    errorMsg!,
                    style: const TextStyle(
                      color: AppColors.rose,
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(
                'Batal',
                style: TextStyle(color: AppColors.textMutedOf(context)),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF106452),
                foregroundColor: Colors.white,
              ),
              onPressed: () async {
                if (titleCtrl.text.trim().isEmpty ||
                    dateCtrl.text.trim().isEmpty ||
                    urlCtrl.text.trim().isEmpty) {
                  setDialogState(() {
                    errorMsg = 'Sila isi tajuk, tarikh, dan URL berita.';
                  });
                  return;
                }
                final auth = Provider.of<AuthProvider>(context, listen: false);
                final newsProv =
                    Provider.of<GuideNewsProvider>(context, listen: false);
                final bool ok;
                if (existing == null) {
                  ok = await newsProv.addNews(
                    guideTitle: widget.scamDetail.title,
                    title: titleCtrl.text,
                    newsDate: dateCtrl.text,
                    imageUrl: imageCtrl.text,
                    articleUrl: urlCtrl.text,
                    adminUserId: auth.currentUser?.id,
                  );
                } else {
                  ok = await newsProv.updateNews(
                    existing: existing,
                    title: titleCtrl.text,
                    newsDate: dateCtrl.text,
                    imageUrl: imageCtrl.text,
                    articleUrl: urlCtrl.text,
                  );
                }
                if (!ok) {
                  setDialogState(() {
                    errorMsg = 'Gagal menyimpan berita. Sila semak sambungan.';
                  });
                  return;
                }
                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: const Text(
                'Simpan',
                style: TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
          ],
        ),
      ),
    );
    titleCtrl.dispose();
    dateCtrl.dispose();
    imageCtrl.dispose();
    urlCtrl.dispose();
  }

  // Original Detail Section Generator (preserves all original texts and structures)
  Widget _buildDetailSection(
    BuildContext context, {
    required ScamDetail scam,
    required String fieldKey,
    required String title,
    required IconData icon,
    Color color = AppColors.emerald,
    required List<String> items,
    IconData bulletIcon = LucideIcons.playCircle,
    Color? bulletColor,
  }) {
    const activeColor = AppColors.emerald;
    final activeBulletColor = bulletColor ?? AppColors.emerald;
    final auth = Provider.of<AuthProvider>(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, color: activeColor, size: 14),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  color: activeColor,
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.8,
                ),
              ),
            ),
            if (auth.isAdmin)
              TextButton.icon(
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.textPrimaryOf(context),
                ),
                onPressed: () => _showEditSectionDialog(
                  context,
                  scam: scam,
                  sectionTitle: title,
                  fieldKey: fieldKey,
                  currentItems: items,
                ),
                icon: const Icon(LucideIcons.pencil, size: 13),
                label: const Text(
                  'Edit',
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800),
                ),
              ),
          ],
        ),
        const SizedBox(height: 12),
        ...items.map((item) => Padding(
              padding: const EdgeInsets.only(bottom: 10, left: 4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 3),
                    child: Icon(
                      bulletIcon,
                      color: activeBulletColor,
                      size: 11,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      item,
                      style: TextStyle(
                        color: AppColors.textPrimaryOf(context),
                        fontSize: 12,
                        height: 1.45,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            )),
      ],
    );
  }

  Future<void> _showEditSectionDialog(
    BuildContext context, {
    required ScamDetail scam,
    required String sectionTitle,
    required String fieldKey,
    required List<String> currentItems,
  }) async {
    final itemsCtrl = TextEditingController(text: currentItems.join('\n'));
    String? errorMsg;

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text(
            'Edit $sectionTitle',
            style: TextStyle(
              color: AppColors.textPrimaryOf(context),
              fontWeight: FontWeight.w900,
              fontSize: 14,
            ),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Masukkan satu perkara setiap baris.',
                  style: TextStyle(
                    color: AppColors.textSecondaryOf(context),
                    fontSize: 11,
                  ),
                ),
                const SizedBox(height: 10),
                CustomTextField(
                  controller: itemsCtrl,
                  hintText: 'Satu perkara setiap baris...',
                  maxLines: 8,
                ),
                if (errorMsg != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    errorMsg!,
                    style: const TextStyle(
                      color: AppColors.rose,
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(
                'Batal',
                style: TextStyle(color: AppColors.textMutedOf(context)),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF106452),
                foregroundColor: Colors.white,
              ),
              onPressed: () async {
                final parsed = itemsCtrl.text
                    .split('\n')
                    .map((line) => line.trim())
                    .where((line) => line.isNotEmpty)
                    .toList();
                if (parsed.isEmpty) {
                  setDialogState(() {
                    errorMsg = 'Sila masukkan sekurang-kurangnya satu perkara.';
                  });
                  return;
                }
                final ok = await Provider.of<ScamGuideProvider>(
                  context,
                  listen: false,
                ).updateGuideSection(
                  guide: scam,
                  fieldKey: fieldKey,
                  items: parsed,
                );
                if (ctx.mounted) Navigator.pop(ctx);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        ok
                            ? 'Kandungan "$sectionTitle" dikemas kini.'
                            : 'Kandungan disimpan secara tempatan (gagal segerak ke awan).',
                      ),
                    ),
                  );
                }
              },
              child: const Text('Simpan'),
            ),
          ],
        ),
      ),
    );
    itemsCtrl.dispose();
  }

  Future<void> _showManageVideoDialog(
    BuildContext context, {
    required String? currentVideoId,
    required String? currentVideoTitle,
    required bool hasOverride,
  }) async {
    final urlCtrl = TextEditingController(
      text: currentVideoId != null
          ? 'https://www.youtube.com/watch?v=$currentVideoId'
          : '',
    );
    final titleCtrl = TextEditingController(text: currentVideoTitle ?? '');
    String? errorMsg;

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text(
            'Urus Video YouTube',
            style: TextStyle(
              color: AppColors.textPrimaryOf(context),
              fontWeight: FontWeight.w900,
              fontSize: 14,
            ),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Masukkan pautan YouTube atau ID Video (11 aksara) untuk "${widget.scamDetail.title}".',
                  style: TextStyle(
                    color: AppColors.textSecondaryOf(context),
                    fontSize: 11,
                  ),
                ),
                const SizedBox(height: 12),
                CustomTextField(
                  controller: urlCtrl,
                  hintText: 'https://www.youtube.com/watch?v=...',
                ),
                const SizedBox(height: 10),
                CustomTextField(
                  controller: titleCtrl,
                  hintText: 'Tajuk Video (pilihan)',
                ),
                if (errorMsg != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    errorMsg!,
                    style: const TextStyle(
                      color: AppColors.rose,
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ],
            ),
          ),
          actions: [
            if (hasOverride)
              TextButton(
                onPressed: () async {
                  await Provider.of<GuideVideoProvider>(context, listen: false)
                      .removeVideoOverride(widget.scamDetail.title);
                  if (ctx.mounted) Navigator.pop(ctx);
                },
                child: const Text(
                  'Set Semula',
                  style: TextStyle(color: AppColors.rose),
                ),
              ),
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(
                'Batal',
                style: TextStyle(color: AppColors.textMutedOf(context)),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF106452),
                foregroundColor: Colors.white,
              ),
              onPressed: () async {
                final auth = Provider.of<AuthProvider>(context, listen: false);
                final videoProv =
                    Provider.of<GuideVideoProvider>(context, listen: false);
                final ok = await videoProv.saveVideo(
                  guideTitle: widget.scamDetail.title,
                  youtubeInput: urlCtrl.text,
                  videoTitle: titleCtrl.text,
                  adminUserId: auth.currentUser?.id,
                );
                if (!ok) {
                  setDialogState(() {
                    errorMsg = 'Pautan atau ID YouTube tidak sah.';
                  });
                  return;
                }
                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: const Text(
                'Simpan',
                style: TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
          ],
        ),
      ),
    );
    urlCtrl.dispose();
    titleCtrl.dispose();
  }
}

class _TabConfig {
  final String label;
  final IconData icon;
  final Color color;
  final WidgetBuilder builder;

  const _TabConfig({
    required this.label,
    required this.icon,
    required this.color,
    required this.builder,
  });
}
