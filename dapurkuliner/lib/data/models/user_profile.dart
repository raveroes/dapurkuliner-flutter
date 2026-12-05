class UserProfile {
  final String name;
  final String email;
  final List<String> favoriteCategories;
  final String avatarUrl;
  final String avatarPath;
  final bool isGuest;
  final bool enableNewRestaurantNotif;

  const UserProfile({
    required this.name,
    required this.email,
    this.favoriteCategories = const [],
    this.avatarUrl =
        'https://lh3.googleusercontent.com/aida-public/AB6AXuD3TALMR7IKPJDvmaY7XlA00Ovg4KJDAcHYHB_DLIlLn_jALMFmkU818kQzieUIB6o5zB9lJ9RmPw_2L7PZ_GOfZFY4EQEqxi05LbYk0tHoZBcOGTZckI5FETsyixO4CbouiDjcmGznOscDNChBpeVG_oXx4dDyxesTmQEkFmoH8naWKettQfNiN3WjDVlvwQJ3bFQX7WCpsUnHdutw5fZXEJJEpyIG1byHs47YPtqVyDy0C8KeI1LY',
    this.avatarPath = '',
    this.isGuest = false,
    this.enableNewRestaurantNotif = true,
  });

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      name: json['name'] as String? ?? 'Raafi Averoes',
      email: json['email'] as String? ?? 'raafi@mhs.polimedia.ac.id',
      favoriteCategories: (json['favoriteCategories'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      avatarUrl: json['avatarUrl'] as String? ??
          'https://lh3.googleusercontent.com/aida-public/AB6AXuD3TALMR7IKPJDvmaY7XlA00Ovg4KJDAcHYHB_DLIlLn_jALMFmkU818kQzieUIB6o5zB9lJ9RmPw_2L7PZ_GOfZFY4EQEqxi05LbYk0tHoZBcOGTZckI5FETsyixO4CbouiDjcmGznOscDNChBpeVG_oXx4dDyxesTmQEkFmoH8naWKettQfNiN3WjDVlvwQJ3bFQX7WCpsUnHdutw5fZXEJJEpyIG1byHs47YPtqVyDy0C8KeI1LY',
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
      'favoriteCategories': favoriteCategories,
      'avatarUrl': avatarUrl,
      'avatarPath': avatarPath,
      'isGuest': isGuest,
      'enableNewRestaurantNotif': enableNewRestaurantNotif,
    };
  }

  UserProfile copyWith({
    String? name,
    String? email,
    List<String>? favoriteCategories,
    String? avatarUrl,
    String? avatarPath,
    bool? isGuest,
    bool? enableNewRestaurantNotif,
  }) {
    return UserProfile(
      name: name ?? this.name,
      email: email ?? this.email,
      favoriteCategories: favoriteCategories ?? this.favoriteCategories,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      avatarPath: avatarPath ?? this.avatarPath,
      isGuest: isGuest ?? this.isGuest,
      enableNewRestaurantNotif:
          enableNewRestaurantNotif ?? this.enableNewRestaurantNotif,
    );
  }
}
