import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dukan_scan/Classes/udhar_customer.dart';
import 'package:firebase_auth/firebase_auth.dart';

class UdharService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CollectionReference get _customerRef {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    return _firestore.collection('users').doc(uid).collection('customers');
  }

  Stream<List<UdhaarCustomer>> getCustomerStream() {
    return _customerRef
        .orderBy('lastUpdated', descending: true)
        .snapshots()
        .map(
          (snap) => snap.docs
              .map((doc) => UdhaarCustomer.fromFirestore(doc))
              .toList(),
        );
  }

  Future<String> addCustomer({
    required String name,
    required String phone,
  }) async {
    final doc = await _customerRef.add({
      'name': name.trim(),
      'phone': phone.trim(),
      'totalUdhaar': 0.0,
      'totalPaid': 0.0,
      'remainingUdhaar': 0.0,
      'lastUpdated': FieldValue.serverTimestamp(),
    });
    return doc.id;
  }

  Future<void> addUdhaarBill({
    required String customerId,
    required double billAmount,
    required String itemsSummary,
  }) async {
    final customerDoc = _customerRef.doc(customerId);
    final batch = _firestore.batch();

    batch.set(customerDoc.collection('ledger').doc(), {
      'type': 'udhaar',
      'amount': billAmount,
      'itemsSummary': itemsSummary,
      'createdAt': FieldValue.serverTimestamp(),
    });

    batch.update(customerDoc, {
      'totalUdhaar': FieldValue.increment(billAmount),
      'remainingUdhaar': FieldValue.increment(billAmount),
      'lastUpdated': FieldValue.serverTimestamp(),
    });

    await batch.commit();
  }

  Future<void> recordVasooli({
    required String customerId,
    required double paidAmount,
    String note = 'Cash Payment Received',
  }) async {
    final customerDoc = _customerRef.doc(customerId);
    final batch = _firestore.batch();

    batch.set(customerDoc.collection('ledger').doc(), {
      'type': 'vasooli',
      'amount': paidAmount,
      'itemsSummary': note,
      'createdAt': FieldValue.serverTimestamp(),
    });

    batch.update(customerDoc, {
      'totalPaid': FieldValue.increment(paidAmount),
      'remainingUdhaar': FieldValue.increment(-paidAmount),
      'lastUpdated': FieldValue.serverTimestamp(),
    });

    await batch.commit();
  }
}
