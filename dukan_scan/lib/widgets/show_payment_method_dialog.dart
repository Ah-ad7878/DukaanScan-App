import 'package:dukan_scan/navigator/navigator_class.dart';
import 'package:dukan_scan/providers/bill_scan_provider.dart';
import 'package:dukan_scan/responsive/screen_responsive.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

Future<void> showPaymentModelDialog({
  required BuildContext context,
  required double totalAmount,
  required String itemSummery,
  required String billNumber,
}) {
  return showDialog(
    context: context,
    barrierDismissible: false,
    builder: (ctx) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Text(
        'ادائیگی کا طریقہ (Payment Mode)',
        textAlign: TextAlign.center,
        style: TextStyle(
          fontWeight: .bold,
          fontSize: ScreenResponsive.getValue(
            context,
            mobile: 18.sp,
            tablet: 23.sp,
          ),
        ),
      ),

      content: Text(
        'کل بل: Rs. ${totalAmount.toStringAsFixed(0)}\nیہ بل نقد ہے یا ادھار؟',
        textAlign: TextAlign.center,
        style: const TextStyle(fontSize: 15),
      ),
      actionsAlignment: .spaceBetween,

      actions: [
        ElevatedButton.icon(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.green.shade700,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          ),
          icon: const Icon(Icons.payments_outlined, color: Colors.white),
          label: const Text(
            'نقد (Cash)',
            style: TextStyle(color: Colors.white),
          ),
          onPressed: () async {
            Navigator.pop(ctx);
            await context.read<BillingProvider>().saveBill(
              billNumber: billNumber,
            );
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('نقد بل محفوظ ہو گیا!')),
              );
            }
          },
        ),

        ElevatedButton.icon(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.orange.shade800,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          ),
          icon: const Icon(Icons.menu_book, color: Colors.white),
          label: const Text(
            'ادھار (Udhaar)',
            style: TextStyle(color: Colors.white),
          ),
          onPressed: () {
            Navigator.pop(ctx);
            Navigator.pushNamed(
              context,
              NavigatorClass.addBillToUdhaarScreeen,
              arguments: {'items': itemSummery, 'amount': totalAmount},
            );
          },
        ),
      ],
    ),
  );
}
