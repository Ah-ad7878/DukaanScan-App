import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dukan_scan/Classes/udhar_customer.dart';
import 'package:dukan_scan/Classes/udhar_service.dart';
import 'package:dukan_scan/Classes/what_app_bill_helper.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

enum UdhaarFilter { sab, baqaya, clear }

class UdhaarProvider extends ChangeNotifier {
  final UdharService _service = UdharService();

  List<UdhaarCustomer> _allCustomers = [];
  String _searchQuery = '';
  UdhaarFilter _selectedFilter = UdhaarFilter.sab;
  bool _isLoading = true;
  bool _isSaving = false;
  StreamSubscription<List<UdhaarCustomer>>? _subscription;

  UdhaarProvider() {
    listenToCustomer();
  }

  bool get isLoading => _isLoading;
  bool get isSaving => _isSaving;
  String get searchQuery => _searchQuery;
  UdhaarFilter get selectedFilter => _selectedFilter;

  int get totalCount => _allCustomers.length;
  int get baqayaCount =>
      _allCustomers.where((c) => c.remainingUdhaar > 0).length;
  int get clearCount =>
      _allCustomers.where((c) => c.remainingUdhaar <= 0).length;

  double get kulBaqayaWasoolKarna =>
      _allCustomers.fold(0.0, (sum, c) => sum + c.remainingUdhaar);

  List<UdhaarCustomer> get filteredCustomers {
    return _allCustomers.where((c) {
      final matchesFilter = switch (_selectedFilter) {
        UdhaarFilter.sab => true,
        UdhaarFilter.baqaya => c.remainingUdhaar > 0,
        UdhaarFilter.clear => c.remainingUdhaar <= 0,
      };
      if (!matchesFilter) return false;
      if (_searchQuery.trim().isEmpty) return true;
      final q = _searchQuery.toLowerCase();
      return c.name.toLowerCase().contains(q) || c.phone.contains(q);
    }).toList();
  }

  void listenToCustomer() {
    _subscription?.cancel();
    _isLoading = true;
    notifyListeners();

    _subscription = _service.getCustomerStream().listen(
      (list) {
        _allCustomers = list;
        _isLoading = false;
        notifyListeners();
      },
      onError: (_) {
        _isLoading = false;
        notifyListeners();
      },
    );
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setFilter(UdhaarFilter filter) {
    _selectedFilter = filter;
    notifyListeners();
  }

  Future<String?> addnewCustomer({
    required String name,
    required String phone,
  }) async {
    _isSaving = true;
    notifyListeners();
    try {
      return await _service.addCustomer(name: name, phone: phone);
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  Future<void> saveEntry({
    required UdhaarCustomer customer,
    required bool isPaymentWasool,
    required double amount,
    required String note,
    required bool sendWhatsAppReceipt,
    String shopName = 'DukaanScan Store',
  }) async {
    _isSaving = true;
    notifyListeners();
    try {
      if (isPaymentWasool) {
        await _service.recordVasooli(
          customerId: customer.id,
          paidAmount: amount,
          note: note.trim().isEmpty ? 'Payment mili' : note.trim(),
        );
      } else {
        await _service.addUdhaarBill(
          customerId: customer.id,
          billAmount: amount,
          itemsSummary: note.trim().isEmpty ? 'Udhaar' : note.trim(),
        );
      }

      if (sendWhatsAppReceipt) {
        final double updatedBaqaya = isPaymentWasool
            ? (customer.remainingUdhaar - amount)
            : (customer.remainingUdhaar + amount);

        await WhatsAppBillHelper.sendUdhaarBill(
          customerName: customer.name,
          customerPhone: customer.phone,
          shopName: shopName,
          itemsSummary: note.trim().isEmpty
              ? (isPaymentWasool ? 'Payment Wasool' : 'Udhaar Entry')
              : note.trim(),
          currentBill: amount,
          remainingUdhaar: updatedBaqaya,
        );
      }
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  Future<void> shareReminder({
    required UdhaarCustomer customer,
    String shopName = 'DukaanScan Store',
  }) async {
    await WhatsAppBillHelper.sendUdhaarBill(
      customerName: customer.name,
      customerPhone: customer.phone,
      shopName: shopName,
      itemsSummary: 'Kul Baqaya Yaad-dehani',
      currentBill: 0,
      remainingUdhaar: customer.remainingUdhaar,
    );
  }

  Future<void> deleteCustomer(String customerId) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    try {
      final customerRef = FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .collection('customers')
          .doc(customerId);

      final ledgerSnapshot = await customerRef.collection('ledger').get();
      final batch = FirebaseFirestore.instance.batch();

      for (final doc in ledgerSnapshot.docs) {
        batch.delete(doc.reference);
      }

      batch.delete(customerRef);
      await batch.commit();
    } catch (e) {
      debugPrint('Error deleting customer: $e');
      rethrow;
    }
  }

  Future<void> addUdhaarFromBill({
    required String customerName,
    required String phoneNumber,
    required String itemsDescription,
    required double amount,
  }) async {
    _isSaving = true;
    notifyListeners();

    try {
      String? customerId;

      final existingIndex = _allCustomers.indexWhere(
        (c) =>
            (phoneNumber.isNotEmpty && c.phone == phoneNumber) ||
            c.name.toLowerCase() == customerName.toLowerCase(),
      );

      if (existingIndex != -1) {
        customerId = _allCustomers[existingIndex].id;
      } else {
        customerId = await _service.addCustomer(
          name: customerName,
          phone: phoneNumber,
        );
      }

      await _service.addUdhaarBill(
        customerId: customerId,
        billAmount: amount,
        itemsSummary: itemsDescription.isEmpty
            ? 'Udhaar Bill'
            : itemsDescription,
      );
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
