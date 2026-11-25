import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dukan_scan/chat_bot_folder/ai_munshi_services.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/widgets.dart';

class AiReportProvider extends ChangeNotifier {
  final AiMunshiServices _aiService;

  String _reportText = '';
  bool _isLoading = false;
  int _selectedDays = 7;

  String get reportText => _reportText;
  bool get isLoading => _isLoading;
  int get selectedDays => _selectedDays;

  AiReportProvider({required String apiKey})
    : _aiService = AiMunshiServices(apiKey: apiKey);

  Future<void> fetchReport({int days = 7, String? question}) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    _selectedDays = days;
    _isLoading = true;
    notifyListeners();

    try {
      final shopRef = FirebaseFirestore.instance
          .collection('shop')
          .doc(user.uid);

      final since = Timestamp.fromDate(
        DateTime.now().subtract(Duration(days: days)),
      );

      final billSnap = await shopRef
          .collection('bills')
          .where('createdAt', isGreaterThanOrEqualTo: since)
          .get();
      final productsSnap = await shopRef.collection('products').get();

      double totalSales = 0;
      final Map<String, int> itemSalesCount = {};

      for (final doc in billSnap.docs) {
        final data = doc.data();
        totalSales += (data['totalAmount'] ?? 0).toDouble();
        final items = (data['items'] as List<dynamic>? ?? []);
        for (final item in items) {
          final name = (item['name'] ?? '').toString();
          final qty = (item['quantity'] ?? 0) as int;
          itemSalesCount[name] = (itemSalesCount[name] ?? 0) + qty;
        }
      }

      final lowStock = productsSnap.docs
          .where((d) => ((d.data()['stock'] ?? 0) as int) <= 5)
          .map((d) => '${d.data()['name']} (baqi: ${d.data()['stock']})')
          .toList();

      final summary = {
        'periodDays': days,
        'totalBills': billSnap.docs.length,
        'totalSalesRs': totalSales.round(),
        'itemsSoldQty': itemSalesCount,
        'lowStockAlerts': lowStock,
      };

      _reportText = await _aiService.generateReport(
        periodLabel: 'Pichhle $days din',
        shopSummary: summary,
        customQuestion: question,
      );
    } catch (e) {
      _reportText = 'Report load karne mein masla aaya: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
