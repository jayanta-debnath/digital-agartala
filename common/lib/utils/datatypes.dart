class UserBasics {
  String name;
  final String mobile;

  UserBasics({required this.name, required this.mobile});

  factory UserBasics.fromJson(Map<String, dynamic> json) {
    return UserBasics(name: json['name'], mobile: json['mobile']);
  }

  Map<String, dynamic> toJson() {
    return {'name': name, 'mobile': mobile};
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! UserBasics) return false;
    return name == other.name && mobile == other.mobile;
  }

  @override
  int get hashCode => Object.hash(name, mobile);
}

class Item {
  final DateTime timestamp;
  final String imageUrl;
  final String brand;
  final String productName;
  final String foodType;
  final double measure;
  final String measureUnit;
  final double price;
  final int discountPercent;
  final int availableStock;

  Item({
    required this.timestamp,
    required this.imageUrl,
    required this.brand,
    required this.productName,
    required this.foodType,
    required this.measure,
    required this.measureUnit,
    required this.price,
    required this.discountPercent,
    required this.availableStock,
  });

  factory Item.fromJson(Map<String, dynamic> json) {
    return Item(
      timestamp: DateTime.parse(json['timestamp']),
      imageUrl: json['imageUrl'],
      brand: json['brand'],
      productName: json['productName'],
      foodType: json['foodType'],
      measure: (json['measure'] as num).toDouble(),
      measureUnit: json['measureUnit'],
      price: (json['price'] as num).toDouble(),
      discountPercent: json['discountPercent'],
      availableStock: json['availableStock'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'timestamp': timestamp.toIso8601String(),
      'imageUrl': imageUrl,
      'brand': brand,
      'productName': productName,
      'foodType': foodType,
      'measure': measure,
      'measureUnit': measureUnit,
      'price': price,
      'discountPercent': discountPercent,
      'availableStock': availableStock,
    };
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! Item) return false;
    return timestamp == other.timestamp &&
        imageUrl == other.imageUrl &&
        brand == other.brand &&
        productName == other.productName &&
        foodType == other.foodType &&
        measure == other.measure &&
        measureUnit == other.measureUnit &&
        price == other.price &&
        discountPercent == other.discountPercent &&
        availableStock == other.availableStock;
  }

  @override
  int get hashCode => Object.hash(
    timestamp,
    imageUrl,
    brand,
    productName,
    foodType,
    measure,
    measureUnit,
    price,
    discountPercent,
    availableStock,
  );
}
