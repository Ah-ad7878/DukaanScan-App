class BillItemModel {
  final String productId;
  final String name;
  final String barcode;
  final double price;
  final int availableStock;
  int quantity;

  BillItemModel({
    required this.productId,
    required this.name,
    required this.barcode,
    required this.price,
    required this.availableStock,
    this.quantity = 1,
  });

  double get subtotal => price * quantity;

  Map<String, dynamic> toMap() {
    return {
      'productId': productId,
      'name': name,
      'barcode': barcode,
      'price': price,
      'quantity': quantity,
      'subtotal': subtotal,
    };
  }
}
