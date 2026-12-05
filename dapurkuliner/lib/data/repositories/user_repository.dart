import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_profile.dart';

class UserRepository extends ChangeNotifier {
  static const String _storageKey = 'dapur_kuliner_user_profile';

  UserProfile _profile = const UserProfile(
    name: 'Raafi Averoes',
    email: 'raafi@mhs.polimedia.ac.id',
    favoriteCategories: [],
    avatarPath: '',
  );

  // Dynamic state for favorited menu IDs
  final Set<String> _favoriteMenuIds = {'item_1', 'item_2', 'item_4', 'item_5'};

  // Dynamic state for reviewed menu IDs
  final Set<String> _reviewedMenuIds = {'item_1', 'item_2'};

  UserProfile get profile => _profile;

  Set<String> get favoriteMenuIds => Set.unmodifiable(_favoriteMenuIds);
  Set<String> get reviewedMenuIds => Set.unmodifiable(_reviewedMenuIds);
  List<String> get favoriteCategories => _profile.favoriteCategories;

  int get savedCount => _favoriteMenuIds.length;
  int get reviewsCount => _reviewedMenuIds.length;
  int get collectionsCount => _profile.favoriteCategories.length;

  UserRepository() {
    loadProfile();
  }

  Future<void> loadProfile() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonString = prefs.getString(_storageKey);
      if (jsonString != null && jsonString.isNotEmpty) {
        final Map<String, dynamic> data = jsonDecode(jsonString);
        _profile = UserProfile.fromJson(data);
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error loading user profile: $e');
    }
  }

  Future<void> saveProfile() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonString = jsonEncode(_profile.toJson());
      await prefs.setString(_storageKey, jsonString);
    } catch (e) {
      debugPrint('Error saving user profile: $e');
    }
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

  bool isFavorite(String menuId) => _favoriteMenuIds.contains(menuId);

  void toggleFavorite(String menuId) {
    if (_favoriteMenuIds.contains(menuId)) {
      _favoriteMenuIds.remove(menuId);
    } else {
      _favoriteMenuIds.add(menuId);
    }
    notifyListeners();
  }

  void addReview(String menuId) {
    _reviewedMenuIds.add(menuId);
    notifyListeners();
  }

  void setGuestMode(bool isGuest) {
    _profile = _profile.copyWith(
      isGuest: isGuest,
      name: isGuest ? 'Pengunjung Tamu' : 'Raafi Averoes',
      email: isGuest ? 'Mode Tamu (Tanpa Akun)' : 'raafi@mhs.polimedia.ac.id',
    );
    notifyListeners();
    saveProfile();
  }

  void login({required String name, required String email}) {
    _profile = _profile.copyWith(
      name: name,
      email: email,
      isGuest: false,
    );
    notifyListeners();
    saveProfile();
  }

  void toggleNotification(bool enabled) {
    _profile = _profile.copyWith(enableNewRestaurantNotif: enabled);
    notifyListeners();
    saveProfile();
  }
}
