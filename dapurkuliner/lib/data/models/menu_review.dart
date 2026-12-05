class MenuReview {
  final String id;
  final String menuId;
  final String userEmail;
  final String userName;
  final int rating;
  final String comment;
  final DateTime createdAt;

  const MenuReview({
    required this.id,
    required this.menuId,
    required this.userEmail,
    required this.userName,
    required this.rating,
    required this.comment,
    required this.createdAt,
  });

  factory MenuReview.fromJson(Map<String, dynamic> json) {
    return MenuReview(
      id: json['id'] as String? ?? '',
      menuId: json['menuId'] as String? ?? '',
      userEmail: json['userEmail'] as String? ?? '',
      userName: json['userName'] as String? ?? '',
      rating: (json['rating'] as num?)?.toInt() ?? 5,
      comment: json['comment'] as String? ?? '',
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'menuId': menuId,
      'userEmail': userEmail,
      'userName': userName,
      'rating': rating,
      'comment': comment,
      'createdAt': createdAt.toIso8601String(),
    };
  }
}
