import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dukan_scan/Billing/dukaan_billing_services.dart';
import 'package:dukan_scan/Billing/dukaan_config.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

class DukanProProvider extends ChangeNotifier {
  DukanProProvider({
    DukanBillingService? billing,
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
  }) : _billing = billing ?? DukanBillingService(),
       _firestore = firestore ?? FirebaseFirestore.instance,
       _auth = auth ?? FirebaseAuth.instance;

  final DukanBillingService _billing;
  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  StreamSubscription<DocumentSnapshot>? _userSub;
  StreamSubscription<User?>? _authSub;

  bool isPro = false;
  bool isLoading = true;
  String? statusMessage;

  String? get formattedPrice => _billing.lifetimeProduct?.price;

  Future<void> init() async {
    isLoading = true;
    statusMessage = null;
    notifyListeners();

    await _authSub?.cancel();
    _authSub = _auth.authStateChanges().listen((user) {
      unawaited(_attachUserListener(user?.uid));
    });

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

    await _attachUserListener(_auth.currentUser?.uid);
    isLoading = false;
    notifyListeners();
  }

  Future<void> _attachUserListener(String? uid) async {
    await _userSub?.cancel();
    _userSub = null;

    if (uid == null) {
      isPro = false;
      statusMessage = null;
      notifyListeners();
      return;
    }

    _userSub = _firestore
        .collection('users')
        .doc(uid)
        .snapshots()
        .listen(
          (doc) {
            final data = doc.data();
            isPro = data?['isPro'] == true;
            statusMessage = null;
            notifyListeners();
          },
          onError: (Object error) {
            isPro = false;
            statusMessage = 'Unable to sync Pro status.';
            notifyListeners();
          },
        );
  }

  Future<void> buyLifetimePro() async {
    if (DukaanConfig.isDirectApk) {
      statusMessage = 'Use activation code for direct APK builds.';
      notifyListeners();
      return;
    }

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
    if (DukaanConfig.isDirectApk) {
      statusMessage = 'Restore is only available on Google Play builds.';
      notifyListeners();
      return;
    }

    isLoading = true;
    statusMessage = null;
    notifyListeners();
    try {
      await _billing.restorePurchases();
    } catch (e) {
      statusMessage = e.toString();
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    unawaited(_authSub?.cancel());
    unawaited(_userSub?.cancel());
    _billing.dispose();
    super.dispose();
  }
}
