import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:dapurkuliner/data/models/user_profile.dart';
import 'package:dapurkuliner/data/repositories/user_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('UserProfile Model Tests', () {
    test('toJson and fromJson serializes accurately', () {
      const profile = UserProfile(
        name: 'Raafi Averoes',
        email: 'raafi@mhs.polimedia.ac.id',
        favoriteCategories: ['Makanan Berat', 'Jajanan'],
      );

      final json = profile.toJson();
      expect(json['name'], 'Raafi Averoes');
      expect(json['email'], 'raafi@mhs.polimedia.ac.id');
      expect(json['favoriteCategories'], ['Makanan Berat', 'Jajanan']);

      final restored = UserProfile.fromJson(json);
      expect(restored.name, profile.name);
      expect(restored.email, profile.email);
      expect(restored.favoriteCategories, profile.favoriteCategories);
    });
  });

  group('UserRepository Persistence Tests', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });

    test('Initializes with default values if preferences are empty', () {
      final repo = UserRepository();
      expect(repo.profile.name, 'Raafi Averoes');
      expect(repo.profile.email, 'raafi@mhs.polimedia.ac.id');
      expect(repo.profile.favoriteCategories, isEmpty);
    });

    test('updateFavoriteCategories saves to SharedPreferences and notifies', () async {
      final repo = UserRepository();
      var notified = false;
      repo.addListener(() {
        notified = true;
      });

      await repo.updateFavoriteCategories(['Minuman', 'Frozen Food']);

      expect(notified, isTrue);
      expect(repo.profile.favoriteCategories, ['Minuman', 'Frozen Food']);

      final prefs = await SharedPreferences.getInstance();
      final storedRaw = prefs.getString('dapur_kuliner_user_profile');
      expect(storedRaw, isNotNull);

      final storedJson = jsonDecode(storedRaw!) as Map<String, dynamic>;
      expect(storedJson['name'], 'Raafi Averoes');
      expect(storedJson['email'], 'raafi@mhs.polimedia.ac.id');
      expect(storedJson['favoriteCategories'], ['Minuman', 'Frozen Food']);
    });

    test('updateProfile updates name and email, saves to SharedPreferences and notifies', () async {
      final repo = UserRepository();
      var notified = false;
      repo.addListener(() {
        notified = true;
      });

      await repo.updateProfile(name: 'Ahmad Dahlan', email: 'ahmad@example.com');

      expect(notified, isTrue);
      expect(repo.profile.name, 'Ahmad Dahlan');
      expect(repo.profile.email, 'ahmad@example.com');

      final prefs = await SharedPreferences.getInstance();
      final storedRaw = prefs.getString('dapur_kuliner_user_profile');
      expect(storedRaw, isNotNull);

      final storedJson = jsonDecode(storedRaw!) as Map<String, dynamic>;
      expect(storedJson['name'], 'Ahmad Dahlan');
      expect(storedJson['email'], 'ahmad@example.com');
    });

    test('loadProfile restores profile from SharedPreferences', () async {
      final mockData = jsonEncode({
        'name': 'Raafi Averoes',
        'email': 'raafi@mhs.polimedia.ac.id',
        'favoriteCategories': ['Makanan Berat'],
      });

      SharedPreferences.setMockInitialValues({
        'dapur_kuliner_user_profile': mockData,
      });

      final repo = UserRepository();
      await repo.loadProfile();

      expect(repo.profile.name, 'Raafi Averoes');
      expect(repo.profile.email, 'raafi@mhs.polimedia.ac.id');
      expect(repo.profile.favoriteCategories, ['Makanan Berat']);
    });
  });
}
