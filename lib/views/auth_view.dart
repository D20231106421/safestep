import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';
import '../app_theme.dart';
import '../providers/auth_provider.dart';
import '../providers/game_provider.dart';
import '../widgets/custom_text_field.dart';
import '../widgets/glass_app_bar.dart';
import '../widgets/glass_card.dart';
import '../widgets/gradient_button.dart';

class AuthView extends StatefulWidget {
  final bool initialSignUp;

  const AuthView({super.key, this.initialSignUp = false});

  @override
  State<AuthView> createState() => _AuthViewState();
}

class _AuthViewState extends State<AuthView> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();

  late bool _isSignUp;
  bool _obscurePassword = true;

  @override
  void initState() {
    super.initState();
    _isSignUp = widget.initialSignUp;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  void _closeAfterAuth() {
    if (!mounted) return;
    if (Navigator.canPop(context)) {
      Navigator.pop(context, true);
    } else {
      Provider.of<GameProvider>(context, listen: false).setGameState('menu');
    }
  }

  Future<void> _submitEmailAuth(AuthProvider auth) async {
    auth.clearError();
    if (!_formKey.currentState!.validate()) return;

    if (_isSignUp) {
      final ok = await auth.signUpWithEmail(
        email: _emailCtrl.text,
        password: _passwordCtrl.text,
        fullName: _nameCtrl.text,
        role: 'user',
      );
      if (!mounted) return;
      if (ok) {
        if (auth.isLoggedIn) {
          _closeAfterAuth();
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Pendaftaran berjaya! Sila semak e-mel anda untuk pengesahan sebelum log masuk.',
              ),
            ),
          );
          setState(() => _isSignUp = false);
        }
      }
    } else {
      final ok = await auth.signInWithEmail(
        email: _emailCtrl.text,
        password: _passwordCtrl.text,
      );
      if (ok && mounted) {
        _closeAfterAuth();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);

    return Scaffold(
      backgroundColor: AppColors.canvasOf(context),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DarkPageHeader(
              title: _isSignUp ? 'Daftar Akaun' : 'Log Masuk',
              subtitle: null,
              onBack: () {
                if (Navigator.canPop(context)) {
                  Navigator.pop(context, false);
                } else {
                  Provider.of<GameProvider>(context, listen: false)
                      .setGameState('menu');
                }
              },
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Mode Toggle (Log Masuk / Daftar)
                    GlassCard(
                      padding: const EdgeInsets.all(6),
                      child: Row(
                        children: [
                          Expanded(
                            child: _buildModeTab(
                              context,
                              label: 'Log Masuk',
                              selected: !_isSignUp,
                              onTap: () {
                                auth.clearError();
                                setState(() => _isSignUp = false);
                              },
                            ),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: _buildModeTab(
                              context,
                              label: 'Daftar Akaun',
                              selected: _isSignUp,
                              onTap: () {
                                auth.clearError();
                                setState(() => _isSignUp = true);
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Info Banner
                    Text(
                      _isSignUp
                          ? 'Daftar akaun Warga Emas atau Penjaga untuk menyimpan rekod latihan anda'
                          : 'Log masuk sebagai Warga Emas atau Penjaga untuk menyimpan rekod latihan anda',
                      style: TextStyle(
                        color: AppColors.textSecondaryOf(context),
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Error banner
                    if (auth.errorMessage != null) ...[
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.roseBadgeBgOf(context),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              LucideIcons.alertCircle,
                              color: AppColors.roseBadgeTextOf(context),
                              size: 16,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                auth.errorMessage!,
                                style: TextStyle(
                                  color: AppColors.roseBadgeTextOf(context),
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                    ],

                    // Form Card
                    GlassCard(
                      padding: const EdgeInsets.all(18),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if (_isSignUp) ...[
                              _fieldLabel(context, 'Nama Penuh'),
                              const SizedBox(height: 6),
                              CustomTextField(
                                controller: _nameCtrl,
                                hintText: 'Contoh: Siti Aminah',
                                prefixIcon: Icon(
                                  LucideIcons.user,
                                  color: AppColors.textMutedOf(context),
                                  size: 16,
                                ),
                                validator: (v) {
                                  if (_isSignUp &&
                                      (v == null || v.trim().isEmpty)) {
                                    return 'Sila masukkan nama penuh';
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: 14),
                            ],

                            _fieldLabel(context, 'Alamat E-mel'),
                            const SizedBox(height: 6),
                            CustomTextField(
                              controller: _emailCtrl,
                              hintText: 'contoh@email.com',
                              keyboardType: TextInputType.emailAddress,
                              prefixIcon: Icon(
                                LucideIcons.mail,
                                color: AppColors.textMutedOf(context),
                                size: 16,
                              ),
                              validator: (v) {
                                if (v == null ||
                                    v.trim().isEmpty ||
                                    !v.contains('@')) {
                                  return 'Sila masukkan alamat e-mel yang sah';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 14),

                            _fieldLabel(context, 'Kata Laluan'),
                            const SizedBox(height: 6),
                            CustomTextField(
                              controller: _passwordCtrl,
                              hintText: 'Minimum 6 aksara',
                              obscureText: _obscurePassword,
                              prefixIcon: Icon(
                                LucideIcons.lock,
                                color: AppColors.textMutedOf(context),
                                size: 16,
                              ),
                              suffixIcon: IconButton(
                                icon: Icon(
                                  _obscurePassword
                                      ? LucideIcons.eyeOff
                                      : LucideIcons.eye,
                                  color: AppColors.textMutedOf(context),
                                  size: 16,
                                ),
                                onPressed: () => setState(
                                  () => _obscurePassword = !_obscurePassword,
                                ),
                              ),
                              validator: (v) {
                                if (v == null || v.length < 6) {
                                  return 'Kata laluan mestilah sekurang-kurangnya 6 aksara';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 20),

                            auth.isLoading
                                ? const Center(
                                    child: Padding(
                                      padding: EdgeInsets.symmetric(vertical: 8),
                                      child: CircularProgressIndicator(
                                        color: AppColors.emerald,
                                        strokeWidth: 3,
                                      ),
                                    ),
                                  )
                                : GradientButton(
                                    label: _isSignUp
                                        ? 'DAFTAR AKAUN'
                                        : 'LOG MASUK',
                                    icon: _isSignUp
                                        ? LucideIcons.userPlus
                                        : LucideIcons.logIn,
                                    gradientColors: const [
                                      Color(0xFF106452),
                                      Color(0xFF106452),
                                    ],
                                    onPressed: () => _submitEmailAuth(auth),
                                  ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildModeTab(
    BuildContext context, {
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(vertical: 11),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFF106452) : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: selected
                ? Colors.white
                : AppColors.textSecondaryOf(context),
            fontSize: 11.5,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }


  Widget _fieldLabel(BuildContext context, String text) {
    return Text(
      text,
      style: TextStyle(
        color: AppColors.textPrimaryOf(context),
        fontSize: 11,
        fontWeight: FontWeight.w800,
      ),
    );
  }
}
