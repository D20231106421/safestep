import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';
import '../app_theme.dart';
import '../providers/auth_provider.dart';
import '../providers/game_provider.dart';
import '../providers/user_management_provider.dart';
import '../widgets/custom_text_field.dart';
import '../widgets/glass_app_bar.dart';
import '../widgets/glass_card.dart';

class UserManagementView extends StatefulWidget {
  const UserManagementView({super.key});

  @override
  State<UserManagementView> createState() => _UserManagementViewState();
}

class _UserManagementViewState extends State<UserManagementView> {
  final _searchCtrl = TextEditingController();
  String _roleFilter = 'all'; // 'all' | 'user' | 'admin' | 'super_admin'

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        Provider.of<UserManagementProvider>(context, listen: false).loadUsers();
      }
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  (Color, Color) _roleBadgeColors(BuildContext context, String role) {
    switch (role) {
      case 'super_admin':
        return (
          AppColors.indigoBadgeBgOf(context),
          AppColors.indigoBadgeTextOf(context),
        );
      case 'admin':
        return (
          AppColors.amberBadgeBgOf(context),
          AppColors.amberBadgeTextOf(context),
        );
      default:
        return (
          AppColors.emeraldBadgeBgOf(context),
          AppColors.emeraldBadgeTextOf(context),
        );
    }
  }

  String _formatDate(DateTime? dt) {
    if (dt == null) return '-';
    final local = dt.toLocal();
    final d = local.day.toString().padLeft(2, '0');
    final m = local.month.toString().padLeft(2, '0');
    return '$d/$m/${local.year}';
  }

  @override
  Widget build(BuildContext context) {
    final game = Provider.of<GameProvider>(context, listen: false);
    final auth = Provider.of<AuthProvider>(context);
    final userProv = Provider.of<UserManagementProvider>(context);

    final query = _searchCtrl.text.trim().toLowerCase();
    final filtered = userProv.users.where((u) {
      if (_roleFilter != 'all' && u.role != _roleFilter) return false;
      if (query.isEmpty) return true;
      return u.displayName.toLowerCase().contains(query) ||
          u.email.toLowerCase().contains(query);
    }).toList();

    final totalCount = userProv.users.length;
    final adminCount =
        userProv.users.where((u) => u.role == 'admin' || u.role == 'super_admin').length;
    final regularCount = userProv.users.where((u) => u.role == 'user').length;

    return Scaffold(
      backgroundColor: AppColors.canvasOf(context),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DarkPageHeader(
              title: 'Urus Pengguna',
              subtitle: 'Pengguna, Admin & Akaun Admin Baharu',
              onBack: () => game.setGameState('menu'),
              trailing: [
                HeaderActionButton(
                  icon: LucideIcons.userPlus,
                  label: 'Tambah Admin',
                  color: AppColors.emeraldBadgeTextOf(context),
                  backgroundColor: AppColors.emeraldBadgeBgOf(context),
                  labelColor: AppColors.emeraldBadgeTextOf(context),
                  onPressed: () => _showCreateAdminDialog(context),
                ),
              ],
            ),

            // Summary + Search + Filter
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
              child: Column(
                children: [
                  Row(
                    children: [
                      _statPill(
                        context,
                        label: 'Jumlah: $totalCount',
                        bg: AppColors.mutedBadgeBgOf(context),
                        fg: AppColors.mutedBadgeTextOf(context),
                      ),
                      const SizedBox(width: 8),
                      _statPill(
                        context,
                        label: 'Pengguna: $regularCount',
                        bg: AppColors.emeraldBadgeBgOf(context),
                        fg: AppColors.emeraldBadgeTextOf(context),
                      ),
                      const SizedBox(width: 8),
                      _statPill(
                        context,
                        label: 'Admin: $adminCount',
                        bg: AppColors.amberBadgeBgOf(context),
                        fg: AppColors.amberBadgeTextOf(context),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  CustomTextField(
                    controller: _searchCtrl,
                    hintText: 'Cari nama atau e-mel pengguna...',
                    prefixIcon: Icon(
                      LucideIcons.search,
                      size: 16,
                      color: AppColors.textMutedOf(context),
                    ),
                    onChanged: (_) => setState(() {}),
                  ),
                  const SizedBox(height: 10),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _filterChip(context, 'Semua', 'all'),
                        const SizedBox(width: 8),
                        _filterChip(context, 'Pengguna', 'user'),
                        const SizedBox(width: 8),
                        _filterChip(context, 'Admin', 'admin'),
                        const SizedBox(width: 8),
                        _filterChip(context, 'Super Admin', 'super_admin'),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // User List
            Expanded(
              child: RefreshIndicator(
                color: AppColors.emerald,
                onRefresh: () => userProv.loadUsers(),
                child: userProv.isLoading && userProv.users.isEmpty
                    ? const Center(
                        child: CircularProgressIndicator(
                          color: AppColors.emerald,
                          strokeWidth: 3,
                        ),
                      )
                    : filtered.isEmpty
                        ? ListView(
                            padding: const EdgeInsets.all(24),
                            children: [
                              GlassCard(
                                padding: const EdgeInsets.all(20),
                                child: Column(
                                  children: [
                                    Icon(
                                      LucideIcons.users,
                                      size: 32,
                                      color: AppColors.textMutedOf(context),
                                    ),
                                    const SizedBox(height: 10),
                                    Text(
                                      userProv.errorMessage ??
                                          'Tiada pengguna ditemui.',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        color: AppColors.textSecondaryOf(context),
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                            itemCount: filtered.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(height: 10),
                            itemBuilder: (context, index) {
                              final item = filtered[index];
                              final isSelf = item.id == auth.currentUser?.id;
                              final (badgeBg, badgeFg) =
                                  _roleBadgeColors(context, item.role);

                              return GlassCard(
                                padding: const EdgeInsets.all(14),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Container(
                                      width: 40,
                                      height: 40,
                                      decoration: BoxDecoration(
                                        color: badgeBg,
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Icon(
                                        item.role == 'super_admin'
                                            ? LucideIcons.shieldCheck
                                            : item.role == 'admin'
                                                ? LucideIcons.userCog
                                                : LucideIcons.user,
                                        color: badgeFg,
                                        size: 18,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              Flexible(
                                                child: Text(
                                                  item.displayName,
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: TextStyle(
                                                    color: AppColors
                                                        .textPrimaryOf(context),
                                                    fontSize: 13,
                                                    fontWeight: FontWeight.w800,
                                                  ),
                                                ),
                                              ),
                                              if (isSelf) ...[
                                                const SizedBox(width: 6),
                                                Container(
                                                  padding: const EdgeInsets
                                                      .symmetric(
                                                      horizontal: 6,
                                                      vertical: 2),
                                                  decoration: BoxDecoration(
                                                    color: AppColors
                                                        .mutedBadgeBgOf(
                                                            context),
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            6),
                                                  ),
                                                  child: Text(
                                                    'Anda',
                                                    style: TextStyle(
                                                      color: AppColors
                                                          .mutedBadgeTextOf(
                                                              context),
                                                      fontSize: 9,
                                                      fontWeight:
                                                          FontWeight.w800,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ],
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            item.email.isNotEmpty
                                                ? item.email
                                                : item.id,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              color: AppColors.textSecondaryOf(
                                                  context),
                                              fontSize: 11,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                          const SizedBox(height: 6),
                                          Row(
                                            children: [
                                              Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                        horizontal: 8,
                                                        vertical: 3),
                                                decoration: BoxDecoration(
                                                  color: badgeBg,
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                          100),
                                                ),
                                                child: Text(
                                                  item.roleLabel,
                                                  style: TextStyle(
                                                    color: badgeFg,
                                                    fontSize: 9.5,
                                                    fontWeight: FontWeight.w800,
                                                  ),
                                                ),
                                              ),
                                              const SizedBox(width: 8),
                                              Text(
                                                'Aktif: ${_formatDate(item.lastActive)}',
                                                style: TextStyle(
                                                  color: AppColors.textMutedOf(
                                                      context),
                                                  fontSize: 9.5,
                                                  fontWeight: FontWeight.w500,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                    Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        IconButton(
                                          tooltip: 'Edit Pengguna',
                                          icon: const Icon(
                                            LucideIcons.pencil,
                                            size: 16,
                                            color: AppColors.emerald,
                                          ),
                                          onPressed: () => _showEditUserDialog(
                                            context,
                                            item,
                                            isSelf: isSelf,
                                          ),
                                        ),
                                        if (!isSelf)
                                          IconButton(
                                            tooltip: 'Padam Pengguna',
                                            icon: const Icon(
                                              LucideIcons.trash2,
                                              size: 16,
                                              color: AppColors.rose,
                                            ),
                                            onPressed: () =>
                                                _confirmDeleteUser(
                                              context,
                                              item,
                                            ),
                                          ),
                                      ],
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _statPill(
    BuildContext context, {
    required String label,
    required Color bg,
    required Color fg,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(100),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: fg,
          fontSize: 10,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }

  Widget _filterChip(BuildContext context, String label, String value) {
    final selected = _roleFilter == value;
    return GestureDetector(
      onTap: () => setState(() => _roleFilter = value),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: selected
              ? AppColors.emerald.withValues(alpha: 0.18)
              : AppColors.cardFillOf(context),
          borderRadius: BorderRadius.circular(100),
          border: Border.all(
            color: selected
                ? AppColors.emerald
                : AppColors.surfaceBorderOf(context),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected
                ? AppColors.emerald
                : AppColors.textSecondaryOf(context),
            fontSize: 11,
            fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Future<void> _showCreateAdminDialog(BuildContext context) async {
    final nameCtrl = TextEditingController();
    final emailCtrl = TextEditingController();
    final passCtrl = TextEditingController();
    bool obscure = true;
    bool submitting = false;
    String? errorMsg;

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text(
            'Cipta Akaun Admin',
            style: TextStyle(
              color: AppColors.textPrimaryOf(context),
              fontWeight: FontWeight.w900,
              fontSize: 15,
            ),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Akaun admin baharu boleh terus log masuk dan mengurus senario serta panduan.',
                  style: TextStyle(
                    color: AppColors.textSecondaryOf(context),
                    fontSize: 11,
                  ),
                ),
                const SizedBox(height: 12),
                CustomTextField(
                  controller: nameCtrl,
                  hintText: 'Nama Penuh Admin',
                ),
                const SizedBox(height: 10),
                CustomTextField(
                  controller: emailCtrl,
                  hintText: 'admin@safestep.com',
                  keyboardType: TextInputType.emailAddress,
                ),
                const SizedBox(height: 10),
                CustomTextField(
                  controller: passCtrl,
                  hintText: 'Kata Laluan (min 6 aksara)',
                  obscureText: obscure,
                  suffixIcon: IconButton(
                    icon: Icon(
                      obscure ? LucideIcons.eyeOff : LucideIcons.eye,
                      size: 16,
                      color: AppColors.textMutedOf(context),
                    ),
                    onPressed: () =>
                        setDialogState(() => obscure = !obscure),
                  ),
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
              onPressed: submitting ? null : () => Navigator.pop(ctx),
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
              onPressed: submitting
                  ? null
                  : () async {
                      if (nameCtrl.text.trim().isEmpty ||
                          !emailCtrl.text.contains('@') ||
                          passCtrl.text.length < 6) {
                        setDialogState(() {
                          errorMsg =
                              'Sila isi nama, e-mel sah, dan kata laluan minimum 6 aksara.';
                        });
                        return;
                      }
                      setDialogState(() {
                        submitting = true;
                        errorMsg = null;
                      });
                      final err = await Provider.of<UserManagementProvider>(
                        context,
                        listen: false,
                      ).createAdminAccount(
                        email: emailCtrl.text,
                        password: passCtrl.text,
                        fullName: nameCtrl.text,
                      );
                      if (!ctx.mounted) return;
                      if (err != null) {
                        setDialogState(() {
                          submitting = false;
                          errorMsg = err;
                        });
                        return;
                      }
                      Navigator.pop(ctx);
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Akaun Admin berjaya dicipta.'),
                          ),
                        );
                      }
                    },
              child: Text(
                submitting ? 'Mencipta...' : 'Cipta Admin',
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
          ],
        ),
      ),
    );
    nameCtrl.dispose();
    emailCtrl.dispose();
    passCtrl.dispose();
  }

  Future<void> _showEditUserDialog(
    BuildContext context,
    ManagedUser user, {
    required bool isSelf,
  }) async {
    final nameCtrl = TextEditingController(text: user.fullName);
    String selectedRole = user.role;
    bool submitting = false;
    String? errorMsg;

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text(
            'Edit Pengguna',
            style: TextStyle(
              color: AppColors.textPrimaryOf(context),
              fontWeight: FontWeight.w900,
              fontSize: 15,
            ),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user.email,
                  style: TextStyle(
                    color: AppColors.textMutedOf(context),
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 12),
                CustomTextField(
                  controller: nameCtrl,
                  hintText: 'Nama Penuh',
                ),
                const SizedBox(height: 12),
                Text(
                  'Peranan',
                  style: TextStyle(
                    color: AppColors.textPrimaryOf(context),
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 6),
                DropdownButtonFormField<String>(
                  initialValue: selectedRole,
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: AppColors.canvasOf(context),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 10),
                  ),
                  items: const [
                    DropdownMenuItem(value: 'user', child: Text('Pengguna')),
                    DropdownMenuItem(value: 'admin', child: Text('Admin')),
                    DropdownMenuItem(
                        value: 'super_admin', child: Text('Super Admin')),
                  ],
                  onChanged: isSelf
                      ? null
                      : (val) {
                          if (val != null) {
                            setDialogState(() => selectedRole = val);
                          }
                        },
                ),
                if (isSelf) ...[
                  const SizedBox(height: 6),
                  Text(
                    'Peranan akaun anda sendiri tidak boleh diturunkan.',
                    style: TextStyle(
                      color: AppColors.textMutedOf(context),
                      fontSize: 10,
                    ),
                  ),
                ],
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
              onPressed: submitting ? null : () => Navigator.pop(ctx),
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
              onPressed: submitting
                  ? null
                  : () async {
                      if (nameCtrl.text.trim().isEmpty) {
                        setDialogState(() {
                          errorMsg = 'Nama penuh tidak boleh kosong.';
                        });
                        return;
                      }
                      setDialogState(() {
                        submitting = true;
                        errorMsg = null;
                      });
                      final err = await Provider.of<UserManagementProvider>(
                        context,
                        listen: false,
                      ).updateUser(
                        userId: user.id,
                        fullName: nameCtrl.text,
                        role: selectedRole,
                      );
                      if (!ctx.mounted) return;
                      if (err != null) {
                        setDialogState(() {
                          submitting = false;
                          errorMsg = err;
                        });
                        return;
                      }
                      Navigator.pop(ctx);
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Maklumat pengguna dikemas kini.'),
                          ),
                        );
                      }
                    },
              child: Text(
                submitting ? 'Menyimpan...' : 'Simpan',
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
          ],
        ),
      ),
    );
    nameCtrl.dispose();
  }

  Future<void> _confirmDeleteUser(
    BuildContext context,
    ManagedUser user,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          'Padam Pengguna?',
          style: TextStyle(
            color: AppColors.textPrimaryOf(context),
            fontWeight: FontWeight.w900,
            fontSize: 15,
          ),
        ),
        content: Text(
          'Akaun "${user.displayName}" (${user.email}) akan dipadamkan secara kekal.',
          style: TextStyle(
            color: AppColors.textSecondaryOf(context),
            fontSize: 12,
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
      final err = await Provider.of<UserManagementProvider>(
        context,
        listen: false,
      ).deleteUser(user.id);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              err ?? 'Pengguna "${user.displayName}" telah dipadam.',
            ),
          ),
        );
      }
    }
  }
}
