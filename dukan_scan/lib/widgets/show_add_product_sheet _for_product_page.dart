// ignore: file_names
import 'package:dukan_scan/Api/food_api_class.dart';
import 'package:dukan_scan/providers/product_page_provider.dart';
import 'package:dukan_scan/responsive/screen_responsive.dart';
import 'package:dukan_scan/screens/bar_code_scanner_screen.dart';
import 'package:dukan_scan/widgets/show_product_sheet_widget.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class AddProductBottomSheet extends StatefulWidget {
  final String? initialBarcode;
  final String? initialName;

  const AddProductBottomSheet({
    super.key,
    this.initialBarcode,
    this.initialName,
  });

  static void show(
    BuildContext context, {
    String? initialBarcode,
    String? initialName,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFFF8F4EA),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      builder: (_) => AddProductBottomSheet(
        initialBarcode: initialBarcode,
        initialName: initialName,
      ),
    );
  }

  @override
  State<AddProductBottomSheet> createState() => _AddProductBottomSheetState();
}

class _AddProductBottomSheetState extends State<AddProductBottomSheet> {
  late final TextEditingController _nameController;
  late final TextEditingController _barcodeController;
  final _priceController = TextEditingController();
  final _stockController = TextEditingController();
  String _selectedCategory = 'Kiryana';

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.initialName ?? '');
    _barcodeController = TextEditingController(
      text: widget.initialBarcode ?? '',
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _barcodeController.dispose();
    _priceController.dispose();
    _stockController.dispose();
    super.dispose();
  }

  Future<void> _saveProduct() async {
    final name = _nameController.text.trim();
    final barcode = _barcodeController.text.trim();
    final price = double.tryParse(_priceController.text) ?? 0;
    final stock = int.tryParse(_stockController.text) ?? 0;

    if (name.isEmpty || price <= 0) return;

    final success = await context.read<ProductProvider>().addProduct(
      name: name,
      barcode: barcode,
      price: price,
      stock: stock,
      category: _selectedCategory,
    );

    if (success) {
      if (barcode.isNotEmpty) {
        await FoodApiClass.saveToGlobalCache(
          barcode: barcode,
          name: name,
          category: _selectedCategory,
        );
      }
      if (mounted) {
        Navigator.pop(context);
      }
    }
  }

  Future<void> _scanBarcodeForField() async {
    final result = await Navigator.push<BarcodeScanResult>(
      context,
      MaterialPageRoute(builder: (_) => const BarcodeScannerScreen()),
    );

    if (result == null || !mounted) return;

    setState(() {
      _barcodeController.text = result.barcode;
      if (_nameController.text.trim().isEmpty && result.apiProduct != null) {
        _nameController.text = result.apiProduct!.fullName;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final bool isTablet = ScreenResponsive.isTablet(context);
    final isSaving = context.watch<ProductProvider>().isLoading;

    return Padding(
      padding: EdgeInsets.only(
        left: 20.w,
        right: 20.w,
        top: 20.h,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24.h,
      ),
      child: Center(
        heightFactor: 1.0,
        child: SizedBox(
          width: isTablet ? 480 : double.infinity,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40.w,
                    height: 4.h,
                    decoration: BoxDecoration(
                      color: const Color(0xFFCBD5E1),
                      borderRadius: BorderRadius.circular(10.r),
                    ),
                  ),
                ),
                SizedBox(height: 16.h),
                Text(
                  'Naya Product Add Karein',
                  style: TextStyle(
                    fontSize: ScreenResponsive.getValue(
                      context,
                      mobile: 20.sp,
                      tablet: 24.sp,
                    ),
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFF1E293B),
                  ),
                ),
                SizedBox(height: 16.h),
                buildField(
                  controller: _nameController,
                  hint: 'Product ka naam (e.g. Surf Excel 1kg)',
                ),
                SizedBox(height: 12.h),
                buildField(
                  controller: _barcodeController,
                  hint: 'Barcode number (e.g. 8964000123456)',
                  keyboardType: TextInputType.number,
                  suffixIcon: IconButton(
                    icon: const Icon(
                      Icons.qr_code_scanner_rounded,
                      color: Color(0xFF0C7A43),
                    ),
                    onPressed: _scanBarcodeForField,
                  ),
                ),
                SizedBox(height: 12.h),
                Row(
                  children: [
                    Expanded(
                      child: buildField(
                        controller: _priceController,
                        hint: 'Price (Rs)',
                        keyboardType: TextInputType.number,
                      ),
                    ),
                    SizedBox(width: 12.w),
                    Expanded(
                      child: buildField(
                        controller: _stockController,
                        hint: 'Stock (Qty)',
                        keyboardType: TextInputType.number,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 14.h),
                Row(
                  children: [
                    Expanded(
                      child: ChoiceChip(
                        label: const Center(child: Text('Kiryana')),
                        selected: _selectedCategory == 'Kiryana',
                        selectedColor: const Color(0xFF0C7A43),
                        backgroundColor: Colors.white,
                        checkmarkColor: Colors.white,
                        padding: EdgeInsets.symmetric(
                          vertical: ScreenResponsive.getValue(
                            context,
                            mobile: 8.h,
                            tablet: 10.h,
                          ),
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12.r),
                          side: BorderSide(
                            color: _selectedCategory == 'Kiryana'
                                ? const Color(0xFF0C7A43)
                                : const Color(0xFFCBD5E1),
                          ),
                        ),
                        labelStyle: TextStyle(
                          color: _selectedCategory == 'Kiryana'
                              ? Colors.white
                              : const Color(0xFF1E293B),
                          fontSize: ScreenResponsive.getValue(
                            context,
                            mobile: 14.sp,
                            tablet: 15.sp,
                          ),
                          fontWeight: FontWeight.w600,
                        ),
                        onSelected: (_) {
                          setState(() => _selectedCategory = 'Kiryana');
                        },
                      ),
                    ),
                    SizedBox(width: 12.w),
                    Expanded(
                      child: ChoiceChip(
                        label: const Center(child: Text('General')),
                        selected: _selectedCategory == 'General',
                        selectedColor: const Color(0xFF0C7A43),
                        backgroundColor: Colors.white,
                        checkmarkColor: Colors.white,
                        padding: EdgeInsets.symmetric(
                          vertical: ScreenResponsive.getValue(
                            context,
                            mobile: 8.h,
                            tablet: 10.h,
                          ),
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12.r),
                          side: BorderSide(
                            color: _selectedCategory == 'General'
                                ? const Color(0xFF0C7A43)
                                : const Color(0xFFCBD5E1),
                          ),
                        ),
                        labelStyle: TextStyle(
                          color: _selectedCategory == 'General'
                              ? Colors.white
                              : const Color(0xFF1E293B),
                          fontSize: ScreenResponsive.getValue(
                            context,
                            mobile: 14.sp,
                            tablet: 15.sp,
                          ),
                          fontWeight: FontWeight.w600,
                        ),
                        onSelected: (_) {
                          setState(() => _selectedCategory = 'General');
                        },
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 20.h),
                SizedBox(
                  width: double.infinity,
                  height: ScreenResponsive.getValue(
                    context,
                    mobile: 50.h,
                    tablet: 56.h,
                  ),
                  child: ElevatedButton(
                    onPressed: isSaving ? null : _saveProduct,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF0C7A43),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14.r),
                      ),
                    ),
                    child: isSaving
                        ? const CircularProgressIndicator(color: Colors.white)
                        : Text(
                            'Product Save Karein',
                            style: TextStyle(
                              fontSize: ScreenResponsive.getValue(
                                context,
                                mobile: 16.sp,
                                tablet: 18.sp,
                              ),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
