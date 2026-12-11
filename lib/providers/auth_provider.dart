import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../supabase_options.dart';

enum UserRole { guest, user, admin, superAdmin }

class AuthProvider with ChangeNotifier {
  User? _user;
  UserRole _role = UserRole.guest;
  String? _fullName;
  bool _isLoading = false;
  String? _errorMessage;
  StreamSubscription<AuthState>? _authSub;

  /// Optional callback invoked when the authenticated user changes (login/logout).
  VoidCallback? onAuthChanged;

  User? get currentUser => _user;
  UserRole get role => _role;
  String? get fullName => _fullName;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  bool get isLoggedIn => _user != null;
  bool get isAdmin =>
      _role == UserRole.admin || _role == UserRole.superAdmin;
  bool get isSuperAdmin => _role == UserRole.superAdmin;

  String get displayName {
    if (_fullName != null && _fullName!.trim().isNotEmpty) {
      return _fullName!.trim();
    }
    final email = _user?.email;
    if (email != null && email.contains('@')) {
      return email.split('@').first;
    }
    return 'Tetamu';
  }

  String get roleLabel {
    switch (_role) {
      case UserRole.user:
        return 'Pengguna';
      case UserRole.admin:
        return 'Admin';
      case UserRole.superAdmin:
        return 'Super Admin';
      case UserRole.guest:
        return 'Tetamu';
    }
  }

  Future<void> init() async {
    if (!SupabaseOptions.isConfigured) return;
    final auth = Supabase.instance.client.auth;
    _user = auth.currentUser;
    if (_user != null) {
      await _loadUserProfile(_user!.id);
    }

    _authSub?.cancel();
    _authSub = auth.onAuthStateChange.listen((data) async {
      final previousUserId = _user?.id;
      _user = data.session?.user;
      if (_user != null) {
        await _loadUserProfile(_user!.id);
      } else {
        _role = UserRole.guest;
        _fullName = null;
      }
      notifyListeners();
      if (previousUserId != _user?.id) {
        onAuthChanged?.call();
      }
    });
  }

  Future<void> _loadUserProfile(String userId) async {
    try {
      final client = Supabase.instance.client;
      final row = await client
          .from('users')
          .select('full_name, role')
          .eq('id', userId)
          .maybeSingle();

      if (row != null) {
        _fullName = row['full_name'] as String?;
        _role = _parseRole(row['role'] as String?);
      } else {
        final meta = _user?.userMetadata ?? {};
        _fullName = (meta['full_name'] ?? meta['name']) as String?;
        _role = _parseRole(meta['role'] as String? ?? 'user');
      }
    } catch (e) {
      debugPrint('AuthProvider: Error loading user profile: $e');
      _role = UserRole.user;
    }
    notifyListeners();
  }

  UserRole _parseRole(String? value) {
    switch (value?.toLowerCase().trim()) {
      case 'user':
      case 'elder':      // backward-compat with existing DB rows
      case 'caregiver':  // backward-compat with existing DB rows
        return UserRole.user;
      case 'admin':
        return UserRole.admin;
      case 'super_admin':
        return UserRole.superAdmin;
      default:
        return UserRole.user;
    }
  }

  void clearError() {
    if (_errorMessage != null) {
      _errorMessage = null;
      notifyListeners();
    }
  }

  Future<bool> signInWithEmail({
    required String email,
    required String password,
  }) async {
    if (!SupabaseOptions.isConfigured) {
      _errorMessage = 'Supabase belum dikonfigurasi.';
      notifyListeners();
      return false;
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final res = await Supabase.instance.client.auth.signInWithPassword(
        email: email.trim(),
        password: password,
      );
      _user = res.user;
      if (_user != null) {
        await _loadUserProfile(_user!.id);
      }
      _isLoading = false;
      notifyListeners();
      return _user != null;
    } on AuthException catch (e) {
      _errorMessage = _mapAuthError(e.message);
      _isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      _errorMessage = 'Ralat log masuk. Sila cuba lagi.';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> signUpWithEmail({
    required String email,
    required String password,
    required String fullName,
    required String role, // always 'user' for self-registered accounts
  }) async {
    if (!SupabaseOptions.isConfigured) {
      _errorMessage = 'Supabase belum dikonfigurasi.';
      notifyListeners();
      return false;
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    const safeRole = 'user';

    try {
      final res = await Supabase.instance.client.auth.signUp(
        email: email.trim(),
        password: password,
        data: {
          'full_name': fullName.trim(),
          'role': safeRole,
        },
      );
      _user = res.user;
      if (_user != null && res.session != null) {
        await _loadUserProfile(_user!.id);
      }
      _isLoading = false;
      notifyListeners();
      return res.user != null;
    } on AuthException catch (e) {
      _errorMessage = _mapAuthError(e.message);
      _isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      _errorMessage = 'Ralat pendaftaran. Sila cuba lagi.';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateProfile({
    required String fullName,
    String? newPassword,
  }) async {
    if (!SupabaseOptions.isConfigured || _user == null) {
      _errorMessage = 'Sila log masuk terlebih dahulu.';
      notifyListeners();
      return false;
    }

    final trimmedName = fullName.trim();
    if (trimmedName.isEmpty) {
      _errorMessage = 'Nama penuh tidak boleh kosong.';
      notifyListeners();
      return false;
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final client = Supabase.instance.client;
      await client
          .from('users')
          .update({'full_name': trimmedName})
          .eq('id', _user!.id);

      final hasNewPassword =
          newPassword != null && newPassword.trim().isNotEmpty;
      final res = await client.auth.updateUser(
        UserAttributes(
          password: hasNewPassword ? newPassword : null,
          data: {'full_name': trimmedName},
        ),
      );

      if (res.user != null) {
        _user = res.user;
      }
      _fullName = trimmedName;
      _isLoading = false;
      notifyListeners();
      return true;
    } on AuthException catch (e) {
      _errorMessage = _mapAuthError(e.message);
      _isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      _errorMessage = 'Gagal mengemas kini profil. Sila cuba lagi.';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteOwnAccount() async {
    if (!SupabaseOptions.isConfigured || _user == null) {
      _errorMessage = 'Sila log masuk terlebih dahulu.';
      notifyListeners();
      return false;
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final client = Supabase.instance.client;
      await client.rpc('delete_own_account');
      try {
        await client.auth.signOut();
      } catch (_) {}
      _user = null;
      _role = UserRole.guest;
      _fullName = null;
      _isLoading = false;
      notifyListeners();
      onAuthChanged?.call();
      return true;
    } on PostgrestException catch (e) {
      _errorMessage = e.message.isNotEmpty
          ? e.message
          : 'Gagal memadam akaun. Sila pastikan fungsi pangkalan data telah dikemas kini.';
      _isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      _errorMessage = 'Gagal memadam akaun. Sila cuba lagi.';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> signOut() async {
    if (!SupabaseOptions.isConfigured) return;
    _isLoading = true;
    notifyListeners();
    try {
      await Supabase.instance.client.auth.signOut();
      _user = null;
      _role = UserRole.guest;
      _fullName = null;
      _errorMessage = null;
    } catch (e) {
      debugPrint('AuthProvider: Sign out error: $e');
    }
    _isLoading = false;
    notifyListeners();
  }

  String _mapAuthError(String msg) {
    final lower = msg.toLowerCase();
    if (lower.contains('invalid login credentials')) {
      return 'E-mel atau kata laluan tidak tepat.';
    }
    if (lower.contains('email not confirmed')) {
      return 'Sila sahkan e-mel anda terlebih dahulu sebelum log masuk.';
    }
    if (lower.contains('already registered') || lower.contains('user already exists')) {
      return 'E-mel ini telah berdaftar. Sila log masuk.';
    }
    if (lower.contains('password should be at least')) {
      return 'Kata laluan mestilah sekurang-kurangnya 6 aksara.';
    }
    if (lower.contains('unable to validate email address')) {
      return 'Format e-mel tidak sah.';
    }
    return msg;
  }

  @override
  void dispose() {
    _authSub?.cancel();
    super.dispose();
  }
}
