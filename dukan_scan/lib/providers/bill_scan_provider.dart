import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dukan_scan/Classes/bill_item_model_class.dart';
import 'package:dukan_scan/providers/product_page_provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';

class BillingProvider extends ChangeNotifier {
  final List<BillItemModel> _cartItems = [];
  bool _isSaving = false;
  bool _isBillSaved = false;
  String? _lastScannedCode;
  DateTime? _lastScanTime;

  List<BillItemModel> get cartItems => _cartItems;
  bool get isSaving => _isSaving;
  int get uniqueItemCount => _cartItems.length;
  bool get isBillSaved => _isBillSaved;

  double get totalAmount {
    return _cartItems.fold(0.0, (sum, item) => sum + item.subtotal);
  }

  String handleScannedBarcode(String rawCode, ProductProvider productProvider) {
    final code = rawCode.trim();
    if (code.isEmpty) return 'cooldown';

    final now = DateTime.now();
    if (_lastScannedCode == code &&
        _lastScanTime != null &&
        now.difference(_lastScanTime!).inMilliseconds < 1500) {
      return 'cooldown';
    }

    _lastScannedCode = code;
    _lastScanTime = now;

    final product = productProvider.findByBarcode(code);
    if (product == null) {
      return 'not_found';
    }

    final int stock = (product['stock'] ?? 0) as int;
    final String productId = product['id'].toString();

    final existingIndex = _cartItems.indexWhere(
      (item) => item.productId == productId,
    );

    if (existingIndex != -1) {
      if (_cartItems[existingIndex].quantity >= stock) {
        return 'out_of_stock';
      }
      _cartItems[existingIndex].quantity++;
      _isBillSaved = false;
      notifyListeners();
      return 'added';
    } else {
      if (stock <= 0) {
        return 'out_of_stock';
      }
      _cartItems.add(
        BillItemModel(
          productId: productId,
          name: (product['name'] ?? '').toString(),
          barcode: code,
          price: (product['price'] ?? 0).toDouble(),
          availableStock: stock,
          quantity: 1,
        ),
      );
      _isBillSaved = false;
      notifyListeners();
      return 'added';
    }
  }

  void incrementQty(int index) {
    if (index < 0 || index >= _cartItems.length) return;
    if (_cartItems[index].quantity < _cartItems[index].availableStock) {
      _cartItems[index].quantity++;
      _isBillSaved = false;
      notifyListeners();
    }
  }

  void decrementQty(int index) {
    if (index < 0 || index >= _cartItems.length) return;
    if (_cartItems[index].quantity > 1) {
      _cartItems[index].quantity--;
    } else {
      _cartItems.removeAt(index);
    }
    _isBillSaved = false;
    notifyListeners();
  }

  void clearCart() {
    _cartItems.clear();
    _lastScannedCode = null;
    notifyListeners();
  }

  double _calculateSimilarity(String s1, String s2) {
    if (s1 == s2) return 1.0;
    if (s1.isEmpty || s2.isEmpty) return 0.0;

    final len1 = s1.length;
    final len2 = s2.length;
    final dp = List.generate(len1 + 1, (_) => List.filled(len2 + 1, 0));

    for (int i = 0; i <= len1; i++) dp[i][0] = i;
    for (int j = 0; j <= len2; j++) dp[0][j] = j;

    for (int i = 1; i <= len1; i++) {
      for (int j = 1; j <= len2; j++) {
        final cost = s1[i - 1] == s2[j - 1] ? 0 : 1;
        dp[i][j] = [
          dp[i - 1][j] + 1,
          dp[i][j - 1] + 1,
          dp[i - 1][j - 1] + cost,
        ].reduce((a, b) => a < b ? a : b);
      }
    }

    final maxLen = len1 > len2 ? len1 : len2;
    return 1.0 - (dp[len1][len2] / maxLen);
  }

  Map<String, dynamic>? _findBestProductMatch(
    String spokenName,
    List allProducts,
  ) {
    Map<String, dynamic>? bestMatch;
    double highestScore = 0.0;
    final spokenWords = spokenName.split(RegExp(r'\s+'));

    for (final p in allProducts) {
      final pName = (p['name'] ?? '').toString().trim().toLowerCase();
      if (pName.isEmpty) continue;

      if (pName == spokenName) return p;

      double score = _calculateSimilarity(spokenName, pName);

      if (score < 0.85 &&
          (pName.contains(spokenName) || spokenName.contains(pName))) {
        score = 0.85;
      }

      // Word-by-word fuzzy check (spelling mistakes pakarne ke liye)
      if (score < 0.65) {
        final pWords = pName.split(RegExp(r'\s+'));
        for (final sWord in spokenWords) {
          if (sWord.length < 3) continue;
          for (final pWord in pWords) {
            if (pWord.length < 3) continue;
            final wScore = _calculateSimilarity(sWord, pWord);
            if (wScore > score) score = wScore;
          }
        }
      }

      if (score > highestScore && score >= 0.55) {
        highestScore = score;
        bestMatch = p;
      }
    }

    return bestMatch;
  }

  Map<String, List<String>> addItemsFromVoice(
    List<dynamic> voiceItems,
    List allProducts,
  ) {
    final List<String> added = [];
    final List<String> notFound = [];
    final List<String> outOfStock = [];

    for (final vItem in voiceItems) {
      final spokenName = vItem.name.toString().trim().toLowerCase();
      final int requestedQty = (vItem.quantity is num)
          ? (vItem.quantity as num).round().clamp(1, 999)
          : 1;

      if (spokenName.isEmpty) continue;

      final matchedProduct = _findBestProductMatch(spokenName, allProducts);

      if (matchedProduct == null) {
        notFound.add(vItem.name.toString());
        continue;
      }

      final int stock = (matchedProduct['stock'] ?? 0) as int;
      final String productId = matchedProduct['id'].toString();
      final String productName = (matchedProduct['name'] ?? '').toString();

      if (stock <= 0) {
        outOfStock.add(productName);
        continue;
      }

      final existingIndex = _cartItems.indexWhere(
        (item) => item.productId == productId,
      );

      if (existingIndex != -1) {
        final newQty = _cartItems[existingIndex].quantity + requestedQty;
        _cartItems[existingIndex].quantity = newQty > stock ? stock : newQty;
      } else {
        final finalQty = requestedQty > stock ? stock : requestedQty;
        _cartItems.add(
          BillItemModel(
            productId: productId,
            name: productName,
            barcode: (matchedProduct['barcode'] ?? '').toString(),
            price: (matchedProduct['price'] ?? 0).toDouble(),
            availableStock: stock,
            quantity: finalQty,
          ),
        );
      }

      added.add(productName);
    }

    if (added.isNotEmpty) {
      _isBillSaved = false;
      notifyListeners();
    }

    return {'added': added, 'notFound': notFound, 'outOfStock': outOfStock};
  }

  Future<String?> saveBill({required String billNumber}) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null || _cartItems.isEmpty) return null;

    _isSaving = true;
    notifyListeners();

    try {
      final firestore = FirebaseFirestore.instance;
      final shopRef = firestore.collection('shop').doc(user.uid);
      final billRef = shopRef.collection('bills').doc();

      final batch = firestore.batch();

      batch.set(billRef, {
        'billNumber': billNumber,
        'totalAmount': totalAmount,
        'itemCount': _cartItems.fold<int>(0, (s, i) => s + i.quantity),
        'items': _cartItems.map((e) => e.toMap()).toList(),
        'createdAt': FieldValue.serverTimestamp(),
      });

      for (final item in _cartItems) {
        final productRef = shopRef.collection('products').doc(item.productId);
        batch.update(productRef, {
          'stock': FieldValue.increment(-item.quantity),
        });
      }

      await batch.commit();

      _cartItems.clear();
      _lastScannedCode = null;
      _isSaving = false;
      _isBillSaved = true;
      notifyListeners();
      return billRef.id;
    } catch (e) {
      _isSaving = false;
      notifyListeners();
      return null;
    }
  }

  Future<bool> deductStockForUdhaar() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null || _cartItems.isEmpty) return false;

    _isSaving = true;
    notifyListeners();

    try {
      final firestore = FirebaseFirestore.instance;
      final shopRef = firestore.collection('shop').doc(user.uid);
      final batch = firestore.batch();

      for (final item in _cartItems) {
        final productRef = shopRef.collection('products').doc(item.productId);
        batch.update(productRef, {
          'stock': FieldValue.increment(-item.quantity),
        });
      }

      await batch.commit();

      _cartItems.clear();
      _lastScannedCode = null;
      _isSaving = false;
      _isBillSaved = true;
      notifyListeners();
      return true;
    } catch (e) {
      _isSaving = false;
      notifyListeners();
      return false;
    }
  }
}
