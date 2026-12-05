import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/menu_item.dart';
import '../models/restaurant.dart';
import 'mock_data.dart';

class MenuRepository extends ChangeNotifier {
  SupabaseClient get _client => Supabase.instance.client;

  late List<MenuItem> _items;
  late List<Restaurant> _partners;
  StreamSubscription<List<Map<String, dynamic>>>? _menuSubscription;
  bool _isLoading = false;
  String? _errorMessage;

  MenuRepository() {
    _items = List<MenuItem>.from(MockData.initialMenuItems);
    _partners = List<Restaurant>.from(MockData.restaurants);
    _loadDataFromSupabase();
  }

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  List<MenuItem> get items => List.unmodifiable(_items);
  List<Restaurant> get partners => List.unmodifiable(_partners);

  List<MenuItem> get publishedItems =>
      _items.where((item) => item.isPublished).toList();

  int get totalMenuCount => _items.length;

  int get activeCount =>
      _items.where((i) => i.isAvailable && i.isPublished).length;

  int get draftOrOutOfStockCount =>
      _items.where((i) => !i.isAvailable || !i.isPublished).length;

  int get categoriesCount =>
      _items.map((i) => i.category).toSet().length;

  MenuItem _menuFromRow(Map<String, dynamic> row) {
    return MenuItem(
      id: row['id'] as String? ?? '',
      code: row['code'] as String? ?? '',
      name: row['name'] as String? ?? '',
      category: row['category'] as String? ?? '',
      restaurantName: row['restaurant_name'] as String? ?? '',
      price: (row['price'] as num?)?.toDouble() ?? 0.0,
      imageUrl: row['image_url'] as String? ?? '',
      description: row['description'] as String? ?? '',
      isAvailable: row['is_available'] as bool? ?? true,
      isPublished: row['is_published'] as bool? ?? true,
    );
  }

  Map<String, dynamic> _menuToRow(MenuItem item) {
    return {
      'id': item.id,
      'code': item.code,
      'name': item.name,
      'category': item.category,
      'restaurant_name': item.restaurantName,
      'price': item.price,
      'image_url': item.imageUrl,
      'description': item.description,
      'is_available': item.isAvailable,
      'is_published': item.isPublished,
    };
  }

  Restaurant _partnerFromRow(Map<String, dynamic> row) {
    final addr = row['address'] as String? ?? '';
    final loc = row['location'] as String? ?? addr;
    return Restaurant(
      id: row['id'] as String? ?? '',
      name: row['name'] as String? ?? '',
      whatsappNumber: row['whatsapp_number'] as String? ?? '',
      address: addr.isNotEmpty ? addr : loc,
      location: loc,
      rating: (row['rating'] as num?)?.toDouble() ?? 5.0,
      openHours: row['open_hours'] as String? ?? '',
      badge: row['badge'] as String? ?? '',
      highlight: row['highlight'] as String? ?? '',
      menuPriceInfo: row['menu_price_info'] as String? ?? '',
      category: row['category'] as String? ?? '',
      distance: row['distance'] as String? ?? '',
      imageUrl: row['image_url'] as String? ?? '',
      detailDescription: row['detail_description'] as String? ?? '',
    );
  }

  Map<String, dynamic> _partnerToRow(Restaurant partner) {
    return {
      'id': partner.id,
      'name': partner.name,
      'whatsapp_number': partner.whatsappNumber,
      'address': partner.displayAddress,
      'location': partner.location,
      'rating': partner.rating,
      'open_hours': partner.openHours,
      'badge': partner.badge,
      'highlight': partner.highlight,
      'menu_price_info': partner.menuPriceInfo,
      'category': partner.category,
      'distance': partner.distance,
      'image_url': partner.imageUrl,
      'detail_description': partner.detailDescription,
    };
  }

  Future<void> loadMenus() => _loadDataFromSupabase();

  Future<void> _loadDataFromSupabase() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final menuRows = await _client
          .from('menu_items')
          .select()
          .order('created_at', ascending: false);

      if (menuRows.isEmpty) {
        final seedMenus = MockData.initialMenuItems.map(_menuToRow).toList();
        await _client.from('menu_items').upsert(seedMenus);
        _items = List<MenuItem>.from(MockData.initialMenuItems);
      } else {
        _items = menuRows.map(_menuFromRow).toList();
      }

      final partnerRows = await _client
          .from('umkm_partners')
          .select()
          .order('created_at', ascending: false);

      if (partnerRows.isEmpty) {
        final seedPartners = MockData.restaurants.map(_partnerToRow).toList();
        await _client.from('umkm_partners').upsert(seedPartners);
        _partners = List<Restaurant>.from(MockData.restaurants);
      } else {
        _partners = partnerRows.map(_partnerFromRow).toList();
      }
      _subscribeToMenuChanges();
    } catch (e) {
      _errorMessage = 'Gagal memuat data dari Supabase: $e';
      debugPrint('Error loading menu/partners from Supabase: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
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
  Future<void> addMenuItem(MenuItem item) async {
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
    _errorMessage = null;
    notifyListeners();

    try {
      await _client.from('menu_items').insert(_menuToRow(finalItem));
    } catch (e) {
      _errorMessage = 'Gagal menambah menu ke Supabase: $e';
      debugPrint('Error inserting menu item to Supabase: $e');
      notifyListeners();
    }
  }

  Future<void> updateMenuItem(MenuItem updatedItem) async {
    final index = _items.indexWhere((item) => item.id == updatedItem.id);
    if (index == -1) return;

    _items[index] = updatedItem;
    _errorMessage = null;
    notifyListeners();

    try {
      await _client
          .from('menu_items')
          .update(_menuToRow(updatedItem))
          .eq('id', updatedItem.id);
    } catch (e) {
      _errorMessage = 'Gagal memperbarui menu di Supabase: $e';
      debugPrint('Error updating menu item in Supabase: $e');
      notifyListeners();
    }
  }

  Future<void> deleteMenuItem(String id) async {
    _items.removeWhere((item) => item.id == id);
    _errorMessage = null;
    notifyListeners();

    try {
      await _client.from('menu_items').delete().eq('id', id);
    } catch (e) {
      _errorMessage = 'Gagal menghapus menu di Supabase: $e';
      debugPrint('Error deleting menu item in Supabase: $e');
      notifyListeners();
    }
  }

  Future<void> toggleAvailability(String id) async {
    final index = _items.indexWhere((item) => item.id == id);
    if (index == -1) return;

    final updated = _items[index].copyWith(isAvailable: !_items[index].isAvailable);
    _items[index] = updated;
    _errorMessage = null;
    notifyListeners();

    try {
      await _client
          .from('menu_items')
          .update({'is_available': updated.isAvailable}).eq('id', id);
    } catch (e) {
      _errorMessage = 'Gagal mengubah status ketersediaan: $e';
      debugPrint('Error toggling availability in Supabase: $e');
      notifyListeners();
    }
  }

  Future<void> togglePublish(String id) async {
    final index = _items.indexWhere((item) => item.id == id);
    if (index == -1) return;

    final updated = _items[index].copyWith(isPublished: !_items[index].isPublished);
    _items[index] = updated;
    _errorMessage = null;
    notifyListeners();

    try {
      await _client
          .from('menu_items')
          .update({'is_published': updated.isPublished}).eq('id', id);
    } catch (e) {
      _errorMessage = 'Gagal mengubah status publikasi: $e';
      debugPrint('Error toggling publish in Supabase: $e');
      notifyListeners();
    }
  }

  Future<void> addPartner(Restaurant partner) async {
    _partners.insert(0, partner);
    _errorMessage = null;
    notifyListeners();

    try {
      await _client.from('umkm_partners').insert(_partnerToRow(partner));
    } catch (e) {
      _errorMessage = 'Gagal menambah mitra ke Supabase: $e';
      debugPrint('Error inserting partner to Supabase: $e');
      notifyListeners();
    }
  }

  Future<void> updatePartner(Restaurant updatedPartner) async {
    final index = _partners.indexWhere((p) => p.id == updatedPartner.id);
    if (index == -1) return;

    _partners[index] = updatedPartner;
    _errorMessage = null;
    notifyListeners();

    try {
      await _client
          .from('umkm_partners')
          .update(_partnerToRow(updatedPartner))
          .eq('id', updatedPartner.id);
    } catch (e) {
      _errorMessage = 'Gagal memperbarui mitra di Supabase: $e';
      debugPrint('Error updating partner in Supabase: $e');
      notifyListeners();
    }
  }

  Future<void> deletePartner(String id) async {
    _partners.removeWhere((p) => p.id == id);
    _errorMessage = null;
    notifyListeners();

    try {
      await _client.from('umkm_partners').delete().eq('id', id);
    } catch (e) {
      _errorMessage = 'Gagal menghapus mitra di Supabase: $e';
      debugPrint('Error deleting partner in Supabase: $e');
      notifyListeners();
    }
  }

  Future<void> resetToDefaultData() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _client.from('menu_items').delete().neq('id', '');
      await _client
          .from('menu_items')
          .upsert(MockData.initialMenuItems.map(_menuToRow).toList());

      await _client.from('umkm_partners').delete().neq('id', '');
      await _client
          .from('umkm_partners')
          .upsert(MockData.restaurants.map(_partnerToRow).toList());

      _items = List<MenuItem>.from(MockData.initialMenuItems);
      _partners = List<Restaurant>.from(MockData.restaurants);
    } catch (e) {
      _errorMessage = 'Gagal mereset data default ke Supabase: $e';
      debugPrint('Error resetting default data in Supabase: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void _subscribeToMenuChanges() {
    _menuSubscription?.cancel();
    _menuSubscription = _client
        .from('menu_items')
        .stream(primaryKey: ['id'])
        .order('created_at', ascending: false)
        .listen(
      (rows) {
        _items = rows.map(_menuFromRow).toList();
        notifyListeners();
      },
      onError: (Object error) {
        debugPrint('Realtime menu stream error: $error');
      },
    );
  }

  @override
  void dispose() {
    _menuSubscription?.cancel();
    super.dispose();
  }
}
