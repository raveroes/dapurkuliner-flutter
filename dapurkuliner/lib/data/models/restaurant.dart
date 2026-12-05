class Restaurant {
  final String id;
  final String name;
  final String whatsappNumber;
  final String address;
  final String location;
  final double rating;
  final String openHours;
  final String badge;
  final String highlight;
  final String menuPriceInfo;
  final String category;
  final String distance;
  final String imageUrl;
  final String detailDescription;

  const Restaurant({
    required this.id,
    required this.name,
    this.whatsappNumber = '',
    this.address = '',
    this.location = '',
    this.rating = 5.0,
    this.openHours = '',
    this.badge = '',
    this.highlight = '',
    this.menuPriceInfo = '',
    this.category = '',
    this.distance = '',
    this.imageUrl = '',
    this.detailDescription = '',
  });

  String get displayAddress => address.isNotEmpty ? address : location;

  Restaurant copyWith({
    String? id,
    String? name,
    String? whatsappNumber,
    String? address,
    String? location,
  }) {
    return Restaurant(
      id: id ?? this.id,
      name: name ?? this.name,
      whatsappNumber: whatsappNumber ?? this.whatsappNumber,
      address: address ?? this.address,
      location: location ?? this.location,
      rating: rating,
      openHours: openHours,
      badge: badge,
      highlight: highlight,
      menuPriceInfo: menuPriceInfo,
      category: category,
      distance: distance,
      imageUrl: imageUrl,
      detailDescription: detailDescription,
    );
  }

  factory Restaurant.fromJson(Map<String, dynamic> json) {
    final addr = json['address'] as String? ?? '';
    final loc = json['location'] as String? ?? addr;
    return Restaurant(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      whatsappNumber: json['whatsappNumber'] as String? ?? '',
      address: addr.isNotEmpty ? addr : loc,
      location: loc,
      rating: (json['rating'] as num?)?.toDouble() ?? 5.0,
      openHours: json['openHours'] as String? ?? '',
      badge: json['badge'] as String? ?? '',
      highlight: json['highlight'] as String? ?? '',
      menuPriceInfo: json['menuPriceInfo'] as String? ?? '',
      category: json['category'] as String? ?? '',
      distance: json['distance'] as String? ?? '',
      imageUrl: json['imageUrl'] as String? ?? '',
      detailDescription: json['detailDescription'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'whatsappNumber': whatsappNumber,
      'address': displayAddress,
      'location': location,
      'rating': rating,
      'openHours': openHours,
      'badge': badge,
      'highlight': highlight,
      'menuPriceInfo': menuPriceInfo,
      'category': category,
      'distance': distance,
      'imageUrl': imageUrl,
      'detailDescription': detailDescription,
    };
  }
}
