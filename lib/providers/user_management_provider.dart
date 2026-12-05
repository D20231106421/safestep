import 'package:flutter/foundation.dart';
import '../services/cloud_sync_service.dart';

class ManagedUser {
  final String id;
  final String email;
  final String fullName;
  final String role; // 'user' | 'admin' | 'super_admin'
  final DateTime? lastActive;
  final DateTime? createdAt;

  const ManagedUser({
    required this.id,
    required this.email,
    required this.fullName,
    required this.role,
    this.lastActive,
    this.createdAt,
  });

  String get displayName {
    if (fullName.trim().isNotEmpty) return fullName.trim();
    if (email.contains('@')) return email.split('@').first;
    return 'Pengguna';
  }

  String get roleLabel {
    switch (role) {
      case 'super_admin':
        return 'Super Admin';
      case 'admin':
        return 'Admin';
      default:
        return 'Pengguna';
    }
  }
}

class UserManagementProvider with ChangeNotifier {
  List<ManagedUser> _users = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<ManagedUser> get users => _users;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> loadUsers() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _users = await CloudSyncService.instance.fetchAllUsers();
    } catch (e) {
      _errorMessage = 'Gagal memuatkan senarai pengguna.';
      debugPrint('UserManagementProvider: loadUsers error: $e');
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<String?> createAdminAccount({
    required String email,
    required String password,
    required String fullName,
  }) async {
    _errorMessage = null;
    final err = await CloudSyncService.instance.createAdminAccount(
      email: email,
      password: password,
      fullName: fullName,
    );
    if (err == null) {
      await loadUsers();
    } else {
      _errorMessage = err;
      notifyListeners();
    }
    return err;
  }

  Future<String?> updateUser({
    required String userId,
    required String fullName,
    required String role,
  }) async {
    _errorMessage = null;
    final err = await CloudSyncService.instance.updateManagedUser(
      userId: userId,
      fullName: fullName,
      role: role,
    );
    if (err == null) {
      await loadUsers();
    } else {
      _errorMessage = err;
      notifyListeners();
    }
    return err;
  }

  Future<String?> deleteUser(String userId) async {
    _errorMessage = null;
    final err = await CloudSyncService.instance.deleteManagedUser(userId);
    if (err == null) {
      _users = _users.where((u) => u.id != userId).toList();
      notifyListeners();
    } else {
      _errorMessage = err;
      notifyListeners();
    }
    return err;
  }
}
