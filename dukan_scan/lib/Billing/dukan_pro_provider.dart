import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dukan_scan/Billing/dukaan_billing_services.dart';
import 'package:dukan_scan/Billing/dukaan_config.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

class DukanProProvider extends ChangeNotifier {
  DukanProProvider({DukanBillingService? billing})
    : _billing = billing ?? DukanBillingService();

  final DukanBillingService _billing;
  StreamSubscription<DocumentSnapshot>? _userSub;

  bool isPro = false;
  bool isLoading = true;
  String? statusMessage;

  String? get formattedPrice => _billing.lifetimeProduct?.price;

  Future<void> init() async {
    isLoading = true;
    notifyListeners();

    if (!DukaanConfig.isDirectApk) {
      await _billing.initialize(
        onStatus: (unlocked, message) {
          if (unlocked) isPro = true;
          statusMessage = message;
          isLoading = false;
          notifyListeners();
        },
      );
    }

    attachUserListener();
    isLoading = false;
    notifyListeners();
  }

  void attachUserListener() {
    _userSub?.cancel();
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) {
      isPro = false;
      notifyListeners();
      return;
    }

    _userSub = FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .snapshots()
        .listen((doc) {
          isPro = doc.data()?['isPro'] == true;
          notifyListeners();
        });
  }

  Future<void> buyLifetimePro() async {
    isLoading = true;
    statusMessage = null;
    notifyListeners();
    try {
      await _billing.buyLifetimePro();
    } catch (e) {
      statusMessage = e.toString();
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> restorePurchases() async {
    isLoading = true;
    statusMessage = null;
    notifyListeners();
    await _billing.restorePurchases();
    isLoading = false;
    notifyListeners();
  }

  @override
  void dispose() {
    _userSub?.cancel();
    _billing.dispose();
    super.dispose();
  }
}
