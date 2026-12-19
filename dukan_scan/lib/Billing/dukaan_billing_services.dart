import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:in_app_purchase/in_app_purchase.dart';

class DukanBillingService {
  DukanBillingService({
    InAppPurchase? iap,
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
  }) : _iap = iap ?? InAppPurchase.instance,
       _firestore = firestore ?? FirebaseFirestore.instance,
       _auth = auth ?? FirebaseAuth.instance;

  static const String lifetimeProductId = 'dukaanscan_pro_lifetime';

  final InAppPurchase _iap;
  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  StreamSubscription<List<PurchaseDetails>>? _subscription;
  ProductDetails? lifetimeProduct;
  bool isAvailable = false;

  Future<void> initialize({
    required void Function(bool isPro, String? message) onStatus,
  }) async {
    isAvailable = await _iap.isAvailable();
    if (!isAvailable) {
      onStatus(false, 'Play Billing is not available on this build.');
      return;
    }

    await _subscription?.cancel();
    _subscription = _iap.purchaseStream.listen(
      (purchases) => _handlePurchases(purchases, onStatus),
      onError: (_) => onStatus(false, 'Purchase stream error.'),
    );

    final response = await _iap.queryProductDetails({lifetimeProductId});
    if (response.error != null) {
      onStatus(false, response.error!.message);
      return;
    }

    if (response.productDetails.isNotEmpty) {
      lifetimeProduct = response.productDetails.first;
    } else if (response.notFoundIDs.isNotEmpty) {
      onStatus(false, 'Product not found in Play Console.');
    }
  }

  Future<void> buyLifetimePro() async {
    final product = lifetimeProduct;
    if (!isAvailable || product == null) {
      throw StateError('Lifetime product not loaded from Play Console.');
    }

    final param = PurchaseParam(productDetails: product);
    await _iap.buyNonConsumable(purchaseParam: param);
  }

  Future<void> restorePurchases() async {
    if (!isAvailable) {
      throw StateError('Play Billing is not available on this build.');
    }
    await _iap.restorePurchases();
  }

  Future<void> _handlePurchases(
    List<PurchaseDetails> purchases,
    void Function(bool isPro, String? message) onStatus,
  ) async {
    for (final purchase in purchases) {
      if (purchase.productID != lifetimeProductId) continue;

      switch (purchase.status) {
        case PurchaseStatus.pending:
          onStatus(false, 'Payment pending...');
          break;

        case PurchaseStatus.purchased:
        case PurchaseStatus.restored:
          final uid = _auth.currentUser?.uid;
          if (uid == null) {
            onStatus(false, 'Login required to sync Pro entitlement.');
            continue;
          }

          await _unlockFirestoreEntitlement(uid, purchase);
          if (purchase.pendingCompletePurchase) {
            await _iap.completePurchase(purchase);
          }
          onStatus(true, 'DukaanScan Pro unlocked.');
          break;

        case PurchaseStatus.error:
          onStatus(false, purchase.error?.message ?? 'Purchase failed.');
          break;

        case PurchaseStatus.canceled:
          onStatus(false, 'Purchase canceled.');
          break;
      }
    }
  }

  Future<void> _unlockFirestoreEntitlement(
    String uid,
    PurchaseDetails purchase,
  ) async {
    await _firestore.collection('users').doc(uid).set({
      'isPro': true,
      'proSource': 'google_play',
      'proProductId': purchase.productID,
      'purchaseId': purchase.purchaseID,
      'verificationData': purchase.verificationData.serverVerificationData,
      'proUpdatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  void dispose() {
    _subscription?.cancel();
  }
}
