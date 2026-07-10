class Product {
  final int? id;
  final String name;
  final double sellingPrice;
  final String? description;
  final String? imageBase64;

  Product({
    this.id,
    required this.name,
    required this.sellingPrice,
    this.description,
    this.imageBase64,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'],
      name: json['name'],
      sellingPrice: (json['sellingPrice'] as num).toDouble(),
      description: json['description'],
      imageBase64: json['imageBase64'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'name': name,
      'sellingPrice': sellingPrice,
      'description': description,
      'imageBase64': imageBase64,
    };
  }

  Product copyWith({
    int? id,
    String? name,
    double? sellingPrice,
    String? description,
    String? imageBase64,
  }) {
    return Product(
      id: id ?? this.id,
      name: name ?? this.name,
      sellingPrice: sellingPrice ?? this.sellingPrice,
      description: description ?? this.description,
      imageBase64: imageBase64 ?? this.imageBase64,
    );
  }
}
