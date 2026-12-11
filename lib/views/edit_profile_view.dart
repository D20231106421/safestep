import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';
import '../app_theme.dart';
import '../providers/auth_provider.dart';
import '../providers/game_provider.dart';
import '../widgets/glass_app_bar.dart';
import '../widgets/glass_card.dart';
import '../widgets/metric_chip.dart';

class EditProfileView extends StatefulWidget {
  const EditProfileView({super.key});

  @override
  State<EditProfileView> createState() => _EditProfileViewState();
}

class _EditProfileViewState extends State<EditProfileView> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  final _passwordCtrl = TextEditingController();
  final _confirmPasswordCtrl = TextEditingController();
  bool _obscurePassword = true;
  bool _obscureConfirm = true;

  @override
  void initState() {
    super.initState();
    final auth = Provider.of<AuthProvider>(context, listen: false);
    auth.clearError();
    _nameCtrl = TextEditingController(
      text: auth.fullName?.trim().isNotEmpty == true
          ? auth.fullName!.trim()
          : auth.displayName,
    );
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _passwordCtrl.dispose();
    _confirmPasswordCtrl.dispose();
    super.dispose();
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

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;
    final auth = Provider.of<AuthProvider>(context, listen: false);
    final game = Provider.of<GameProvider>(context, listen: false);

    final newPassword = _passwordCtrl.text;
    final success = await auth.updateProfile(
      fullName: _nameCtrl.text.trim(),
      newPassword: newPassword.isNotEmpty ? newPassword : null,
    );

    if (!mounted) return;
    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Profil berjaya dikemas kini.'),
          backgroundColor: AppColors.emerald,
        ),
      );
      game.setGameState('menu');
    }
  }

  Future<void> _confirmDeleteAccount() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          'Padam Akaun?',
          style: TextStyle(
            color: AppColors.textPrimaryOf(context),
            fontWeight: FontWeight.w900,
            fontSize: 15,
          ),
        ),
        content: Text(
          'Tindakan ini akan memadam akaun, sejarah latihan, dan skor papan skor anda secara kekal. Tindakan ini tidak boleh dibatalkan.',
          style: TextStyle(
            color: AppColors.textSecondaryOf(context),
            fontSize: 12,
            fontWeight: FontWeight.w500,
            height: 1.4,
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
            child: const Text(
              'Padam Akaun',
              style: TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    final auth = Provider.of<AuthProvider>(context, listen: false);
    final game = Provider.of<GameProvider>(context, listen: false);
    final success = await auth.deleteOwnAccount();

    if (!mounted) return;
    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Akaun anda telah dipadam secara kekal.'),
        ),
      );
      game.setGameState('menu');
    }
  }

  @override
  Widget build(BuildContext context) {
    final game = Provider.of<GameProvider>(context, listen: false);
    final auth = Provider.of<AuthProvider>(context);
    final email = auth.currentUser?.email ?? '-';

    return Scaffold(
      backgroundColor: AppColors.canvasOf(context),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DarkPageHeader(
              title: 'Edit Profil',
              onBack: () => game.setGameState('menu'),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    GlassCard(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          Container(
                            width: 54,
                            height: 54,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: AppColors.emeraldBadgeBgOf(context),
                              border: Border.all(
                                color: AppColors.emerald,
                                width: 2,
                              ),
                            ),
                            child: Center(
                              child: Text(
                                _getInitials(auth.displayName),
                                style: TextStyle(
                                  color: AppColors.emeraldBadgeTextOf(context),
                                  fontSize: 18,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  auth.displayName,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: AppColors.textPrimaryOf(context),
                                    fontSize: 14,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  email,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: AppColors.textSecondaryOf(context),
                                    fontSize: 11,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                MetricChip.emerald(
                                  label: auth.roleLabel,
                                  fontSize: 9,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    GlassCard(
                      padding: const EdgeInsets.all(16),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              'MAKLUMAT AKAUN',
                              style: TextStyle(
                                color: AppColors.textMutedOf(context),
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 1.0,
                              ),
                            ),
                            const SizedBox(height: 12),
                            TextFormField(
                              controller: _nameCtrl,
                              textInputAction: TextInputAction.next,
                              style: TextStyle(
                                color: AppColors.textPrimaryOf(context),
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                              decoration: _inputDecoration(
                                context,
                                label: 'Nama Penuh',
                                icon: LucideIcons.user,
                              ),
                              validator: (val) {
                                if (val == null || val.trim().isEmpty) {
                                  return 'Sila masukkan nama penuh anda.';
                                }
                                if (val.trim().length < 2) {
                                  return 'Nama mestilah sekurang-kurangnya 2 aksara.';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 12),
                            TextFormField(
                              initialValue: email,
                              readOnly: true,
                              style: TextStyle(
                                color: AppColors.textMutedOf(context),
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                              decoration: _inputDecoration(
                                context,
                                label: 'E-mel (Tidak boleh diubah)',
                                icon: LucideIcons.mail,
                              ),
                            ),
                            const SizedBox(height: 18),
                            Text(
                              'TUKAR KATA LALUAN (PILIHAN)',
                              style: TextStyle(
                                color: AppColors.textMutedOf(context),
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 1.0,
                              ),
                            ),
                            const SizedBox(height: 12),
                            TextFormField(
                              controller: _passwordCtrl,
                              obscureText: _obscurePassword,
                              textInputAction: TextInputAction.next,
                              style: TextStyle(
                                color: AppColors.textPrimaryOf(context),
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                              decoration: _inputDecoration(
                                context,
                                label: 'Kata Laluan Baharu',
                                icon: LucideIcons.lock,
                                suffixIcon: IconButton(
                                  icon: Icon(
                                    _obscurePassword
                                        ? LucideIcons.eye
                                        : LucideIcons.eyeOff,
                                    size: 16,
                                    color: AppColors.textMutedOf(context),
                                  ),
                                  onPressed: () => setState(() {
                                    _obscurePassword = !_obscurePassword;
                                  }),
                                ),
                              ),
                              validator: (val) {
                                if (val != null &&
                                    val.isNotEmpty &&
                                    val.length < 6) {
                                  return 'Kata laluan mestilah sekurang-kurangnya 6 aksara.';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 12),
                            TextFormField(
                              controller: _confirmPasswordCtrl,
                              obscureText: _obscureConfirm,
                              textInputAction: TextInputAction.done,
                              style: TextStyle(
                                color: AppColors.textPrimaryOf(context),
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                              decoration: _inputDecoration(
                                context,
                                label: 'Sahkan Kata Laluan Baharu',
                                icon: LucideIcons.lockKeyhole,
                                suffixIcon: IconButton(
                                  icon: Icon(
                                    _obscureConfirm
                                        ? LucideIcons.eye
                                        : LucideIcons.eyeOff,
                                    size: 16,
                                    color: AppColors.textMutedOf(context),
                                  ),
                                  onPressed: () => setState(() {
                                    _obscureConfirm = !_obscureConfirm;
                                  }),
                                ),
                              ),
                              validator: (val) {
                                if (_passwordCtrl.text.isNotEmpty &&
                                    val != _passwordCtrl.text) {
                                  return 'Kata laluan tidak sepadan.';
                                }
                                return null;
                              },
                            ),
                            if (auth.errorMessage != null) ...[
                              const SizedBox(height: 12),
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: AppColors.roseBadgeBgOf(context),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      LucideIcons.alertCircle,
                                      size: 16,
                                      color: AppColors.roseBadgeTextOf(context),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        auth.errorMessage!,
                                        style: TextStyle(
                                          color: AppColors.roseBadgeTextOf(
                                              context),
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                            const SizedBox(height: 18),
                            SizedBox(
                              height: 46,
                              child: ElevatedButton.icon(
                                onPressed:
                                    auth.isLoading ? null : _saveProfile,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor:
                                      AppColors.emeraldBadgeBgOf(context),
                                  foregroundColor:
                                      AppColors.emeraldBadgeTextOf(context),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  elevation: 0,
                                ),
                                icon: auth.isLoading
                                    ? SizedBox(
                                        width: 16,
                                        height: 16,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: AppColors.emeraldBadgeTextOf(
                                              context),
                                        ),
                                      )
                                    : const Icon(LucideIcons.save, size: 16),
                                label: Text(
                                  auth.isLoading
                                      ? 'Menyimpan...'
                                      : 'Simpan Perubahan',
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (!auth.isSuperAdmin) ...[
                      const SizedBox(height: 16),
                      GlassCard(
                        padding: const EdgeInsets.all(16),
                        border: Border.all(
                          color: AppColors.rose.withValues(alpha: 0.35),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              'ZON BAHAYA',
                              style: TextStyle(
                                color: AppColors.roseBadgeTextOf(context),
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 1.0,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Memadam akaun akan menghapuskan profil, sejarah latihan, dan skor papan skor anda secara kekal.',
                              style: TextStyle(
                                color: AppColors.textSecondaryOf(context),
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                                height: 1.4,
                              ),
                            ),
                            const SizedBox(height: 12),
                            SizedBox(
                              height: 44,
                              child: ElevatedButton.icon(
                                onPressed: auth.isLoading
                                    ? null
                                    : _confirmDeleteAccount,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor:
                                      AppColors.roseBadgeBgOf(context),
                                  foregroundColor:
                                      AppColors.roseBadgeTextOf(context),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  elevation: 0,
                                ),
                                icon:
                                    const Icon(LucideIcons.trash2, size: 16),
                                label: const Text(
                                  'Padam Akaun Saya',
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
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

  InputDecoration _inputDecoration(
    BuildContext context, {
    required String label,
    required IconData icon,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      labelText: label,
      labelStyle: TextStyle(
        color: AppColors.textSecondaryOf(context),
        fontSize: 12,
        fontWeight: FontWeight.w600,
      ),
      prefixIcon: Icon(
        icon,
        size: 17,
        color: AppColors.textMutedOf(context),
      ),
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: AppColors.canvasOf(context),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: AppColors.surfaceBorderOf(context)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: AppColors.surfaceBorderOf(context)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.emerald, width: 1.5),
      ),
    );
  }
}
