import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';
import '../app_theme.dart';
import '../models/scam_guide.dart';
import '../providers/game_provider.dart';
import '../providers/scam_guide_provider.dart';
import '../widgets/glass_app_bar.dart';
import '../widgets/glass_card.dart';
import 'scam_detail_view.dart';

class TrendsView extends StatelessWidget {
  const TrendsView({super.key});

  @override
  Widget build(BuildContext context) {
    final game = Provider.of<GameProvider>(context, listen: false);
    final guideProv = Provider.of<ScamGuideProvider>(context);
    final scamTypes = guideProv.scamTypes;
    final commGuides = guideProv.communicationGuides;

    return Scaffold(
      backgroundColor: AppColors.canvasOf(context),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header
            DarkPageHeader(
              title: 'Panduan Penipuan',
              subtitle: null,
              onBack: () => game.setGameState('menu'),
            ),

            Expanded(
              child: guideProv.isLoading && guideProv.allGuides.isEmpty
                  ? const Center(
                      child: CircularProgressIndicator(
                        color: AppColors.emerald,
                        strokeWidth: 3,
                      ),
                    )
                  : guideProv.allGuides.isEmpty
                      ? Center(
                          child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  LucideIcons.database,
                                  color: AppColors.textMutedOf(context),
                                  size: 36,
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  'Tiada panduan ditemui.',
                                  style: TextStyle(
                                    color: AppColors.textPrimaryOf(context),
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  'Sila pastikan sambungan internet aktif atau cuba muat semula.',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: AppColors.textMutedOf(context),
                                    fontSize: 11,
                                  ),
                                ),
                                const SizedBox(height: 14),
                                TextButton.icon(
                                  onPressed: () => guideProv.loadGuides(),
                                  icon: const Icon(LucideIcons.refreshCw, size: 15),
                                  label: const Text('Muat Semula'),
                                ),
                              ],
                            ),
                          ),
                        )
                      : RefreshIndicator(
                          color: AppColors.emerald,
                          onRefresh: () => guideProv.loadGuides(),
                          child: ListView(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 4),
                            children: [
                              if (scamTypes.isNotEmpty) ...[
                                _sectionLabel(
                                  'JENIS SCAM YANG KERAP BERLAKU',
                                  LucideIcons.alertTriangle,
                                  AppColors.emerald,
                                ),
                                const SizedBox(height: 10),
                                Column(
                                  children: List.generate(scamTypes.length, (index) {
                                    return _buildScamTypeCard(
                                      context,
                                      scamTypes[index],
                                      delay: 150 + (index * 40),
                                    );
                                  }),
                                ),
                                const SizedBox(height: 20),
                              ],

                              if (commGuides.isNotEmpty) ...[
                                _sectionLabel(
                                  'PANDUAN KESELAMATAN MEDIUM KOMUNIKASI',
                                  LucideIcons.messageSquare,
                                  AppColors.emerald,
                                ),
                                const SizedBox(height: 10),
                                Column(
                                  children: List.generate(commGuides.length, (index) {
                                    return _buildScamTypeCard(
                                      context,
                                      commGuides[index],
                                      delay: 350 + (index * 40),
                                    );
                                  }),
                                ),
                                const SizedBox(height: 20),
                              ],
                            ],
                          ),
                        ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionLabel(String text, IconData icon, Color color) {
    return Row(
      children: [
        Icon(icon, color: color, size: 14),
        const SizedBox(width: 6),
        Text(
          text,
          style: TextStyle(
            color: color,
            fontSize: 9,
            fontWeight: FontWeight.w900,
            letterSpacing: 0.8,
          ),
        ),
      ],
    );
  }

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

  Widget _buildScamTypeCard(BuildContext context, ScamDetail detail, {required int delay}) {
    final (badgeBg, badgeText) = _getThemeBadgeColors(context, detail.themeColor);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => ScamDetailView(scamDetail: detail),
            ),
          );
        },
        borderRadius: BorderRadius.circular(16),
        child: GlassCard(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: badgeBg,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(detail.icon, color: badgeText, size: 20),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      detail.title,
                      style: TextStyle(
                        color: AppColors.textPrimaryOf(context),
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                Icons.chevron_right_rounded,
                color: AppColors.textMutedOf(context),
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
