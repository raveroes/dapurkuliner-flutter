import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/user_profile.dart';

class AuthAccount {
  final String id;
  final String name;
  final String email;
  final String password;
  final String role;
  final String avatarUrl;
  final String avatarPath;
  final List<String> favoriteCategories;
  final List<String> savedMenuIds;
  final bool enableNewRestaurantNotif;

  const AuthAccount({
    this.id = '',
    required this.name,
    required this.email,
    required this.password,
    this.role = 'user',
    this.avatarUrl = '',
    this.avatarPath = '',
    this.favoriteCategories = const [],
    this.savedMenuIds = const [],
    this.enableNewRestaurantNotif = true,
  });

  factory AuthAccount.fromMap(Map<String, dynamic> map) {
    return AuthAccount(
      id: map['id'] as String? ?? '',
      name: map['name'] as String? ?? '',
      email: map['email'] as String? ?? '',
      password: map['password'] as String? ?? '',
      role: map['role'] as String? ?? 'user',
      avatarUrl: (map['avatar_url'] ?? map['avatarUrl']) as String? ?? '',
      avatarPath: (map['avatar_path'] ?? map['avatarPath']) as String? ?? '',
      favoriteCategories:
          ((map['favorite_categories'] ?? map['favoriteCategories'])
                      as List<dynamic>?)
                  ?.map((e) => e.toString())
                  .toList() ??
              const [],
      savedMenuIds:
          ((map['saved_menu_ids'] ?? map['savedMenuIds']) as List<dynamic>?)
                  ?.map((e) => e.toString())
                  .toList() ??
              const [],
      enableNewRestaurantNotif: (map['enable_new_restaurant_notif'] ??
              map['enableNewRestaurantNotif']) as bool? ??
          true,
    );
  }

  Map<String, dynamic> toSupabaseMap() => {
        if (id.isNotEmpty) 'id': id,
        'name': name,
        'email': email,
        'password': password,
        'role': role,
        'avatar_url': avatarUrl,
        'avatar_path': avatarPath,
        'favorite_categories': favoriteCategories,
        'saved_menu_ids': savedMenuIds,
        'enable_new_restaurant_notif': enableNewRestaurantNotif,
      };

  AuthAccount copyWith({
    String? id,
    String? name,
    String? email,
    String? password,
    String? role,
    String? avatarUrl,
    String? avatarPath,
    List<String>? favoriteCategories,
    List<String>? savedMenuIds,
    bool? enableNewRestaurantNotif,
  }) {
    return AuthAccount(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      password: password ?? this.password,
      role: role ?? this.role,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      avatarPath: avatarPath ?? this.avatarPath,
      favoriteCategories: favoriteCategories ?? this.favoriteCategories,
      savedMenuIds: savedMenuIds ?? this.savedMenuIds,
      enableNewRestaurantNotif:
          enableNewRestaurantNotif ?? this.enableNewRestaurantNotif,
    );
  }

  UserProfile toUserProfile() => UserProfile(
        name: name,
        email: email,
        role: role,
        avatarUrl: avatarUrl,
        avatarPath: avatarPath,
        favoriteCategories: List<String>.from(favoriteCategories),
        savedMenuIds: List<String>.from(savedMenuIds),
        isGuest: false,
        enableNewRestaurantNotif: enableNewRestaurantNotif,
      );
}

class AuthRepository extends ChangeNotifier {
  static const String _currentEmailKey = 'current_user_email';
  static final RegExp _emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  SupabaseClient get _client => Supabase.instance.client;

  AuthAccount? _currentAccount;
  String? _currentUserEmail;
  bool _isLoaded = false;
  String? _errorMessage;

  bool get isLoaded => _isLoaded;
  String? get currentUserEmail => _currentUserEmail;
  AuthAccount? get currentUser => _currentAccount;
  String? get errorMessage => _errorMessage;

  AuthRepository() {
    loadAccounts();
  }

  Future<void> loadAccounts() async {
    _errorMessage = null;
    try {
      final prefs = await SharedPreferences.getInstance();
      _currentUserEmail = prefs.getString(_currentEmailKey);

      if (_currentUserEmail != null && _currentUserEmail!.trim().isNotEmpty) {
        final cleanEmail = _currentUserEmail!.trim().toLowerCase();
        final row = await _client
            .from('app_users')
            .select()
            .eq('email', cleanEmail)
            .maybeSingle();

        if (row != null) {
          _currentAccount = AuthAccount.fromMap(row);
        } else {
          _currentAccount = null;
          _currentUserEmail = null;
          await prefs.remove(_currentEmailKey);
        }
      }
    } catch (e) {
      _errorMessage = 'Gagal memuat sesi akun: $e';
      debugPrint('Error loading auth session from Supabase: $e');
    } finally {
      _isLoaded = true;
      notifyListeners();
    }
  }

  /// Returns null on success, or an error message on validation/auth failure.
  Future<String?> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final cleanName = name.trim();
    final cleanEmail = email.trim().toLowerCase();

    if (cleanName.isEmpty) return 'Nama lengkap wajib diisi';
    if (!_emailRegex.hasMatch(cleanEmail)) return 'Format email tidak valid';
    if (password.length < 6) return 'Password minimal 6 karakter';

    try {
      final existing = await _client
          .from('app_users')
          .select('id')
          .eq('email', cleanEmail)
          .maybeSingle();

      if (existing != null) {
        return 'Email sudah terdaftar';
      }

      final newAccount = AuthAccount(
        id: 'user_${DateTime.now().millisecondsSinceEpoch}',
        name: cleanName,
        email: cleanEmail,
        password: password,
        role: 'user',
      );

      await _client.from('app_users').insert(newAccount.toSupabaseMap());

      _currentAccount = newAccount;
      _currentUserEmail = cleanEmail;
      _isLoaded = true;
      _errorMessage = null;

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_currentEmailKey, cleanEmail);
      notifyListeners();
      return null;
    } catch (e) {
      _errorMessage = 'Gagal mendaftar: $e';
      debugPrint('Error registering user in Supabase: $e');
      return 'Gagal terhubung ke server. Periksa koneksi internet Anda.';
    }
  }

  /// Returns null on success, or an error message on failure.
  Future<String?> login({
    required String email,
    required String password,
  }) async {
    final cleanEmail = email.trim().toLowerCase();
    if (cleanEmail.isEmpty) return 'Email wajib diisi';

    try {
      final row = await _client
          .from('app_users')
          .select()
          .eq('email', cleanEmail)
          .maybeSingle();

      if (row == null) return 'Email belum terdaftar';

      final found = AuthAccount.fromMap(row);
      if (found.password != password) return 'Password salah';

      _currentAccount = found;
      _currentUserEmail = found.email;
      _isLoaded = true;
      _errorMessage = null;

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_currentEmailKey, found.email);
      notifyListeners();
      return null;
    } catch (e) {
      _errorMessage = 'Gagal login: $e';
      debugPrint('Error logging in via Supabase: $e');
      return 'Gagal terhubung ke server. Periksa koneksi internet Anda.';
    }
  }

  Future<void> syncProfileToAccount(UserProfile profile) async {
    if (profile.isGuest || _currentUserEmail == null) return;
    final previousEmail = _currentUserEmail!.trim().toLowerCase();
    final updatedEmail = profile.email.trim().toLowerCase();

    try {
      await _client.from('app_users').update({
        'name': profile.name,
        'email': updatedEmail,
        'avatar_url': profile.avatarUrl,
        'avatar_path': profile.avatarPath,
        'favorite_categories': profile.favoriteCategories,
        'saved_menu_ids': profile.savedMenuIds,
        'enable_new_restaurant_notif': profile.enableNewRestaurantNotif,
      }).eq('email', previousEmail);

      if (_currentAccount != null) {
        _currentAccount = _currentAccount!.copyWith(
          name: profile.name,
          email: updatedEmail,
          avatarUrl: profile.avatarUrl,
          avatarPath: profile.avatarPath,
          favoriteCategories: List<String>.from(profile.favoriteCategories),
          savedMenuIds: List<String>.from(profile.savedMenuIds),
          enableNewRestaurantNotif: profile.enableNewRestaurantNotif,
        );
      }
      _currentUserEmail = updatedEmail;

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_currentEmailKey, updatedEmail);
    } catch (e) {
      _errorMessage = 'Gagal menyinkronkan profil: $e';
      debugPrint('Error syncing profile to Supabase: $e');
    }
  }

  Future<void> logout() async {
    _currentAccount = null;
    _currentUserEmail = null;
    _errorMessage = null;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_currentEmailKey);
    } catch (e) {
      debugPrint('Error clearing session email: $e');
    }
    notifyListeners();
  }
}
