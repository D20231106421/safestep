import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';
import '../app_theme.dart';
import '../providers/game_provider.dart';
import '../providers/scenario_provider.dart';
import '../widgets/glass_app_bar.dart';
import '../widgets/glass_card.dart';
import '../widgets/metric_chip.dart';

class DifficultySelectionView extends StatelessWidget {
  const DifficultySelectionView({super.key});

  @override
  Widget build(BuildContext context) {
    final game = Provider.of<GameProvider>(context, listen: false);
    final scenarioProv = Provider.of<ScenarioProvider>(context);
    final activeScenarios =
        scenarioProv.masterScenarios.where((s) => s.isActive).toList();

    final difficulties = [
      {
        'id': 'easy',
        'title': 'Tahap Mudah',
        'icon': LucideIcons.shieldCheck,
      },
      {
        'id': 'medium',
        'title': 'Tahap Sederhana',
        'icon': LucideIcons.shieldAlert,
      },
      {
        'id': 'hard',
        'title': 'Tahap Sukar',
        'icon': LucideIcons.flame,
      },
    ];

    (Color, Color) getDifficultyColors(String diffId) {
      switch (diffId) {
        case 'easy':
          return (
            AppColors.emeraldBadgeBgOf(context),
            AppColors.emeraldBadgeTextOf(context),
          );
        case 'medium':
          return (
            AppColors.amberBadgeBgOf(context),
            AppColors.amberBadgeTextOf(context),
          );
        case 'hard':
          return (
            AppColors.roseBadgeBgOf(context),
            AppColors.roseBadgeTextOf(context),
          );
        default:
          return (
            AppColors.mutedBadgeBgOf(context),
            AppColors.mutedBadgeTextOf(context),
          );
      }
    }

    int getCount(String diffId) {
      return activeScenarios.where((s) => s.difficulty == diffId).length;
    }

    return Scaffold(
      backgroundColor: AppColors.canvasOf(context),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
                DarkPageHeader(
                  title: 'Pilih Tahap Kesukaran',
                  subtitle: null,
                  onBack: () => game.setGameState('menu'),
                ),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
                    children: [
                      Text(
                        'Sila pilih tahap kesukaran simulasi sebelum memilih kategori penipuan:',
                        style: TextStyle(
                          color: AppColors.textSecondaryOf(context),
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 12),
                      GlassCard(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                color: AppColors.emeraldBadgeBgOf(context),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Icon(
                                LucideIcons.layers,
                                color: AppColors.emeraldBadgeTextOf(context),
                                size: 18,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                'Jumlah Senario Aktif',
                                style: TextStyle(
                                  color: AppColors.textPrimaryOf(context),
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            MetricChip.emerald(
                              label: '${activeScenarios.length} Kes',
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                      ...difficulties.map((item) {
                        final diffId = item['id'] as String;
                        final count = getCount(diffId);
                        final (badgeBg, badgeText) =
                            getDifficultyColors(diffId);

                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12.0),
                          child: GlassCard(
                            padding: EdgeInsets.zero,
                            child: Material(
                              color: Colors.transparent,
                              child: InkWell(
                                borderRadius: BorderRadius.circular(16),
                                splashColor: badgeText.withValues(alpha: 0.08),
                                onTap: () {
                                  if (count == 0) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text(
                                            'Tiada senario aktif untuk tahap ini.'),
                                      ),
                                    );
                                    return;
                                  }
                                  game.setSelectedDifficulty(diffId);
                                  game.setGameState('choose_category');
                                },
                                child: Padding(
                                  padding: const EdgeInsets.all(16),
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                    children: [
                                      Container(
                                        width: 48,
                                        height: 48,
                                        decoration: BoxDecoration(
                                          color: badgeBg,
                                          borderRadius:
                                              BorderRadius.circular(13),
                                        ),
                                        child: Icon(
                                          item['icon'] as IconData,
                                          color: badgeText,
                                          size: 22,
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Row(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.center,
                                          children: [
                                            Expanded(
                                              child: Text(
                                                item['title'] as String,
                                                style: TextStyle(
                                                  color:
                                                      AppColors.textPrimaryOf(
                                                          context),
                                                  fontSize: 13,
                                                  fontWeight: FontWeight.w800,
                                                  height: 1.2,
                                                ),
                                              ),
                                            ),
                                            const SizedBox(width: 8),
                                            MetricChip(
                                              label: '$count Kes',
                                              backgroundColor: count > 0
                                                  ? badgeBg
                                                  : AppColors.mutedBadgeBgOf(
                                                      context),
                                              textColor: count > 0
                                                  ? badgeText
                                                  : AppColors.mutedBadgeTextOf(
                                                      context),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        );
                      }),
                      const SizedBox(height: 4),
                      GlassCard(
                        padding: const EdgeInsets.all(14),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                color: AppColors.amberBadgeBgOf(context),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Icon(
                                LucideIcons.lightbulb,
                                color: AppColors.amberBadgeTextOf(context),
                                size: 18,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Tip Latihan',
                                    style: TextStyle(
                                      color: AppColors.textPrimaryOf(context),
                                      fontSize: 12,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'Mulakan dengan Tahap Mudah untuk membina keyakinan sebelum mencuba Tahap Sederhana dan Sukar.',
                                    style: TextStyle(
                                      color:
                                          AppColors.textSecondaryOf(context),
                                      fontSize: 11,
                                      fontWeight: FontWeight.w500,
                                      height: 1.4,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
      ),
    );
  }
}
