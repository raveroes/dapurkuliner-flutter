class MenuItem {
  final String id;
  final String code;
  final String name;
  final String category;
  final String restaurantName;
  final double price;
  final String imageUrl;
  final String description;
  final bool isAvailable;
  final bool isPublished;

  const MenuItem({
    required this.id,
    required this.code,
    required this.name,
    required this.category,
    required this.restaurantName,
    required this.price,
    required this.imageUrl,
    this.description = '',
    this.isAvailable = true,
    this.isPublished = true,
  });

  MenuItem copyWith({
    String? id,
    String? code,
    String? name,
    String? category,
    String? restaurantName,
    double? price,
    String? imageUrl,
    String? description,
    bool? isAvailable,
    bool? isPublished,
  }) {
    return MenuItem(
      id: id ?? this.id,
      code: code ?? this.code,
      name: name ?? this.name,
      category: category ?? this.category,
      restaurantName: restaurantName ?? this.restaurantName,
      price: price ?? this.price,
      imageUrl: imageUrl ?? this.imageUrl,
      description: description ?? this.description,
      isAvailable: isAvailable ?? this.isAvailable,
      isPublished: isPublished ?? this.isPublished,
    );
  }

  factory MenuItem.fromJson(Map<String, dynamic> json) {
    return MenuItem(
      id: json['id'] as String? ?? '',
      code: json['code'] as String? ?? '',
      name: json['name'] as String? ?? '',
      category: json['category'] as String? ?? '',
      restaurantName: json['restaurantName'] as String? ?? '',
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      imageUrl: json['imageUrl'] as String? ?? '',
      description: json['description'] as String? ?? '',
      isAvailable: json['isAvailable'] as bool? ?? true,
      isPublished: json['isPublished'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'code': code,
      'name': name,
      'category': category,
      'restaurantName': restaurantName,
      'price': price,
      'imageUrl': imageUrl,
      'description': description,
      'isAvailable': isAvailable,
      'isPublished': isPublished,
    };
  }

  String get formattedPrice {
    final formatted = price.toInt().toString().replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]}.',
        );
    return 'Rp $formatted';
  }
}
