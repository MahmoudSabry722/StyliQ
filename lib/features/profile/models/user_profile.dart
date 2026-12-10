import 'package:equatable/equatable.dart';

/// Persisted user profile model stored in SQLite `user_profile` table.
class UserProfile extends Equatable {
  const UserProfile({
    this.id = 1,
    required this.name,
    required this.handle,
    required this.email,
    this.phone = '',
    this.stylingBias = 'Feminine',
    this.city = '',
    this.avatarPath,
    this.firebaseUid,
    this.membershipTier = 'ATELIER SALON MEMBER',
    this.isGuest = false,
    this.isAuthenticated = false,
    this.createdAt = '',
    this.updatedAt = '',
  });

  final int id;
  final String name;
  final String handle;
  final String email;
  final String phone;
  final String stylingBias;
  final String city;
  final String? avatarPath;

  /// Firebase uid of the account that owns this row, null for guest mode.
  final String? firebaseUid;
  final String membershipTier;
  final bool isGuest;
  final bool isAuthenticated;
  final String createdAt;
  final String updatedAt;

  String get firstName {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return 'Alex';
    return trimmed.split(RegExp(r'\s+')).first;
  }

  UserProfile copyWith({
    int? id,
    String? name,
    String? handle,
    String? email,
    String? phone,
    String? stylingBias,
    String? city,
    String? avatarPath,
    bool clearAvatarPath = false,
    String? firebaseUid,
    String? membershipTier,
    bool? isGuest,
    bool? isAuthenticated,
    String? createdAt,
    String? updatedAt,
  }) {
    return UserProfile(
      id: id ?? this.id,
      name: name ?? this.name,
      handle: handle ?? this.handle,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      stylingBias: stylingBias ?? this.stylingBias,
      city: city ?? this.city,
      avatarPath: clearAvatarPath ? null : (avatarPath ?? this.avatarPath),
      firebaseUid: firebaseUid ?? this.firebaseUid,
      membershipTier: membershipTier ?? this.membershipTier,
      isGuest: isGuest ?? this.isGuest,
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, Object?> toMap() => {
        'id': id,
        'name': name,
        'handle': handle,
        'email': email,
        'phone': phone,
        'styling_bias': stylingBias,
        'city': city,
        'avatar_path': avatarPath,
        'firebase_uid': firebaseUid,
        'membership_tier': membershipTier,
        'is_guest': isGuest ? 1 : 0,
        'is_authenticated': isAuthenticated ? 1 : 0,
        'created_at': createdAt,
        'updated_at': updatedAt,
      };

  factory UserProfile.fromMap(Map<String, Object?> map) {
    return UserProfile(
      id: (map['id'] as int?) ?? 1,
      name: (map['name'] as String?) ?? '',
      handle: (map['handle'] as String?) ?? '',
      email: (map['email'] as String?) ?? '',
      phone: (map['phone'] as String?) ?? '',
      stylingBias: (map['styling_bias'] as String?) ?? 'Feminine',
      city: (map['city'] as String?) ?? '',
      avatarPath: map['avatar_path'] as String?,
      firebaseUid: map['firebase_uid'] as String?,
      membershipTier:
          (map['membership_tier'] as String?) ?? 'ATELIER SALON MEMBER',
      isGuest: ((map['is_guest'] as int?) ?? 0) == 1,
      isAuthenticated: ((map['is_authenticated'] as int?) ?? 0) == 1,
      createdAt: (map['created_at'] as String?) ?? '',
      updatedAt: (map['updated_at'] as String?) ?? '',
    );
  }

  @override
  List<Object?> get props => [
        id,
        name,
        handle,
        email,
        phone,
        stylingBias,
        city,
        avatarPath,
        firebaseUid,
        membershipTier,
        isGuest,
        isAuthenticated,
        createdAt,
        updatedAt,
      ];
}
