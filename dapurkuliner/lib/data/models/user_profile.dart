class UserProfile {
  final String name;
  final String email;
  final String role;
  final List<String> favoriteCategories;
  final List<String> savedMenuIds;
  final String avatarUrl;
  final String avatarPath;
  final bool isGuest;
  final bool enableNewRestaurantNotif;

  const UserProfile({
    required this.name,
    required this.email,
    this.role = 'user',
    this.favoriteCategories = const [],
    this.savedMenuIds = const [],
    this.avatarUrl = '',
    this.avatarPath = '',
    this.isGuest = false,
    this.enableNewRestaurantNotif = true,
  });

  bool get isAdmin => role == 'admin' && !isGuest;

  String get initials {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return 'DK';
    final parts = trimmed.split(RegExp(r'\s+'));
    if (parts.length == 1) return parts[0][0].toUpperCase();
    return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
  }

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      name: json['name'] as String? ?? '',
      email: json['email'] as String? ?? '',
      role: json['role'] as String? ?? 'user',
      favoriteCategories: (json['favoriteCategories'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      savedMenuIds: (json['savedMenuIds'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      avatarUrl: json['avatarUrl'] as String? ?? '',
      avatarPath: json['avatarPath'] as String? ?? '',
      isGuest: json['isGuest'] as bool? ?? false,
      enableNewRestaurantNotif:
          json['enableNewRestaurantNotif'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'email': email,
      'role': role,
      'favoriteCategories': favoriteCategories,
      'savedMenuIds': savedMenuIds,
      'avatarUrl': avatarUrl,
      'avatarPath': avatarPath,
      'isGuest': isGuest,
      'enableNewRestaurantNotif': enableNewRestaurantNotif,
    };
  }

  UserProfile copyWith({
    String? name,
    String? email,
    String? role,
    List<String>? favoriteCategories,
    List<String>? savedMenuIds,
    String? avatarUrl,
    String? avatarPath,
    bool? isGuest,
    bool? enableNewRestaurantNotif,
  }) {
    return UserProfile(
      name: name ?? this.name,
      email: email ?? this.email,
      role: role ?? this.role,
      favoriteCategories: favoriteCategories ?? this.favoriteCategories,
      savedMenuIds: savedMenuIds ?? this.savedMenuIds,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      avatarPath: avatarPath ?? this.avatarPath,
      isGuest: isGuest ?? this.isGuest,
      enableNewRestaurantNotif:
          enableNewRestaurantNotif ?? this.enableNewRestaurantNotif,
    );
  }
}
