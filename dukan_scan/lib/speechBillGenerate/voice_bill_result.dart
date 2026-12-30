import 'package:dukan_scan/speechBillGenerate/voice_bill_item.dart';

class VoiceBillResult {
  final String action;
  final String? customerName;
  final List<VoiceBillItem> items;

  VoiceBillResult({
    required this.action,
    this.customerName,
    required this.items,
  });

  factory VoiceBillResult.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'] as List<dynamic>? ?? [];
    return VoiceBillResult(
      action: (json['action'] ?? 'cash_bill').toString().toLowerCase(),
      customerName: json['customer_name']?.toString().trim(),
      items: rawItems
          .map((e) => VoiceBillItem.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}
