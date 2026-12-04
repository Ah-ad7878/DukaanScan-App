import 'package:dukan_scan/Classes/udhar_customer.dart';
import 'package:dukan_scan/navigator/navigator_class.dart';
import 'package:dukan_scan/providers/udhaar_provider.dart';
import 'package:dukan_scan/responsive/screen_responsive.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class CustomerListCards extends StatelessWidget {
  final UdhaarCustomer customer;
  final String shopName;

  const CustomerListCards({
    super.key,
    required this.customer,
    required this.shopName,
  });

  static const Color _green = Color(0xFF0C7A43);
  static const Color _gold = Color(0xFFD99B26);

  @override
  Widget build(BuildContext context) {
    final formattedBalance = NumberFormat('#,##0')
        .format(customer.remainingUdhaar);

    return Dismissible(
      key: ValueKey(customer.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: .centerRight,
        padding: EdgeInsets.only(right: 20.w),
        decoration: BoxDecoration(
          color: Colors.red,
          borderRadius: BorderRadius.circular(18.r),
        ),

        child: Icon(
          Icons.delete_outline_rounded,
          color: Colors.white,
          size: ScreenResponsive.getValue(context, mobile: 24.sp, tablet: 28.0),
        ),
      ),

      confirmDismiss: (_) async {
        return await showDialog(
          context: context,
          builder: (ctx) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16.r),
              ),
              title: const Text(
                'Delete Customer?',
                style: TextStyle(fontWeight: .w800),
              ),

              content: Text(
                'Kya aap "${customer.name}" ka khata delete karna chahte hain?',
              ),

              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx, false),
                  child: const Text('Cancel'),
                ),

                ElevatedButton(
                  onPressed: () => Navigator.pop(ctx, true),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFDC2626),
                  ),
                  child: const Text(
                    'delete',
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ],
            );
          },
        );
      },
      onDismissed: (_) {
        context.read<UdhaarProvider>().deleteCustomer(customer.id);
      },
      child: InkWell(
        borderRadius: BorderRadius.circular(18.r),
        onTap: () {
          Navigator.pushNamed(
            context,
            NavigatorClass.customerDetailscreenRouteName,
            arguments: {'customerId': customer.id, 'shopName': shopName},
          );
        },
        child: Container(
          padding: EdgeInsets.symmetric(
            horizontal: ScreenResponsive.getValue(
              context,
              mobile: 16.w,
              tablet: 22.0,
            ),
            vertical: ScreenResponsive.getValue(
              context,
              mobile: 14.h,
              tablet: 18.0,
            ),
          ),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18.r),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      customer.name,
                      style: TextStyle(
                        fontSize: ScreenResponsive.getValue(
                          context,
                          mobile: 15.5.sp,
                          tablet: 19.0,
                        ),
                        fontWeight: FontWeight.w800,
                        color: const Color(0xFF0F172A),
                      ),
                    ),
                    SizedBox(
                      height: ScreenResponsive.getValue(
                        context,
                        mobile: 3.h,
                        tablet: 5.0,
                      ),
                    ),
                    Text(
                      customer.phone,
                      style: TextStyle(
                        fontSize: ScreenResponsive.getValue(
                          context,
                          mobile: 12.5.sp,
                          tablet: 15.0,
                        ),
                        color: const Color(0xFF475569),
                      ),
                    ),
                    SizedBox(
                      height: ScreenResponsive.getValue(
                        context,
                        mobile: 4.h,
                        tablet: 6.0,
                      ),
                    ),
                    RichText(
                      text: TextSpan(
                        text: 'Udhaar Balance: ',
                        style: TextStyle(
                          fontSize: ScreenResponsive.getValue(
                            context,
                            mobile: 12.5.sp,
                            tablet: 15.5,
                          ),
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF334155),
                        ),
                        children: [
                          TextSpan(
                            text: 'Rs. $formattedBalance',
                            style: const TextStyle(
                              color: _gold,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              GestureDetector(
                onTap: () {
                  context.read<UdhaarProvider>().shareReminder(
                    customer: customer,
                    shopName: shopName,
                  );
                },
                child: CircleAvatar(
                  radius: ScreenResponsive.getValue(
                    context,
                    mobile: 19.r,
                    tablet: 23.0,
                  ),
                  backgroundColor: _green,
                  child: Icon(
                    Icons.chat_rounded,
                    color: Colors.white,
                    size: ScreenResponsive.getValue(
                      context,
                      mobile: 19.sp,
                      tablet: 23.0,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
