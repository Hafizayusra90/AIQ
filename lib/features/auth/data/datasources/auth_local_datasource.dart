import 'package:adapt_iq/core/constants/app_constants.dart';
import 'package:adapt_iq/core/storage/local_storage_interface.dart';
import 'package:adapt_iq/features/auth/data/models/user_profile_model.dart';

abstract class AuthLocalDataSource {
  Future<void> saveUser(UserProfileModel user);
  Future<UserProfileModel?> getUserByEmail(String email);
  Future<UserProfileModel?> getCurrentSessionUser();
  Future<void> setCurrentSessionUser(UserProfileModel? user);
  Future<void> clearCurrentSession();
}

class AuthLocalDataSourceImpl implements AuthLocalDataSource {
  final ILocalStorageService _storage;

  static const String _sessionUserKey = 'auth_current_session_user';
  static const String _usersListPrefix = 'auth_user_record_';

  AuthLocalDataSourceImpl(this._storage);

  @override
  Future<void> saveUser(UserProfileModel user) async {
    // Save to user store by email
    await _storage.put(
      AppConstants.userPreferencesBoxName,
      '$_usersListPrefix${user.email.toLowerCase().trim()}',
      user.toMap(),
    );
  }

  @override
  Future<UserProfileModel?> getUserByEmail(String email) async {
    final cleanEmail = email.toLowerCase().trim();
    final raw = _storage.get<dynamic>(
      AppConstants.userPreferencesBoxName,
      '$_usersListPrefix$cleanEmail',
    );

    if (raw != null) {
      return UserProfileModel.fromMap(Map<String, dynamic>.from(raw as Map));
    }

    // Default seeded local user for instant evaluation
    if (cleanEmail == 'architect@adaptiq.local' || cleanEmail == 'architect') {
      final defaultUser = UserProfileModel(
        id: 'user_seed_01',
        fullName: 'Lead Systems Architect',
        email: 'architect@adaptiq.local',
        passwordHash: 'adaptiq123',
        isBiometricsEnabled: true,
        createdAt: DateTime.now().subtract(const Duration(days: 30)),
        lastLoginAt: DateTime.now(),
      );
      await saveUser(defaultUser);
      return defaultUser;
    }

    return null;
  }

  @override
  Future<UserProfileModel?> getCurrentSessionUser() async {
    final raw = _storage.get<dynamic>(
      AppConstants.userPreferencesBoxName,
      _sessionUserKey,
    );

    if (raw == null) return null;
    return UserProfileModel.fromMap(Map<String, dynamic>.from(raw as Map));
  }

  @override
  Future<void> setCurrentSessionUser(UserProfileModel? user) async {
    if (user == null) {
      await clearCurrentSession();
      return;
    }
    await _storage.put(
      AppConstants.userPreferencesBoxName,
      _sessionUserKey,
      user.toMap(),
    );
  }

  @override
  Future<void> clearCurrentSession() async {
    await _storage.delete(AppConstants.userPreferencesBoxName, _sessionUserKey);
  }
}
