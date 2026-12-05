import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/menu_item.dart';
import 'mock_data.dart';

class MenuRepository extends ChangeNotifier {
  static const String _prefsKey = 'dapur_kuliner_menu_items';

  late List<MenuItem> _items;
  bool _isLoading = false;

  MenuRepository() {
    _items = List<MenuItem>.from(MockData.initialMenuItems);
    _loadDataFromPrefs();
  }

  bool get isLoading => _isLoading;

  List<MenuItem> get items => List.unmodifiable(_items);

  List<MenuItem> get publishedItems =>
      _items.where((item) => item.isPublished).toList();

  int get totalMenuCount => _items.length;

  int get activeCount =>
      _items.where((i) => i.isAvailable && i.isPublished).length;

  int get draftOrOutOfStockCount =>
      _items.where((i) => !i.isAvailable || !i.isPublished).length;

  int get categoriesCount =>
      _items.map((i) => i.category).toSet().length;

  // Asynchronous method to load data from SharedPreferences
  Future<void> _loadDataFromPrefs() async {
    _isLoading = true;
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonString = prefs.getString(_prefsKey);
      if (jsonString != null && jsonString.isNotEmpty) {
        final List<dynamic> decoded = jsonDecode(jsonString) as List<dynamic>;
        _items = decoded
            .map((e) => MenuItem.fromJson(e as Map<String, dynamic>))
            .toList();
      } else {
        _items = List<MenuItem>.from(MockData.initialMenuItems);
      }
    } catch (e) {
      debugPrint('Error loading menu items from SharedPreferences: $e');
      _items = List<MenuItem>.from(MockData.initialMenuItems);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Asynchronous method to encode and save all menu items to SharedPreferences
  Future<void> _saveDataToPrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final List<Map<String, dynamic>> jsonList =
          _items.map((item) => item.toJson()).toList();
      final jsonString = jsonEncode(jsonList);
      await prefs.setString(_prefsKey, jsonString);
    } catch (e) {
      debugPrint('Error saving menu items to SharedPreferences: $e');
    }
  }

  // Minimum starting price for published and available items in a category
  double? getStartingPriceForCategory(String category) {
    final catItems = publishedItems
        .where((i) =>
            i.isAvailable &&
            i.category.toLowerCase().trim() == category.toLowerCase().trim())
        .toList();
    if (catItems.isEmpty) return null;
    return catItems.map((i) => i.price).reduce((a, b) => a < b ? a : b);
  }

  // Formatted starting price string, e.g. "Rp 12.000"
  String getFormattedStartingPrice(String category) {
    final minPrice = getStartingPriceForCategory(category);
    if (minPrice == null) return 'Rp -';
    final formatted = minPrice.toInt().toString().replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]}.',
        );
    return 'Rp $formatted';
  }

  // Get featured item name or UMKM for a category
  String getFeaturedItemName(String category) {
    final catItems = publishedItems
        .where((i) =>
            i.category.toLowerCase().trim() == category.toLowerCase().trim())
        .toList();
    if (catItems.isEmpty) return 'Belum ada menu';
    return catItems.first.name;
  }

  // Get active menu count in category
  int getActiveCountForCategory(String category) {
    return publishedItems
        .where((i) =>
            i.isAvailable &&
            i.category.toLowerCase().trim() == category.toLowerCase().trim())
        .length;
  }

  // Get representative image for category
  String getCategoryImage(String category) {
    final catItems = publishedItems
        .where((i) =>
            i.category.toLowerCase().trim() == category.toLowerCase().trim())
        .toList();
    if (catItems.isNotEmpty && catItems.first.imageUrl.isNotEmpty) {
      return catItems.first.imageUrl;
    }
    // Fallback if none found
    if (category.toLowerCase().contains('jajan')) {
      return 'https://lh3.googleusercontent.com/aida-public/AB6AXuBdykcmEyRN3P05TcU52BRwX5kf25fmw29Dg1JXKUY1FSnopzOeGriVyL_Ie2XxBptyDtdTUUPUQjRc7hF6uifTKKeceeokMZscxv_OFixHrjjRqt1qtcLNnYIxx7E-c8T8HKBzSY5q8XyATxovFRTIu-ahuoqz2w3x1aKHZKR4hwO0DNRCFSnlGx6obuDAOjQRuAQokEOQoLo-seh3TwPuZUlV8qX4I4npoJJCjxBh-SELlsCz_GFe';
    } else if (category.toLowerCase().contains('minum')) {
      return 'https://lh3.googleusercontent.com/aida/AEtjO1U1-N1ELZ0Ns1iRIFgSGz4xVa8z9TCAaBqIfv1VuX560AhsDeYqg7IG4nsMvo_xXD5keMTJU1KdZWSQ2R7r31qcsST833XnUWmaZ0HyZymTpm7ZgUXyKMe9nN8w-kNUc3TsTQdD7NRW5l16GCu8f5D4dQKPResHg307Nwvz63FjyVjKDWJ3-b_41namNTDxkH9nI9mYzMyoX5TZFBG28SBp9z0WE8MNOYPI1CUG-p0k63snhnPWObtMutU';
    } else if (category.toLowerCase().contains('froz')) {
      return 'https://lh3.googleusercontent.com/aida-public/AB6AXuBOvJ49MpUSYRf8f0jD2O11dojVQy_1xnV5Pazl0o6As67mfRcYpF3LTtMjykGmUGWx31kteH_LjlGvMRj_S4VWY-rcDXvp9RctnBasKPy1kP2AebXS6LFxEK2pB896U_Iw2APdosnQvm_J0MQlhPdNI6R43mLmzjP-qELfnUJLjFP5F9qyTJyfo0k980tjZnjltqyWAGO1qkltQh60XTZFCnNvtb0L7jyeC8AjT91uF9JVpZZSUFkY';
    }
    return 'https://lh3.googleusercontent.com/aida-public/AB6AXuBbbXhtqshfHRok0GQBBOfQbvJLfpiGmCyQp1lF2lebw0_r4TUNRaxVv1_NpE3j-o4Pwt1iLfRIAFq7nKYSXdSszRzG_ZW5IiLL_xYbCSM9K2DHSofbCF1jgtM7c0OW0ot-j4cRMItwq6UlS_aBtB_8IWJ1bO8IgRxKEOXicLTIcH8JP5lWrcKMRei3a8mVxoLipR_dWSPJj2OCqZFxi0dnZPReedxF3GgCuxdM6JfQQHlcIWnRWSRJ';
  }

  // Menerima objek MenuItem secara langsung
  void addMenuItem(MenuItem item) {
    // Generate kode unik jika belum tersedia
    String itemCode = item.code;
    if (itemCode.isEmpty || itemCode.startsWith('MN-')) {
      String prefix = 'MB';
      if (item.category.toLowerCase().contains('jajan')) {
        prefix = 'JJ';
      } else if (item.category.toLowerCase().contains('minum')) {
        prefix = 'MN';
      } else if (item.category.toLowerCase().contains('froz')) {
        prefix = 'FF';
      }
      final newIndex = _items.length + 1;
      itemCode = '#$prefix-${newIndex.toString().padLeft(2, '0')}';
    }

    final finalItem = item.copyWith(code: itemCode);
    _items.insert(0, finalItem);
    notifyListeners();
    _saveDataToPrefs();
  }

  void updateMenuItem(MenuItem updatedItem) {
    final index = _items.indexWhere((item) => item.id == updatedItem.id);
    if (index != -1) {
      _items[index] = updatedItem;
      notifyListeners();
      _saveDataToPrefs();
    }
  }

  void deleteMenuItem(String id) {
    _items.removeWhere((item) => item.id == id);
    notifyListeners();
    _saveDataToPrefs();
  }

  void toggleAvailability(String id) {
    final index = _items.indexWhere((item) => item.id == id);
    if (index != -1) {
      final current = _items[index];
      _items[index] = current.copyWith(isAvailable: !current.isAvailable);
      notifyListeners();
      _saveDataToPrefs();
    }
  }

  void togglePublish(String id) {
    final index = _items.indexWhere((item) => item.id == id);
    if (index != -1) {
      final current = _items[index];
      _items[index] = current.copyWith(isPublished: !current.isPublished);
      notifyListeners();
      _saveDataToPrefs();
    }
  }
}