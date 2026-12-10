import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dukan_scan/chat_bot_folder/ai_munshi_services.dart';
import 'package:dukan_scan/chat_bot_folder/chache_report.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/widgets.dart';

class AiReportProvider extends ChangeNotifier {
  final AiMunshiService _aiService;

  String _reportText = '';
  bool _isLoading = false;
  int _selectedDays = 7;

  final Map<int, ChacheReport> _reportCache = {};
  static const Duration _chacheValidation = Duration(minutes: 30);
  DateTime? lastApiCallTime;
  static const Duration _coolDownDuration = Duration(seconds: 10);

  String get reportText => _reportText;
  bool get isLoading => _isLoading;
  int get selectedDays => _selectedDays;

  AiReportProvider({required String apiKey})
    : _aiService = AiMunshiService(apiKey: apiKey);

  Future<void> fetchReport({
    int days = 7,
    String? question,
    bool forceRefresh = false,
  }) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    _selectedDays = days;
    final bool isCustomQuestion =
        question != null && question.trim().isNotEmpty;

    if (!isCustomQuestion && !forceRefresh && _reportCache.containsKey(days)) {
      final cached = _reportCache[days]!;
      final isFresh =
          DateTime.now().difference(cached.fetchedAt) < _chacheValidation;

      if (isFresh) {
        _reportText = cached.text;
        notifyListeners();
        return;
      }
    }

    if (lastApiCallTime != null) {
      final elapsed = DateTime.now().difference(lastApiCallTime!);
      if (elapsed < _coolDownDuration) {
        final remaining = (_coolDownDuration - elapsed).inSeconds + 1;
        _reportText =
            'Thora intezar karein ($remaining seconds) phir dobara koshish karein.';
        notifyListeners();
        return;
      }
    }

    _isLoading = true;
    notifyListeners();

    try {
      final firestore = FirebaseFirestore.instance;
      final shopRef = firestore.collection('shop').doc(user.uid);
      final userRef = firestore.collection('users').doc(user.uid);

      final since = Timestamp.fromDate(
        DateTime.now().subtract(Duration(days: days)),
      );

      final results = await Future.wait([
        shopRef
            .collection('bills')
            .where('createdAt', isGreaterThanOrEqualTo: since)
            .get(),
        shopRef.collection('products').get(),
        userRef.collection('customers').get(),
      ]);

      final billSnap = results[0];
      final productsSnap = results[1];
      final customersSnap = results[2];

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

      double totalUdhaar = 0;
      final List pendingUdhaarCustomers = [];

      for (final doc in customersSnap.docs) {
        final data = doc.data();
        final double remaining = (data['remainingUdhaar'] ?? 0).toDouble();
        if (remaining > 0) {
          totalUdhaar += remaining;
          pendingUdhaarCustomers.add({
            'name': (data['name'] ?? '').toString(),
            'phone': (data['phone'] ?? '').toString(),
            'remainingRs': remaining.round(),
          });
        }
      }

      pendingUdhaarCustomers.sort(
        (a, b) => (b['remainingRs'] as int).compareTo(a['remainingRs'] as int),
      );

      final lowStock = productsSnap.docs
          .where((d) => ((d.data()['stock'] ?? 0) as int) <= 5)
          .map((d) => '${d.data()['name']} (baqi: ${d.data()['stock']})')
          .toList();

      final sortedItems = itemSalesCount.entries.toList()
        ..sort((a, b) => b.value.compareTo(a.value));
      final topSelling = {
        for (final entry in sortedItems.take(5)) entry.key: entry.value,
      };

      final int totalBills = billSnap.docs.length;
      final int avgBill = totalBills > 0
          ? (totalSales / totalBills).round()
          : 0;

      final summary = {
        'muddat': 'Pichhle $days din',
        'totalBills': totalBills,
        'kulSaleRs': totalSales.round(),
        'averageBillRs': avgBill,
        'kulBaqayaUdhaarRs': totalUdhaar.round(),
        'udhaarWaleGahakCount': pendingUdhaarCustomers.length,
        'topUdhaarCustomers': pendingUdhaarCustomers.take(5).toList(),
        'sabSeZyadaBikneWaleTop5Items': topSelling,
        'khatamHoneWalaStock': lowStock,
      };

      lastApiCallTime = DateTime.now();

      final resultText = await _aiService.generateReport(
        periodLabel: 'Pichhle $days din',
        shopSummary: summary,
        customQuestion: question,
      );

      _reportText = resultText;

      if (!isCustomQuestion && !resultText.startsWith('AI Error')) {
        _reportCache[days] = ChacheReport(
          text: resultText,
          fetchedAt: DateTime.now(),
        );
      }
    } catch (e) {
      _reportText = 'Report load karne mein masla aaya: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
