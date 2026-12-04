import 'package:cloud_firestore/cloud_firestore.dart';

class UdhaarCustomer {
  final String id;
  final String name;
  final String phone;
  final double totalUdhaar;
  final double totalPaid;
  final double remainingUdhaar;
  final DateTime lastUpdated;

  UdhaarCustomer({
    required this.id,
    required this.name,
    required this.phone,
    required this.totalUdhaar,
    required this.totalPaid,
    required this.remainingUdhaar,
    required this.lastUpdated,
  });

  factory UdhaarCustomer.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return UdhaarCustomer(
      id: doc.id,
      name: data['name'] ?? '',
      phone: data['phone'] ?? '',
      totalUdhaar: (data['totalUdhaar'] ?? 0).toDouble(),
      totalPaid: (data['totalPaid'] ?? 0).toDouble(),
      remainingUdhaar: (data['remainingUdhaar'] ?? 0).toDouble(),
      lastUpdated:
          (data['lastUpdated'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'phone': phone,
      'totalUdhaar': totalUdhaar,
      'totalPaid': totalPaid,
      'remainingUdhaar': remainingUdhaar,
      'lastUpdated': Timestamp.fromDate(lastUpdated),
    };
  }
}
