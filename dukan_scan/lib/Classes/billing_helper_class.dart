import 'package:dukan_scan/providers/bill_scan_provider.dart';
import 'package:dukan_scan/providers/product_page_provider.dart';
import 'package:dukan_scan/widgets/show_add_product_sheet%20_for_product_page.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

class BillingHelper {
  static void onBarcodeDetect({
    required BuildContext context,
    required BarcodeCapture capture,
    required BillingProvider billingProvider,
    required ProductProvider productProvider,
  }) {
    final barcodes = capture.barcodes;
    if (barcodes.isEmpty || barcodes.first.rawValue == null) return;

    final code = barcodes.first.rawValue!;
    final status = billingProvider.handleScannedBarcode(code, productProvider);

    if (status == 'added') {
      HapticFeedback.mediumImpact();
    } else if (status == 'out_of_stock') {
      showSnack(
        context,
        'Is item ka stock khatam ho chuka hai!',
        isError: true,
      );
    } else if (status == 'not_found') {
      showNotFoundSnack(context, code);
    }
  }

  static void showSnack(
    BuildContext context,
    String msg, {
    bool isError = false,
  }) {
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: isError
            ? const Color(0xFFB91C1C)
            : const Color(0xFF0C7A43),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  static void showNotFoundSnack(BuildContext context, String code) {
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Barcode ($code) dukaan mein mojood nahi'),
        backgroundColor: const Color(0xFF1E293B),
        action: SnackBarAction(
          label: 'Add Karein',
          textColor: const Color(0xFFE5A922),
          onPressed: () {
            AddProductBottomSheet.show(context, initialBarcode: code);
          },
        ),
      ),
    );
  }

  static Future<bool> handleSave({
    required BuildContext context,
    required BillingProvider billingProvider,
    required String billNumber,
  }) async {
    if (billingProvider.cartItems.isEmpty) {
      showSnack(context, 'Pehle koi product scan karein', isError: true);
      return false;
    }

    final savedId = await billingProvider.saveBill(billNumber: billNumber);

    if (savedId != null && context.mounted) {
      showSnack(context, 'Bill save ho gaya aur stock update kar diya gaya!');
      return true;
    }
    return false;
  }
}
