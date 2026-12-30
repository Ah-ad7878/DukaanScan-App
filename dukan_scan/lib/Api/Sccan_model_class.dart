class ScannedProductModel {
  final String barcode;
  final String name;
  final String brand;
  final String quantity;
  final String category;
  final String? imageUrl;

  ScannedProductModel({
    required this.barcode,
    required this.name,
    required this.brand,
    required this.quantity,
    this.category = 'Kiryana',
    this.imageUrl,
  });

  String get fullName {
    return [
      brand,
      name,
      quantity,
    ].where((part) => part.trim().isNotEmpty).join(' ');
  }

  factory ScannedProductModel.fromJson(
    Map<String, dynamic> json,
    String scannedBarcode, {
    String category = 'Kiryana',
  }) {
    final product = json['product'] as Map<String, dynamic>? ?? {};

    return ScannedProductModel(
      barcode: (json['code'] ?? scannedBarcode).toString().trim(),
      name:
          (product['product_name'] ??
                  product['product_name_en'] ??
                  product['generic_name'] ??
                  '')
              .toString()
              .trim(),
      brand: (product['brands'] ?? '').toString().trim(),
      quantity: (product['quantity'] ?? '').toString().trim(),
      category: category,
      imageUrl: product['image_front_url']?.toString(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'barcode': barcode,
      'name': fullName,
      'brand': brand,
      'quantity': quantity,
      'category': category,
      'imageUrl': imageUrl,
    };
  }
}
