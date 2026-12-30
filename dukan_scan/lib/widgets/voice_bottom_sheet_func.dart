import 'package:dukan_scan/providers/bill_scan_provider.dart';
import 'package:dukan_scan/providers/product_page_provider.dart';
import 'package:dukan_scan/providers/voice_bill_provider.dart';
import 'package:dukan_scan/widgets/show_payment_method_dialog.dart';
import 'package:dukan_scan/widgets/voice_bill_bottom_sheet.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';

void openVoiceBillSheet({
  required BuildContext context,
  required BillingProvider billingProvider,
  required String formattedBillNo,
  required VoidCallback onBillCompleted,
}) {
  final productProvider = context.read<ProductProvider>();
  context.read<VoiceBillProvider>().clear();

  final allProductsList = productProvider.allProducts
      .map((p) => Map<String, dynamic>.from(p as Map))
      .toList();

  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
    ),
    builder: (_) => VoiceBillBottomSheet(
      shopProductNames: allProductsList
          .map((p) => (p['name'] ?? '').toString())
          .toList(),
      onConfirmed: (result) async {
        if (!context.mounted) return;

        if (result.items.isNotEmpty) {
          final summaryResult = billingProvider.addItemsFromVoice(
            result.items,
            allProductsList,
          );

          final addedCount = summaryResult['added']!.length;
          final notFoundList = summaryResult['notFound']!;

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                notFoundList.isEmpty
                    ? '$addedCount item(s) cart mein add ho gaye!'
                    : '$addedCount add hue. Nahi mile: ${notFoundList.join(", ")}',
              ),
              backgroundColor: const Color(0xFF0C7A43),
            ),
          );
        }

        if (result.action == 'udhaar' && billingProvider.cartItems.isNotEmpty) {
          final summary = billingProvider.cartItems
              .map((item) => '${item.name} (x${item.quantity})')
              .join(', ');

          final isCompleted = await showPaymentModeDialog(
            context: context,
            billNumber: formattedBillNo,
            totalAmount: billingProvider.totalAmount,
            itemsSummary: summary,
          );

          if (isCompleted == true) {
            onBillCompleted();
          }
        }
      },
    ),
  );
}
