import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/user_profile.dart';
import 'auth_repository.dart';

class UserRepository extends ChangeNotifier {
  static const String _currentEmailKey = 'current_user_email';

  SupabaseClient get _client => Supabase.instance.client;

  UserProfile _profile = const UserProfile(
    name: '',
    email: '',
    role: 'user',
    favoriteCategories: [],
    savedMenuIds: [],
    avatarPath: '',
  );

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  Future<void> Function(UserProfile profile)? onProfileChanged;

  UserProfile get profile => _profile;

  List<String> get savedMenuIds => List.unmodifiable(_profile.savedMenuIds);
  List<String> get favoriteCategories => _profile.favoriteCategories;

  int get savedCount => _profile.savedMenuIds.length;
  int get collectionsCount => _profile.favoriteCategories.length;

  UserRepository({this.onProfileChanged}) {
    loadProfile();
  }

  Future<void> loadProfile() async {
    _errorMessage = null;
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedEmail = prefs.getString(_currentEmailKey);
      if (savedEmail == null || savedEmail.trim().isEmpty) return;

      final row = await _client
          .from('app_users')
          .select()
          .eq('email', savedEmail.trim().toLowerCase())
          .maybeSingle();

      if (row != null) {
        _profile = AuthAccount.fromMap(row).toUserProfile();
        notifyListeners();
      }
    } catch (e) {
      _errorMessage = 'Gagal memuat profil pengguna: $e';
      debugPrint('Error loading user profile from Supabase: $e');
    }
  }

  Future<void> saveProfile() async {
    if (_profile.isGuest || _profile.email.trim().isEmpty) return;
    _errorMessage = null;
    try {
      await onProfileChanged?.call(_profile);
    } catch (e) {
      _errorMessage = 'Gagal menyimpan profil pengguna: $e';
      debugPrint('Error saving user profile to Supabase: $e');
    }
  }

  Future<void> syncFromAccount(AuthAccount account) async {
    _profile = account.toUserProfile();
    _errorMessage = null;
    notifyListeners();
  }

  Future<void> clearSession() async {
    _profile = const UserProfile(
      name: '',
      email: '',
      role: 'user',
      favoriteCategories: [],
      savedMenuIds: [],
      avatarPath: '',
    );
    _errorMessage = null;
    notifyListeners();
  }

  Future<void> updateProfile({
    required String name,
    required String email,
    String? avatarPath,
  }) async {
    _profile = _profile.copyWith(
      name: name,
      email: email,
      avatarPath: avatarPath ?? _profile.avatarPath,
    );
    notifyListeners();
    await saveProfile();
  }

  Future<void> updateFavoriteCategories(List<String> categories) async {
    _profile = _profile.copyWith(favoriteCategories: categories);
    notifyListeners();
    await saveProfile();
  }

  bool isSaved(String menuId) => _profile.savedMenuIds.contains(menuId);

  bool isFavorite(String menuId) => isSaved(menuId);

  Future<void> toggleSavedMenu(String menuId) async {
    final updated = List<String>.from(_profile.savedMenuIds);
    if (updated.contains(menuId)) {
      updated.remove(menuId);
    } else {
      updated.add(menuId);
    }
    _profile = _profile.copyWith(savedMenuIds: updated);
    notifyListeners();
    await saveProfile();
  }

  void setGuestMode(bool isGuest) {
    _profile = UserProfile(
      isGuest: isGuest,
      role: isGuest ? 'guest' : 'user',
      name: isGuest ? 'Pengunjung Tamu' : '',
      email: isGuest ? 'Mode Tamu (Tanpa Akun)' : '',
      favoriteCategories: const [],
      savedMenuIds: const [],
    );
    notifyListeners();
  }

  void toggleNotification(bool enabled) {
    _profile = _profile.copyWith(enableNewRestaurantNotif: enabled);
    notifyListeners();
    saveProfile();
  }
}
