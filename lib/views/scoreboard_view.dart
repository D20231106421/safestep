import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';
import '../app_theme.dart';
import '../providers/auth_provider.dart';
import '../providers/game_provider.dart';
import '../providers/scoreboard_provider.dart';
import '../widgets/glass_app_bar.dart';
import '../widgets/glass_card.dart';
import '../widgets/metric_chip.dart';

class ScoreboardView extends StatefulWidget {
  const ScoreboardView({super.key});

  @override
  State<ScoreboardView> createState() => _ScoreboardViewState();
}

class _ScoreboardViewState extends State<ScoreboardView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final scoreboard = Provider.of<ScoreboardProvider>(context, listen: false);
      scoreboard.loadScoreboard();
      scoreboard.loadMyScores();
    });
  }

  @override
  Widget build(BuildContext context) {
    final game = Provider.of<GameProvider>(context, listen: false);
    final auth = Provider.of<AuthProvider>(context);
    final scoreboard = Provider.of<ScoreboardProvider>(context);
    final currentUserId = auth.currentUser?.id;

    return Scaffold(
      backgroundColor: AppColors.canvasOf(context),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DarkPageHeader(
              title: 'Papan Skor',
              onBack: () => game.setGameState('menu'),
              trailing: [
                HeaderActionButton(
                  icon: LucideIcons.refreshCw,
                  label: 'Muat Semula',
                  color: AppColors.emeraldBadgeTextOf(context),
                  backgroundColor: AppColors.emeraldBadgeBgOf(context),
                  onPressed: () => scoreboard.loadScoreboard(),
                ),
              ],
            ),
            Expanded(
              child: scoreboard.isLoadingBoard
                  ? const Center(
                      child: CircularProgressIndicator(
                        color: AppColors.emerald,
                        strokeWidth: 3,
                      ),
                    )
                  : scoreboard.boardError != null
                      ? _buildErrorState(context, scoreboard)
                      : scoreboard.entries.isEmpty
                          ? _buildEmptyState(context)
                          : RefreshIndicator(
                              color: AppColors.emerald,
                              onRefresh: () => scoreboard.loadScoreboard(),
                              child: ListView(
                                padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                                children: [
                                  _AnimatedEntrance(
                                    delayMs: 40,
                                    child: _buildPodium(
                                      context,
                                      scoreboard.entries,
                                      currentUserId,
                                    ),
                                  ),
                                  if (scoreboard.entries.length > 3) ...[
                                    const SizedBox(height: 18),
                                    Padding(
                                      padding: const EdgeInsets.only(bottom: 10),
                                      child: Text(
                                        'KEDUDUKAN LAINNYA',
                                        style: TextStyle(
                                          color: AppColors.textMutedOf(context),
                                          fontSize: 10,
                                          fontWeight: FontWeight.w800,
                                          letterSpacing: 1.0,
                                        ),
                                      ),
                                    ),
                                    ...List.generate(
                                      scoreboard.entries.length - 3,
                                      (i) {
                                        final entry = scoreboard.entries[i + 3];
                                        final isMe = currentUserId != null &&
                                            entry.userId == currentUserId;
                                        final delay = (140 + i * 60).clamp(140, 500);
                                        return Padding(
                                          padding: const EdgeInsets.only(bottom: 10),
                                          child: _AnimatedEntrance(
                                            delayMs: delay,
                                            child: _buildRankCard(
                                              context,
                                              entry,
                                              isMe,
                                            ),
                                          ),
                                        );
                                      },
                                    ),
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

  String _getInitials(String name) {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) {
      return parts.first.substring(0, 1).toUpperCase();
    }
    return (parts.first.substring(0, 1) + parts.last.substring(0, 1))
        .toUpperCase();
  }

  String _getRankTitle(LeaderboardEntry entry) {
    if (entry.totalScore >= 20 || entry.modulesPlayed >= 5) {
      return 'Pakar Anti-Scam';
    }
    if (entry.totalScore >= 10 || entry.modulesPlayed >= 3) {
      return 'Pengecam Taktik';
    }
    if (entry.totalScore >= 4 || entry.modulesPlayed >= 1) {
      return 'Pembela Siber';
    }
    return 'Pelatih Baharu';
  }

  Widget _buildPodium(
    BuildContext context,
    List<LeaderboardEntry> entries,
    String? currentUserId,
  ) {
    final first = entries.isNotEmpty ? entries[0] : null;
    final second = entries.length > 1 ? entries[1] : null;
    final third = entries.length > 2 ? entries[2] : null;

    return GlassCard(
      padding: const EdgeInsets.fromLTRB(12, 18, 12, 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: _buildPodiumSlot(
              context,
              rankNumber: 2,
              entry: second,
              isMe: second != null &&
                  currentUserId != null &&
                  second.userId == currentUserId,
              pedestalHeight: 74,
              accentColor: const Color(0xFF64748B),
              badgeBg: const Color(0xFFE2E8F0),
              badgeText: const Color(0xFF334155),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _buildPodiumSlot(
              context,
              rankNumber: 1,
              entry: first,
              isMe: first != null &&
                  currentUserId != null &&
                  first.userId == currentUserId,
              pedestalHeight: 96,
              accentColor: const Color(0xFFF59E0B),
              badgeBg: const Color(0xFFFEF3C7),
              badgeText: const Color(0xFFB45309),
              isLeader: true,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _buildPodiumSlot(
              context,
              rankNumber: 3,
              entry: third,
              isMe: third != null &&
                  currentUserId != null &&
                  third.userId == currentUserId,
              pedestalHeight: 58,
              accentColor: const Color(0xFFEA580C),
              badgeBg: const Color(0xFFFFEDD5),
              badgeText: const Color(0xFFC2410C),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPodiumSlot(
    BuildContext context, {
    required int rankNumber,
    required LeaderboardEntry? entry,
    required bool isMe,
    required double pedestalHeight,
    required Color accentColor,
    required Color badgeBg,
    required Color badgeText,
    bool isLeader = false,
  }) {
    final avatarSize = isLeader ? 52.0 : 44.0;
    final isDark = AppColors.isDark(context);

    if (entry == null) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: avatarSize,
            height: avatarSize,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.mutedBadgeBgOf(context),
              border: Border.all(
                color: AppColors.textMutedOf(context).withValues(alpha: 0.25),
                width: 2,
              ),
            ),
            child: Icon(
              LucideIcons.userPlus,
              size: 18,
              color: AppColors.textMutedOf(context),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Menunggu',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: AppColors.textMutedOf(context),
              fontSize: 10.5,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            height: pedestalHeight,
            width: double.infinity,
            decoration: BoxDecoration(
              color: AppColors.mutedBadgeBgOf(context).withValues(alpha: 0.55),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child: Text(
                '#$rankNumber',
                style: TextStyle(
                  color: AppColors.textMutedOf(context),
                  fontSize: 14,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ),
        ],
      );
    }

    final rankTitle = _getRankTitle(entry);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (isLeader) ...[
          Icon(
            LucideIcons.crown,
            color: accentColor,
            size: 18,
          ),
          const SizedBox(height: 4),
        ],
        Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.bottomCenter,
          children: [
            Container(
              width: avatarSize,
              height: avatarSize,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    badgeBg,
                    accentColor.withValues(alpha: 0.28),
                  ],
                ),
                border: Border.all(
                  color: isMe ? AppColors.emerald : accentColor,
                  width: 2.5,
                ),
                boxShadow: isLeader
                    ? [
                        BoxShadow(
                          color: accentColor.withValues(alpha: 0.25),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ]
                    : null,
              ),
              child: Center(
                child: Text(
                  _getInitials(entry.displayName),
                  style: TextStyle(
                    color: badgeText,
                    fontSize: isLeader ? 17 : 14,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ),
            Positioned(
              bottom: -6,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1.5),
                decoration: BoxDecoration(
                  color: accentColor,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '#$rankNumber',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 9,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: Text(
                entry.displayName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColors.textPrimaryOf(context),
                  fontSize: 12,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
            if (isMe) ...[
              const SizedBox(width: 4),
              const MetricChip.emerald(
                label: 'Anda',
                fontSize: 8,
              ),
            ],
          ],
        ),
        const SizedBox(height: 2),
        Text(
          rankTitle,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: badgeText,
            fontSize: 9.5,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          height: pedestalHeight,
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: isLeader
                  ? [
                      accentColor.withValues(alpha: isDark ? 0.24 : 0.18),
                      accentColor.withValues(alpha: isDark ? 0.08 : 0.06),
                    ]
                  : [
                      badgeBg.withValues(alpha: isDark ? 0.20 : 0.75),
                      badgeBg.withValues(alpha: isDark ? 0.06 : 0.30),
                    ],
            ),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isMe
                  ? AppColors.emerald.withValues(alpha: 0.6)
                  : accentColor.withValues(alpha: 0.3),
              width: isMe ? 1.5 : 1,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '${entry.totalScore} Mata',
                style: TextStyle(
                  color: isLeader
                      ? badgeText
                      : AppColors.textPrimaryOf(context),
                  fontSize: isLeader ? 13 : 11.5,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                '${entry.modulesPlayed} modul',
                style: TextStyle(
                  color: AppColors.textSecondaryOf(context),
                  fontSize: 9.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildRankCard(
    BuildContext context,
    LeaderboardEntry entry,
    bool isMe,
  ) {
    final rankTitle = _getRankTitle(entry);

    return GlassCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      border: isMe
          ? Border.all(
              color: AppColors.emerald.withValues(alpha: 0.55),
              width: 1.5,
            )
          : null,
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: AppColors.mutedBadgeBgOf(context),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Center(
              child: Text(
                '#${entry.rank}',
                style: TextStyle(
                  color: AppColors.mutedBadgeTextOf(context),
                  fontSize: 11.5,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isMe
                  ? AppColors.emeraldBadgeBgOf(context)
                  : AppColors.mutedBadgeBgOf(context),
              border: Border.all(
                color: isMe
                    ? AppColors.emerald
                    : AppColors.textMutedOf(context).withValues(alpha: 0.25),
                width: 1.5,
              ),
            ),
            child: Center(
              child: Text(
                _getInitials(entry.displayName),
                style: TextStyle(
                  color: isMe
                      ? AppColors.emeraldBadgeTextOf(context)
                      : AppColors.textPrimaryOf(context),
                  fontSize: 12,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        entry.displayName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: AppColors.textPrimaryOf(context),
                          fontSize: 12.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    if (isMe) ...[
                      const SizedBox(width: 6),
                      const MetricChip.emerald(
                        label: 'Anda',
                        fontSize: 8.5,
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  '$rankTitle • ${entry.modulesPlayed} modul selesai',
                  style: TextStyle(
                    color: AppColors.textSecondaryOf(context),
                    fontSize: 10,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          MetricChip(
            label: '${entry.totalScore} Mata',
            backgroundColor: AppColors.emeraldBadgeBgOf(context),
            textColor: AppColors.emeraldBadgeTextOf(context),
            fontSize: 10,
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: GlassCard(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                LucideIcons.trophy,
                size: 36,
                color: AppColors.textMutedOf(context),
              ),
              const SizedBox(height: 12),
              Text(
                'Belum Ada Skor Direkodkan',
                style: TextStyle(
                  color: AppColors.textPrimaryOf(context),
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Jadilah yang pertama melengkapkan modul latihan untuk muncul di papan skor!',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColors.textSecondaryOf(context),
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildErrorState(BuildContext context, ScoreboardProvider scoreboard) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: GlassCard(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                LucideIcons.alertCircle,
                size: 34,
                color: AppColors.rose,
              ),
              const SizedBox(height: 10),
              Text(
                scoreboard.boardError ?? 'Ralat memuatkan papan skor.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColors.textSecondaryOf(context),
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 12),
              TextButton.icon(
                onPressed: () => scoreboard.loadScoreboard(),
                icon: const Icon(LucideIcons.refreshCw, size: 14),
                label: const Text('Cuba Lagi'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AnimatedEntrance extends StatefulWidget {
  const _AnimatedEntrance({
    required this.delayMs,
    required this.child,
  });

  final int delayMs;
  final Widget child;

  @override
  State<_AnimatedEntrance> createState() => _AnimatedEntranceState();
}

class _AnimatedEntranceState extends State<_AnimatedEntrance> {
  bool _visible = false;

  @override
  void initState() {
    super.initState();
    Future.delayed(Duration(milliseconds: widget.delayMs), () {
      if (mounted) {
        setState(() => _visible = true);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedOpacity(
      opacity: _visible ? 1 : 0,
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOutCubic,
      child: AnimatedSlide(
        offset: _visible ? Offset.zero : const Offset(0, 0.06),
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOutCubic,
        child: widget.child,
      ),
    );
  }
}
