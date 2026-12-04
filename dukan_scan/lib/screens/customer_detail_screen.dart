import 'package:dukan_scan/Classes/udhar_customer.dart';
import 'package:dukan_scan/providers/udhaar_provider.dart';
import 'package:dukan_scan/responsive/screen_responsive.dart';
import 'package:dukan_scan/widgets/edit_customer_sheet_data.dart';
import 'package:dukan_scan/widgets/udhaar_history_list.dart';
import 'package:dukan_scan/widgets/udhassr_transition_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

class CustomerDetailScreen extends StatelessWidget {
  final String customerId;
  final String shopName;

  const CustomerDetailScreen({
    super.key,
    required this.customerId,
    required this.shopName,
  });

  static const Color _green = Color(0xFF0C7A43);
  static const Color _cream = Color(0xFFFAF8F2);
  static const Color _gold = Color(0xFFD99B26);

  @override
  Widget build(BuildContext context) {
    final customer = context
        .watch<UdhaarProvider>()
        .filteredCustomers
        .where((c) => c.id == customerId)
        .firstOrNull;
    final isTablet = ScreenResponsive.isTablet(context);

    if (customer == null) {
      return const Scaffold(
        backgroundColor: _cream,
        body: Center(child: CircularProgressIndicator(color: _green)),
      );
    }

    final uid = FirebaseAuth.instance.currentUser!.uid;
    final formattedBalance = NumberFormat('#,##0')
        .format(customer.remainingUdhaar);

    return Scaffold(
      backgroundColor: _cream,
      appBar: AppBar(
        backgroundColor: _cream,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: Color(0xFF0F172A),
          ),
        ),
        title: Text(
          'Customer Details',
          style: TextStyle(
            color: const Color(0xFF0F172A),
            fontSize: isTablet ? 20.0 : 16.sp,
            fontWeight: FontWeight.w800,
          ),
        ),
        actions: [
          TextButton.icon(
            onPressed: () => _openSheet(
              context,
              EditCustomerSheet(customer: customer, uid: uid),
            ),
            icon: const Icon(Icons.edit_outlined, size: 18, color: _green),
            label: const Text(
              'Edit',
              style: TextStyle(color: _green, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
      body: Center(
        child: SizedBox(
          width: isTablet ? 640.0 : double.infinity,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: isTablet ? 28.0 : 18.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildBalanceCard(customer, formattedBalance, isTablet),
                SizedBox(height: 14.h),
                _buildActionButtons(context, customer, isTablet),
                SizedBox(height: 18.h),
                Text(
                  'Transaction History',
                  style: TextStyle(
                    fontSize: isTablet ? 18.5 : 15.sp,
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFF0F172A),
                  ),
                ),
                SizedBox(height: 10.h),
                Expanded(
                  child: UdhaarHistoryList(
                    uid: uid,
                    customerId: customerId,
                    isTablet: isTablet,
                  ),
                ),
                SizedBox(height: 16.h),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBalanceCard(
    UdhaarCustomer customer,
    String balance,
    bool isTablet,
  ) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(isTablet ? 22.0 : 16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            customer.name,
            style: TextStyle(
              fontSize: isTablet ? 23.0 : 18.sp,
              fontWeight: FontWeight.w800,
              color: const Color(0xFF0F172A),
            ),
          ),
          Text(
            customer.phone,
            style: TextStyle(
              fontSize: isTablet ? 16.0 : 13.sp,
              color: const Color(0xFF475569),
            ),
          ),
          SizedBox(height: 14.h),
          Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(vertical: isTablet ? 22.0 : 16.h),
            decoration: BoxDecoration(
              color: _gold,
              borderRadius: BorderRadius.circular(14.r),
            ),
            child: Column(
              children: [
                Text(
                  'Remaining Balance:',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.9),
                    fontSize: isTablet ? 15.0 : 12.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  'Rs. $balance',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: isTablet ? 34.0 : 26.sp,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons(
    BuildContext context,
    UdhaarCustomer customer,
    bool isTablet,
  ) {
    return Row(
      children: [
        Expanded(
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: _gold,
              padding: EdgeInsets.symmetric(vertical: isTablet ? 17.0 : 13.h),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12.r),
              ),
            ),
            onPressed: () => _openSheet(
              context,
              UdhaarTransactionSheet(
                customer: customer,
                isReceivePayment: false,
                shopName: shopName,
              ),
            ),
            child: Text(
              'Add Udhaar',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w800,
                fontSize: isTablet ? 16.5 : 13.5.sp,
              ),
            ),
          ),
        ),
        SizedBox(width: 12.w),
        Expanded(
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: _green,
              padding: EdgeInsets.symmetric(vertical: isTablet ? 17.0 : 13.h),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12.r),
              ),
            ),
            onPressed: () => _openSheet(
              context,
              UdhaarTransactionSheet(
                customer: customer,
                isReceivePayment: true,
                shopName: shopName,
              ),
            ),
            child: Text(
              'Receive Payment',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w800,
                fontSize: isTablet ? 16.5 : 13.5.sp,
              ),
            ),
          ),
        ),
      ],
    );
  }

  void _openSheet(BuildContext context, Widget sheet) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => sheet,
    );
  }
}
