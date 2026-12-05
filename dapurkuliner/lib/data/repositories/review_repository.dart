import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/menu_review.dart';

class ReviewRepository extends ChangeNotifier {
  SupabaseClient get _client => Supabase.instance.client;

  List<MenuReview> _reviews = [];
  bool _isLoading = false;
  String? _errorMessage;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  List<MenuReview> get reviews => List.unmodifiable(_reviews);

  MenuReview _reviewFromRow(Map<String, dynamic> row) {
    return MenuReview(
      id: row['id'] as String? ?? '',
      menuId: row['menu_id'] as String? ?? '',
      userEmail: row['user_email'] as String? ?? '',
      userName: row['user_name'] as String? ?? '',
      rating: (row['rating'] as num?)?.toInt() ?? 5,
      comment: row['comment'] as String? ?? '',
      createdAt: DateTime.tryParse(row['created_at']?.toString() ?? '') ??
          DateTime.now(),
    );
  }

  Map<String, dynamic> _reviewToRow(MenuReview review) {
    return {
      'id': review.id,
      'menu_id': review.menuId,
      'user_email': review.userEmail.trim().toLowerCase(),
      'user_name': review.userName,
      'rating': review.rating,
      'comment': review.comment,
      'created_at': review.createdAt.toIso8601String(),
    };
  }

  Future<void> loadReviews() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final rows = await _client
          .from('menu_reviews')
          .select()
          .order('created_at', ascending: false);

      _reviews = rows.map(_reviewFromRow).toList();
    } catch (e) {
      _errorMessage = 'Gagal memuat ulasan dari Supabase: $e';
      debugPrint('Error loading reviews from Supabase: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addOrUpdateReview(MenuReview review) async {
    final normalizedEmail = review.userEmail.trim().toLowerCase();
    final normalizedReview = MenuReview(
      id: review.id,
      menuId: review.menuId,
      userEmail: normalizedEmail,
      userName: review.userName,
      rating: review.rating,
      comment: review.comment,
      createdAt: review.createdAt,
    );

    final index = _reviews.indexWhere(
      (r) =>
          r.menuId == normalizedReview.menuId &&
          r.userEmail.trim().toLowerCase() == normalizedEmail,
    );

    if (index != -1) {
      _reviews[index] = normalizedReview;
    } else {
      _reviews.insert(0, normalizedReview);
    }
    _errorMessage = null;
    notifyListeners();

    try {
      await _client
          .from('menu_reviews')
          .upsert(
            _reviewToRow(normalizedReview),
            onConflict: 'menu_id,user_email',
          );
    } catch (e) {
      _errorMessage = 'Gagal menyimpan ulasan ke Supabase: $e';
      debugPrint('Error upserting review to Supabase: $e');
      notifyListeners();
    }
  }

  List<MenuReview> getReviewsForMenu(String menuId) {
    final list = _reviews.where((r) => r.menuId == menuId).toList();
    list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  double getAverageRating(String menuId) {
    final list = _reviews.where((r) => r.menuId == menuId).toList();
    if (list.isEmpty) return 0.0;
    final total = list.fold<int>(0, (sum, r) => sum + r.rating);
    return total / list.length;
  }

  int getUserReviewCount(String userEmail) {
    final normalizedEmail = userEmail.trim().toLowerCase();
    if (normalizedEmail.isEmpty) return 0;
    return _reviews
        .where((r) => r.userEmail.trim().toLowerCase() == normalizedEmail)
        .length;
  }
}
