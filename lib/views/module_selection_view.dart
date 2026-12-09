import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';
import '../app_theme.dart';
import '../models/scenario.dart';
import '../providers/auth_provider.dart';
import '../providers/game_provider.dart';
import '../providers/history_provider.dart';
import '../providers/scenario_provider.dart';
import '../providers/scoreboard_provider.dart';
import '../widgets/glass_card.dart';
import '../widgets/glass_app_bar.dart';
import '../widgets/metric_chip.dart';
import 'auth_view.dart';

class ModuleSelectionView extends StatelessWidget {
  const ModuleSelectionView({super.key});

  @override
  Widget build(BuildContext context) {
    final game = Provider.of<GameProvider>(context, listen: false);
    final scenarioProv = Provider.of<ScenarioProvider>(context);
    final historyProv = Provider.of<HistoryProvider>(context);
    final scoreboardProv = Provider.of<ScoreboardProvider>(context);
    final auth = Provider.of<AuthProvider>(context);

    final answeredScenarioIds = <int>{
      for (final log in historyProv.historyLogs)
        for (final r in log.results) r.id,
    };

    final modules = [
      {
        'id': 'tech_support',
        'title': 'Tech Support Scams',
        'malay': 'Penipuan Sokongan Teknikal & Bank',
        'desc': 'Mesej kononnya daripada pusat khidmat sokongan sistem, atau sekatan akaun bank.',
        'icon': LucideIcons.smartphone,
      },
      {
        'id': 'authority',
        'title': 'Authority & Government Impersonators',
        'malay': 'Penyamaran Pihak Berkuasa & Agensi Kerajaan',
        'desc': 'Penyamaran sebagai polis (Macau Scam), LHDN, atau badan berkuasa dengan ugutan waran.',
        'icon': LucideIcons.shieldAlert,
      },
      {
        'id': 'giveaway',
        'title': 'Fake Giveaways & Sweepstakes',
        'malay': 'Cabutan Bertuah & Hadiah Palsu',
        'desc': 'Umpan ganjaran wang tunai, cabutan bertuah Petronas/Shell, atau bantuan rahmah.',
        'icon': LucideIcons.award,
      },
      {
        'id': 'phishing',
        'title': 'Phishing (Email & SMS Smishing)',
        'malay': 'Phishing & Smishing',
        'desc': 'Pautan keselamatan palsu yang cuba mencuri ID pengguna, kata laluan, dan kod TAC.',
        'icon': LucideIcons.mail,
      },
      {
        'id': 'family',
        'title': 'Emergency Family Impersonation',
        'malay': 'Penipuan Penyamar Keluarga',
        'desc': 'Taktik meniru identiti anak atau ahli keluarga terdekat meminta wang pembiayaan segera.',
        'icon': LucideIcons.phone,
      },
      {
        'id': 'others',
        'title': 'Others & Miscellaneous Scams',
        'malay': 'Lain-lain Jenis Modus Operandi',
        'desc': 'Penipuan pelbagai seperti e-dagang, pelaburan palsu, tawaran pekerjaan, atau pinjaman tak wujud.',
        'icon': LucideIcons.helpCircle,
      },
      {
        'id': 'all',
        'title': 'Semua Kategori (Rawak)',
        'malay': 'Semua Kategori (Ujian Rawak)',
        'desc': 'Gabungan rawak semua jenis taktik manipulasi sosial siber untuk latihan menyeluruh.',
        'icon': LucideIcons.shield,
      }
    ];

    (Color, Color) getModuleColors(String catId) {
      switch (catId) {
        case 'tech_support':
          return (AppColors.mutedBadgeBgOf(context), AppColors.mutedBadgeTextOf(context));
        case 'authority':
          return (AppColors.mutedBadgeBgOf(context), AppColors.mutedBadgeTextOf(context));
        case 'giveaway':
          return (AppColors.mutedBadgeBgOf(context), AppColors.mutedBadgeTextOf(context));
        case 'phishing':
          return (AppColors.mutedBadgeBgOf(context), AppColors.mutedBadgeTextOf(context));
        case 'family':
          return (AppColors.mutedBadgeBgOf(context), AppColors.mutedBadgeTextOf(context));
        case 'others':
          return (AppColors.mutedBadgeBgOf(context), AppColors.mutedBadgeTextOf(context));
        case 'all':
        default:
          return (AppColors.emeraldBadgeBgOf(context), AppColors.emeraldBadgeTextOf(context));
      }
    }

    final selectedDiff = game.selectedDifficulty;

    String difficultyLabel(String? d) {
      switch (d) {
        case 'easy':
          return 'Tahap Mudah';
        case 'medium':
          return 'Tahap Sederhana';
        case 'hard':
          return 'Tahap Sukar';
        default:
          return 'Semua Tahap';
      }
    }

    List<Scenario> getModuleScenarios(String catId) {
      final active = scenarioProv.masterScenarios.where((s) {
        if (!s.isActive) return false;
        if (selectedDiff != null &&
            selectedDiff.isNotEmpty &&
            selectedDiff != 'all') {
          return s.difficulty == selectedDiff;
        }
        return true;
      }).toList();
      if (catId == 'all') return active;
      return active.where((s) => game.isScenarioInId(s, catId)).toList();
    }

    int getCategoryCount(String catId) => getModuleScenarios(catId).length;

    bool isModuleDone(String catId) {
      if (!auth.isLoggedIn) return false;
      final list = getModuleScenarios(catId);
      return list.isNotEmpty &&
          list.every((s) => answeredScenarioIds.contains(s.id));
    }

    return Scaffold(
      backgroundColor: AppColors.canvasOf(context),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header
            DarkPageHeader(
              title: 'Pilih Modul Latihan',
              subtitle: difficultyLabel(selectedDiff),
              onBack: () => game.setGameState('choose_difficulty'),
            ),

            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: Text(
                'Sila pilih kategori penipuan di bawah untuk mulakan simulasi keselamatan siber:',
                style: TextStyle(
                  color: AppColors.textSecondaryOf(context),
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  height: 1.4,
                ),
              ),
            ),

            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: modules.length,
                itemBuilder: (context, index) {
                  final item = modules[index];
                  final catId = item['id'] as String;
                  final count = getCategoryCount(catId);
                  final isDone = isModuleDone(catId);
                  final bestScore = scoreboardProv.bestScoreForModule(catId);
                  final (badgeBg, badgeText) = getModuleColors(catId);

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
                            if (!auth.isLoggedIn) {
                              _showLoginRequiredDialog(context);
                              return;
                            }
                            if (count == 0) {
                              _showEmptyDialog(context);
                              return;
                            }
                            game.startNewGameWithCategory(
                              item['id'] as String,
                              scenarioProv.masterScenarios,
                            );
                          },
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Container(
                                  width: 48,
                                  height: 48,
                                  decoration: BoxDecoration(
                                    // Solid icon background
                                    color: badgeBg,
                                    borderRadius: BorderRadius.circular(13),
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
                                    crossAxisAlignment: CrossAxisAlignment.center,
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              item['malay'] as String,
                                              style: TextStyle(
                                                color: AppColors.textPrimaryOf(context),
                                                fontSize: 12,
                                                fontWeight: FontWeight.w800,
                                                height: 1.2,
                                              ),
                                            ),
                                            if (auth.isLoggedIn && !auth.isAdmin && bestScore > 0) ...[
                                              const SizedBox(height: 4),
                                              Text(
                                                'Skor Tertinggi: $bestScore',
                                                style: TextStyle(
                                                  color: AppColors.emeraldBadgeTextOf(context),
                                                  fontSize: 10,
                                                  fontWeight: FontWeight.w700,
                                                ),
                                              ),
                                            ],
                                          ],
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      if (isDone) ...[
                                        const MetricChip.emerald(
                                          label: 'Selesai',
                                          icon: LucideIcons.checkCircle,
                                          fontSize: 8.5,
                                          iconSize: 10,
                                        ),
                                        const SizedBox(width: 6),
                                      ],
                                      MetricChip(
                                        label: '$count Kes',
                                        backgroundColor: count > 0
                                            ? AppColors.emeraldBadgeBgOf(context)
                                            : AppColors.roseBadgeBgOf(context),
                                        textColor: count > 0
                                            ? AppColors.emeraldBadgeTextOf(context)
                                            : AppColors.roseBadgeTextOf(context),
                                        fontSize: 8.5,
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
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showLoginRequiredDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          'Log Masuk Diperlukan',
          style: TextStyle(
            color: AppColors.textPrimaryOf(context),
            fontWeight: FontWeight.w900,
            fontSize: 14,
          ),
        ),
        content: Text(
          'Sila log masuk atau daftar akaun terlebih dahulu untuk memulakan simulasi latihan.',
          style: TextStyle(
            color: AppColors.textSecondaryOf(context),
            fontSize: 11.5,
            fontWeight: FontWeight.w500,
            height: 1.4,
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
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            onPressed: () {
              Navigator.pop(ctx);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AuthView()),
              );
            },
            child: const Text(
              'Log Masuk / Daftar',
              style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
    );
  }

  void _showEmptyDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          'Katalog Kosong',
          style: TextStyle(
            color: AppColors.textPrimaryOf(context),
            fontWeight: FontWeight.w900,
            fontSize: 14,
          ),
        ),
        content: Text(
          'Tiada senario latihan aktif dalam kategori ini. Sila tambah senario baharu di Katalog.',
          style: TextStyle(
            color: AppColors.textSecondaryOf(context),
            fontSize: 11,
            fontWeight: FontWeight.w500,
          ),
        ),
        actions: [
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.emeraldBadgeBgOf(context),
              foregroundColor: AppColors.emeraldBadgeTextOf(context),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: () => Navigator.pop(ctx),
            child: const Text(
              'Faham',
              style: TextStyle(fontWeight: FontWeight.w900),
            ),
          ),
        ],
      ),
    );
  }
}
