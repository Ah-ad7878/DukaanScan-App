import 'package:dukan_scan/navigator/navigator_class.dart';
import 'package:dukan_scan/providers/bill_scan_provider.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

Future<bool?> showPaymentModeDialog({
  required BuildContext context,
  required String billNumber,
  required double totalAmount,
  required String itemsSummary,
}) {
  return showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (ctx) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: const Text(
        'ادائیگی کا طریقہ',
        textAlign: TextAlign.center,
        style: TextStyle(fontWeight: FontWeight.bold),
      ),
      content: Text(
        'کل بل: Rs. ${totalAmount.toStringAsFixed(0)}\nیہ بل نقد ہے یا ادھار؟',
        textAlign: TextAlign.center,
      ),
      actionsAlignment: MainAxisAlignment.spaceEvenly,
      actions: [
        ElevatedButton.icon(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.green.shade700,
          ),
          icon: const Icon(Icons.payments, color: Colors.white),
          label: const Text(
            'نقد (Cash)',
            style: TextStyle(color: Colors.white),
          ),
          onPressed: () async {
            final billId = await context.read<BillingProvider>().saveBill(
              billNumber: billNumber,
            );

            if (ctx.mounted) {
              Navigator.pop(ctx, billId != null);
            }
          },
        ),
        ElevatedButton.icon(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.orange.shade800,
          ),
          icon: const Icon(Icons.book, color: Colors.white),
          label: const Text(
            'ادھار (Udhaar)',
            style: TextStyle(color: Colors.white),
          ),
          onPressed: () {
            Navigator.pop(ctx, false);
            Navigator.pushNamed(
              context,
              NavigatorClass.addBillToUdhaarScreeen,
              arguments: {'items': itemsSummary, 'amount': totalAmount},
            );
          },
        ),
      ],
    ),
  );
}
