import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dukan_scan/Classes/bill_item_model_class.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';

class BillPreviewProvider extends ChangeNotifier {
  //intialize variables
  String _shopName = '';
  String _shopAddress = '';
  String _billNumber = '';
  DateTime? _billDate;
  List<BillItemModel> _items = [];

  bool _isLoading = true;
  bool _isPrinting = false;

  StreamSubscription? _latestBillSub;

  //create getters
  String get shopName => _shopName;
  String get shopAddress => _shopAddress;
  String get billNumber => _billNumber;
  DateTime? get billDate => _billDate;
  List<BillItemModel> get items => _items;
  bool get isLoading => _isLoading;
  bool get isPrinting => _isPrinting;

  //calculate total amount
  double get totalAmount =>
      _items.fold(0.0, (sum, item) => sum + item.subtotal);

  String get formattedTotal {
    final intVal = totalAmount.round().toString();
    return intVal.replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (m) => '${m[1]},',
    );
  }

  String get formattedDateLine {
    if (_billDate == null) return _billNumber;
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final dt = _billDate!;
    final day = dt.day;
    final month = months[dt.month - 1];
    final year = dt.year;
    final hour = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final min = dt.minute.toString().padLeft(2, '0');
    final amPm = dt.hour >= 12 ? 'PM' : 'AM';
    return '$day $month $year · $hour:$min $amPm · $_billNumber';
  }

  BillPreviewProvider() {
    initBillPreview();
  }

  /// fetch shop data from firebase
  Future<void> initBillPreview() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      _isLoading = false;
      notifyListeners();
      return;
    }

    final shopRef = FirebaseFirestore.instance.collection('shop').doc(user.uid);

    try {
      final shopDoc = await shopRef.get();
      if (shopDoc.exists && shopDoc.data() != null) {
        final data = shopDoc.data()!;
        _shopName = (data['shopName'] ?? data['name'] ?? '').toString();
        _shopAddress = (data['address'] ?? data['location'] ?? '').toString();
      }
    } catch (_) {}

    _latestBillSub?.cancel();
    _latestBillSub = shopRef
        .collection('bills')
        .orderBy('createdAt', descending: true)
        .limit(1)
        .snapshots()
        .listen((snapshot) {
          if (snapshot.docs.isNotEmpty) {
            _parseBillDoc(snapshot.docs.first.data());
          }
          _isLoading = false;
          notifyListeners();
        });
  }

  Future<void> loadBillById(String billId) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    _isLoading = true;
    notifyListeners();

    try {
      final doc = await FirebaseFirestore.instance
          .collection('shop')
          .doc(user.uid)
          .collection('bills')
          .doc(billId)
          .get();

      if (doc.exists && doc.data() != null) {
        _parseBillDoc(doc.data()!);
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void _parseBillDoc(Map<String, dynamic> data) {
    _billNumber = (data['billNumber'] ?? '').toString();

    final timestamp = data['createdAt'];
    _billDate = timestamp is Timestamp ? timestamp.toDate() : DateTime.now();

    final rawItems = (data['items'] as List<dynamic>? ?? []);
    _items = rawItems.map((e) {
      final map = Map<String, dynamic>.from(e as Map);
      return BillItemModel(
        productId: (map['productId'] ?? '').toString(),
        name: (map['name'] ?? '').toString(),
        barcode: (map['barcode'] ?? '').toString(),
        price: (map['price'] ?? 0).toDouble(),
        availableStock: 0,
        quantity: (map['quantity'] ?? 1) as int,
      );
    }).toList();
  }

  String buildWhatsAppMessage() {
    final buffer = StringBuffer();
    if (_shopName.isNotEmpty) buffer.writeln('*$_shopName*');
    if (_shopAddress.isNotEmpty) buffer.writeln(_shopAddress);
    buffer.writeln(formattedDateLine);
    buffer.writeln('------------------------');
    for (final item in _items) {
      buffer.writeln(
        '${item.name} x${item.quantity}  —  Rs ${item.subtotal.toStringAsFixed(0)}',
      );
    }
    buffer.writeln('------------------------');
    buffer.writeln('*Total: Rs $formattedTotal*');
    buffer.writeln('Shukriya, phir tashreef layein!');
    return buffer.toString();
  }

  Future<bool> printOnThermalPrinter() async {
    if (_items.isEmpty) return false;
    _isPrinting = true;
    notifyListeners();
    try {
      await Future.delayed(const Duration(milliseconds: 600));
      return true;
    } finally {
      _isPrinting = false;
      notifyListeners();
    }
  }

  Future<void> shareOnWhatsApp() async {
    if (_items.isEmpty) return;
    final message = buildWhatsAppMessage();
    debugPrint(message);
  }

  @override
  void dispose() {
    _latestBillSub?.cancel();
    super.dispose();
  }
}
