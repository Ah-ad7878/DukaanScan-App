import 'package:dukan_scan/providers/bill_perview_page_provider.dart';
import 'package:dukan_scan/responsive/screen_responsive.dart';
import 'package:dukan_scan/widgets/dash_divider.dart' show DashedDivider;
import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';

class BillPreviewScreen extends StatelessWidget {
  const BillPreviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isTablet = ScreenResponsive.isTablet(context);
    final provider = context.watch<BillPreviewProvider>();

    return Scaffold(
      backgroundColor: const Color(0xFFF8F4EA),
      body: SafeArea(
        child: Center(
          child: SizedBox(
            width: isTablet ? 520.w : double.infinity,
            child: Padding(
              padding: EdgeInsets.fromLTRB(20.w, 18.h, 20.w, 22.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Bill Preview',
                    style: TextStyle(
                      fontSize: ScreenResponsive.getValue(
                        context,
                        mobile: 22.sp,
                        tablet: 26.sp,
                      ),
                      fontWeight: FontWeight.w800,
                      color: const Color(0xFF0C7A43),
                    ),
                  ),
                  SizedBox(height: 18.h),

                  if (provider.isLoading)
                    const Expanded(
                      child: Center(
                        child: CircularProgressIndicator(
                          color: Color(0xFF0C7A43),
                        ),
                      ),
                    )
                  else if (provider.items.isEmpty)
                    Expanded(
                      child: Center(
                        child: Text(
                          'Abhi koi bill mojood nahi',
                          style: TextStyle(
                            fontSize: 15.sp,
                            color: const Color(0xFF94A3B8),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    )
                  else ...[
                    Container(
                      width: double.infinity,
                      padding: EdgeInsets.fromLTRB(22.w, 24.h, 22.w, 22.h),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18.r),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.05),
                            blurRadius: 14,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (provider.shopName.isNotEmpty)
                            Text(
                              provider.shopName,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 21.sp,
                                fontWeight: FontWeight.w900,
                                color: const Color(0xFF0C7A43),
                              ),
                            ),
                          if (provider.shopAddress.isNotEmpty) ...[
                            SizedBox(height: 4.h),
                            Text(
                              provider.shopAddress,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 13.sp,
                                fontWeight: FontWeight.w500,
                                color: const Color(0xFF64748B),
                              ),
                            ),
                          ],
                          SizedBox(height: 4.h),
                          Text(
                            provider.formattedDateLine,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 12.sp,
                              fontWeight: FontWeight.w500,
                              color: const Color(0xFF64748B),
                            ),
                          ),

                          Padding(
                            padding: EdgeInsets.symmetric(vertical: 16.h),
                            child: const DashedDivider(),
                          ),

                          // Scanned Items List
                          ConstrainedBox(
                            constraints: BoxConstraints(maxHeight: 230.h),
                            child: ListView.separated(
                              shrinkWrap: true,
                              itemCount: provider.items.length,
                              separatorBuilder: (_, _) =>
                                  SizedBox(height: 12.h),
                              itemBuilder: (_, index) {
                                final item = provider.items[index];
                                return Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        '${item.name} ×${item.quantity}',
                                        style: TextStyle(
                                          fontSize: 14.5.sp,
                                          fontWeight: FontWeight.w500,
                                          color: const Color(0xFF1E293B),
                                        ),
                                      ),
                                    ),
                                    SizedBox(width: 12.w),
                                    Text(
                                      item.subtotal.toStringAsFixed(0),
                                      style: TextStyle(
                                        fontSize: 14.5.sp,
                                        fontWeight: FontWeight.w600,
                                        color: const Color(0xFF1E293B),
                                      ),
                                    ),
                                  ],
                                );
                              },
                            ),
                          ),

                          Padding(
                            padding: EdgeInsets.symmetric(vertical: 16.h),
                            child: const DashedDivider(),
                          ),

                          // Total Row
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Total',
                                style: TextStyle(
                                  fontSize: 20.sp,
                                  fontWeight: FontWeight.w900,
                                  color: const Color(0xFF1E293B),
                                ),
                              ),
                              Text(
                                'Rs ${provider.formattedTotal}',
                                style: TextStyle(
                                  fontSize: 22.sp,
                                  fontWeight: FontWeight.w900,
                                  color: const Color(0xFF0C7A43),
                                ),
                              ),
                            ],
                          ),

                          SizedBox(height: 18.h),
                          Text(
                            'Shukriya, phir tashreef layein!',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 13.sp,
                              fontWeight: FontWeight.w500,
                              color: const Color(0xFF64748B),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const Spacer(),

                    SizedBox(
                      width: double.infinity,
                      height: 52.h,
                      child: ElevatedButton(
                        onPressed: provider.isPrinting
                            ? null
                            : () async {
                                final ok = await provider
                                    .printOnThermalPrinter();
                                if (ok && context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        'Thermal printer par print bhej diya gaya!',
                                      ),
                                      backgroundColor: Color(0xFF0C7A43),
                                    ),
                                  );
                                }
                              },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFE5A922),
                          foregroundColor: const Color(0xFF1E293B),
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14.r),
                          ),
                        ),
                        child: provider.isPrinting
                            ? SizedBox(
                                width: 22.w,
                                height: 22.w,
                                child: const CircularProgressIndicator(
                                  strokeWidth: 2.2,
                                  color: Color(0xFF1E293B),
                                ),
                              )
                            : Text(
                                'Thermal Printer par Print',
                                style: TextStyle(
                                  fontSize: 16.sp,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                      ),
                    ),

                    SizedBox(height: 12.h),

                    // Outlined WhatsApp Button (Full Width)
                    SizedBox(
                      width: double.infinity,
                      height: 50.h,
                      child: OutlinedButton(
                        onPressed: () => provider.shareOnWhatsApp(),
                        style: OutlinedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: const Color(0xFF0C7A43),
                          side: BorderSide(
                            color: const Color(0xFF0C7A43)
                                .withValues(alpha: 0.45),
                            width: 1.3,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14.r),
                          ),
                        ),
                        child: Text(
                          'WhatsApp',
                          style: TextStyle(
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
