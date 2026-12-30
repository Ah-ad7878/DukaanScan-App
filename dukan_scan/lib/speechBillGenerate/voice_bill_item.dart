class VoiceBillItem {
  final String name;
  final double quantity;
  final String unit;

  VoiceBillItem({
    required this.name,
    required this.quantity,
    required this.unit,
  });

  factory VoiceBillItem.fromJson(Map<String, dynamic> json) {
    return VoiceBillItem(
      name: (json['name'] ?? '').toString().trim().toLowerCase(),
      quantity: (json['quantity'] is num)
          ? (json['quantity'] as num).toDouble()
          : double.tryParse(json['quantity']?.toString() ?? '1') ?? 1.0,
      unit: (json['unit'] ?? 'piece').toString().trim().toLowerCase(),
    );
  }
}