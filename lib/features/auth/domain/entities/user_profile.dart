import 'package:equatable/equatable.dart';

/// Represents an on-device local authenticated user account.
/// All user profile attributes are stored strictly in local encrypted Hive boxes.
class UserProfile extends Equatable {
  final String id;
  final String fullName;
  final String email;
  final String passwordHash;
  final bool isBiometricsEnabled;
  final DateTime createdAt;
  final DateTime lastLoginAt;

  const UserProfile({
    required this.id,
    required this.fullName,
    required this.email,
    required this.passwordHash,
    this.isBiometricsEnabled = true,
    required this.createdAt,
    required this.lastLoginAt,
  });

  UserProfile copyWith({
    String? id,
    String? fullName,
    String? email,
    String? passwordHash,
    bool? isBiometricsEnabled,
    DateTime? createdAt,
    DateTime? lastLoginAt,
  }) {
    return UserProfile(
      id: id ?? this.id,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      passwordHash: passwordHash ?? this.passwordHash,
      isBiometricsEnabled: isBiometricsEnabled ?? this.isBiometricsEnabled,
      createdAt: createdAt ?? this.createdAt,
      lastLoginAt: lastLoginAt ?? this.lastLoginAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        fullName,
        email,
        passwordHash,
        isBiometricsEnabled,
        createdAt,
        lastLoginAt,
      ];
}
