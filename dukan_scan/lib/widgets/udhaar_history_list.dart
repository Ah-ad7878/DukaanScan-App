import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';

class UdhaarHistoryList extends StatelessWidget {
  final String uid;
  final String customerId;
  final bool isTablet;

  const UdhaarHistoryList({
    super.key,
    required this.uid,
    required this.customerId,
    required this.isTablet,
  });

  static const Color _green = Color(0xFF0C7A43);
  static const Color _gold = Color(0xFFD99B26);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 8.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18.r),
      ),
      child: StreamBuilder(
        stream: FirebaseFirestore.instance
            .collection('users')
            .doc(uid)
            .collection('customers')
            .doc(customerId)
            .collection('ledger')
            .orderBy('createdAt', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(
              child: CircularProgressIndicator(color: _green),
            );
          }
          final docs = snapshot.data!.docs;
          if (docs.isEmpty) {
            return const Center(child: Text('No transactions recorded yet'));
          }
          return ListView.separated(
            itemCount: docs.length,
            separatorBuilder: (_, _) =>
                Divider(height: 16.h, color: const Color(0xFFE2E8F0)),
            itemBuilder: (context, index) {
              final data = docs[index].data();
              final isReceived = data['type'] == 'vasooli';
              final amount = (data['amount'] ?? 0).toDouble();
              final ts =
                  (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now();

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${isReceived ? 'Received' : 'Added'} - Rs. ${NumberFormat('#,##0').format(amount)}',
                    style: TextStyle(
                      fontSize: isTablet ? 17.0 : 14.sp,
                      fontWeight: FontWeight.w800,
                      color: isReceived ? _green : _gold,
                    ),
                  ),
                  Text(
                    DateFormat('dd.MM.yyyy, h:mm a').format(ts),
                    style: TextStyle(
                      fontSize: isTablet ? 14.0 : 11.5.sp,
                      color: const Color(0xFF64748B),
                    ),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}
