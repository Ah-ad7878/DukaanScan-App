import 'package:dukan_scan/providers/product_page_provider.dart';
import 'package:dukan_scan/screens/bar_code_scanner_screen.dart';
import 'package:dukan_scan/widgets/show_add_product_sheet%20_for_product_page.dart';
import 'package:material_ui/material_ui.dart';

class OpenScannerClass {
  static Future<void> openScanner({
    required BuildContext context,
    required ProductProvider provider,
    required TextEditingController searchController,
  }) async {
    final result = await Navigator.push<BarcodeScanResult>(
      context,
      MaterialPageRoute(builder: (_) => const BarcodeScannerScreen()),
    );

    if (result == null || !context.mounted) return;

    final existing = provider.findByBarcode(result.barcode);
    if (existing != null) {
      searchController.text = result.barcode;
      provider.updateSearch(result.barcode);
    } else {
      AddProductBottomSheet.show(
        context,
        initialBarcode: result.barcode,
        initialName: result.apiProduct?.fullName,
      );
    }
  }
}
