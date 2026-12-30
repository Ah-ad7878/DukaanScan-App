import 'package:dukan_scan/providers/bill_scan_provider.dart';
import 'package:dukan_scan/providers/home_screen_provider.dart';
import 'package:dukan_scan/responsive/screen_responsive.dart';
import 'package:dukan_scan/widgets/qty.widget.dart';
import 'package:dukan_scan/widgets/scan_page_camera_section.dart';
import 'package:dukan_scan/widgets/show_payment_method_dialog.dart';
import 'package:dukan_scan/widgets/voice_bottom_sheet_func.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';

class BillingScreen extends StatefulWidget {
  const BillingScreen({super.key});

  @override
  State<BillingScreen> createState() => _BillingScreenState();
}

class _BillingScreenState extends State<BillingScreen> {
  int _billCounter = 127;
  String get _formattedBillNo => '#${_billCounter.toString().padLeft(4, '0')}';

  @override
  Widget build(BuildContext context) {
    final isTablet = ScreenResponsive.isTablet(context);
    final billingProvider = context.watch<BillingProvider>();

    return Scaffold(
      backgroundColor: const Color(0xFFF8F4EA),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: EdgeInsets.fromLTRB(
              20.w,
              MediaQuery.of(context).padding.top + 14.h,
              20.w,
              18.h,
            ),
            color: const Color(0xFF0C7A43),
            child: Center(
              child: SizedBox(
                width: isTablet ? 540.w : double.infinity,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'DukaanScan',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 22.sp,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        SizedBox(height: 2.h),
                        Text(
                          'Naya bill · Bill $_formattedBillNo',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.85),
                            fontSize: 13.sp,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        InkWell(
                          onTap: () => openVoiceBillSheet(
                            context: context,
                            billingProvider: billingProvider,
                            formattedBillNo: _formattedBillNo,
                            onBillCompleted: () {
                              if (mounted) {
                                setState(() => _billCounter++);
                              }
                            },
                          ),
                          borderRadius: BorderRadius.circular(20.r),
                          child: Container(
                            padding: EdgeInsets.all(8.w),
                            decoration: BoxDecoration(
                              color: const Color(0xFFE5A922),
                              borderRadius: BorderRadius.circular(20.r),
                            ),
                            child: Icon(
                              Icons.mic,
                              color: const Color(0xFF1E293B),
                              size: 20.sp,
                            ),
                          ),
                        ),
                        SizedBox(width: 10.w),
                        InkWell(
                          onTap: billingProvider.clearCart,
                          borderRadius: BorderRadius.circular(20.r),
                          child: Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 14.w,
                              vertical: 8.h,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.16),
                              borderRadius: BorderRadius.circular(20.r),
                            ),
                            child: Text(
                              'Saaf karein',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 13.sp,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: Center(
              child: SizedBox(
                width: isTablet ? 540.w : double.infinity,
                child: Padding(
                  padding: EdgeInsets.fromLTRB(16.w, 14.h, 16.w, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const ScanPageCameraSection(),
                      SizedBox(height: 16.h),
                      Text(
                        'SCAN HUI CHEEZEIN (${billingProvider.uniqueItemCount})',
                        style: TextStyle(
                          fontSize: 13.sp,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.5,
                          color: const Color(0xFF475569),
                        ),
                      ),
                      SizedBox(height: 10.h),
                      Expanded(
                        child: billingProvider.cartItems.isEmpty
                            ? Center(
                                child: Text(
                                  'Abhi koi item scan nahi hua',
                                  style: TextStyle(
                                    fontSize: 14.sp,
                                    color: const Color(0xFF94A3B8),
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              )
                            : ListView.separated(
                                padding: EdgeInsets.only(bottom: 16.h),
                                itemCount: billingProvider.cartItems.length,
                                separatorBuilder: (_, _) =>
                                    SizedBox(height: 10.h),
                                itemBuilder: (context, index) {
                                  final item = billingProvider.cartItems[index];
                                  return Container(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 16.w,
                                      vertical: 14.h,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(14.r),
                                    ),
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                item.name,
                                                style: TextStyle(
                                                  fontSize: 15.sp,
                                                  fontWeight: FontWeight.w700,
                                                  color: const Color(
                                                    0xFF1E293B,
                                                  ),
                                                ),
                                              ),
                                              SizedBox(height: 3.h),
                                              Text(
                                                'Rs ${item.price.toStringAsFixed(0)}',
                                                style: TextStyle(
                                                  fontSize: 13.sp,
                                                  color: const Color(
                                                    0xFF64748B,
                                                  ),
                                                  fontWeight: FontWeight.w500,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        qtyButton(
                                          icon: Icons.remove,
                                          isPrimary: false,
                                          onTap: () => billingProvider
                                              .decrementQty(index),
                                        ),
                                        Padding(
                                          padding: EdgeInsets.symmetric(
                                            horizontal: 14.w,
                                          ),
                                          child: Text(
                                            '${item.quantity}',
                                            style: TextStyle(
                                              fontSize: 16.sp,
                                              fontWeight: FontWeight.w800,
                                              color: const Color(0xFF1E293B),
                                            ),
                                          ),
                                        ),
                                        qtyButton(
                                          icon: Icons.add,
                                          isPrimary: true,
                                          onTap: () => billingProvider
                                              .incrementQty(index),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Container(
            width: double.infinity,
            padding: EdgeInsets.fromLTRB(20.w, 18.h, 20.w, 22.h),
            decoration: BoxDecoration(
              color: const Color(0xFF0C7A43),
              borderRadius: BorderRadius.vertical(top: Radius.circular(26.r)),
            ),
            child: Center(
              child: SizedBox(
                width: isTablet ? 540.w : double.infinity,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Kul Raqam',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.9),
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          'Rs ${_formatMoney(billingProvider.totalAmount)}',
                          style: TextStyle(
                            color: const Color(0xFFE5A922),
                            fontSize: 28.sp,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 16.h),
                    Row(
                      children: [
                        Expanded(
                          flex: 2,
                          child: SizedBox(
                            height: 50.h,
                            child: OutlinedButton(
                              onPressed:
                                  billingProvider.isSaving ||
                                      billingProvider.cartItems.isEmpty
                                  ? null
                                  : () async {
                                      final summary = billingProvider.cartItems
                                          .map(
                                            (item) =>
                                                '${item.name} (x${item.quantity})',
                                          )
                                          .join(', ');

                                      final isCompleted =
                                          await showPaymentModeDialog(
                                            context: context,
                                            billNumber: _formattedBillNo,
                                            totalAmount:
                                                billingProvider.totalAmount,
                                            itemsSummary: summary,
                                          );

                                      if (isCompleted == true && mounted) {
                                        setState(() => _billCounter++);
                                      }
                                    },
                              style: OutlinedButton.styleFrom(
                                side: BorderSide(
                                  color: Colors.white.withValues(alpha: 0.45),
                                  width: 1.3,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14.r),
                                ),
                              ),
                              child: billingProvider.isSaving
                                  ? SizedBox(
                                      width: 20.w,
                                      height: 20.w,
                                      child: const CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.white,
                                      ),
                                    )
                                  : Text(
                                      'Save',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 16.sp,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                            ),
                          ),
                        ),
                        SizedBox(width: 12.w),
                        Expanded(
                          flex: 3,
                          child: SizedBox(
                            height: 50.h,
                            child: ElevatedButton(
                              onPressed: billingProvider.isBillSaved
                                  ? () {
                                      context
                                          .read<HomeScreenProvider>()
                                          .changeNavIndex(3);
                                    }
                                  : null,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFFE5A922),
                                foregroundColor: const Color(0xFF1E293B),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14.r),
                                ),
                              ),
                              child: Text(
                                'Bill Print',
                                style: TextStyle(
                                  fontSize: 16.sp,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatMoney(double amount) {
    final intVal = amount.round().toString();
    return intVal.replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (m) => '${m[1]},',
    );
  }
}
