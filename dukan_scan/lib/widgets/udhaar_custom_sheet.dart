import 'package:dukan_scan/providers/udhaar_provider.dart';
import 'package:dukan_scan/responsive/screen_responsive.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';

class AddCustomerSheet extends StatefulWidget {
  const AddCustomerSheet({super.key});

  @override
  State<AddCustomerSheet> createState() => _AddCustomerSheetState();
}

class _AddCustomerSheetState extends State<AddCustomerSheet> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _amountController = TextEditingController();

  static const Color _green = Color(0xFF0C7A43);
  static const Color _gold = Color(0xFFD99B26);

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<UdhaarProvider>();
    final bool isTablet = ScreenResponsive.isTablet(context);

    return Center(
      heightFactor: 1.0,
      child: Container(
        width: isTablet ? 520.0 : double.infinity,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(26.r)),
        ),
        padding: EdgeInsets.fromLTRB(
          ScreenResponsive.getValue(context, mobile: 20.w, tablet: 28.0),
          ScreenResponsive.getValue(context, mobile: 14.h, tablet: 18.0),
          ScreenResponsive.getValue(context, mobile: 20.w, tablet: 28.0),
          MediaQuery.of(context).viewInsets.bottom +
              ScreenResponsive.getValue(context, mobile: 24.h, tablet: 28.0),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: ScreenResponsive.getValue(
                context,
                mobile: 42.w,
                tablet: 52.0,
              ),
              height: ScreenResponsive.getValue(
                context,
                mobile: 4.h,
                tablet: 5.0,
              ),
              decoration: BoxDecoration(
                color: const Color(0xFFCBD5E1),
                borderRadius: BorderRadius.circular(4.r),
              ),
            ),
            SizedBox(
              height: ScreenResponsive.getValue(
                context,
                mobile: 16.h,
                tablet: 20.0,
              ),
            ),
            Text(
              'Add Customer Details',
              style: TextStyle(
                fontSize: ScreenResponsive.getValue(
                  context,
                  mobile: 19.sp,
                  tablet: 23.0,
                ),
                fontWeight: FontWeight.w800,
                color: _green,
              ),
            ),
            SizedBox(
              height: ScreenResponsive.getValue(
                context,
                mobile: 18.h,
                tablet: 22.0,
              ),
            ),
            TextField(
              controller: _nameController,
              style: TextStyle(
                fontSize: ScreenResponsive.getValue(
                  context,
                  mobile: 14.sp,
                  tablet: 16.0,
                ),
              ),
              decoration: InputDecoration(
                hintText: 'Name',
                contentPadding: EdgeInsets.symmetric(
                  horizontal: ScreenResponsive.getValue(
                    context,
                    mobile: 16.w,
                    tablet: 20.0,
                  ),
                  vertical: ScreenResponsive.getValue(
                    context,
                    mobile: 14.h,
                    tablet: 16.0,
                  ),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14.r),
                  borderSide: const BorderSide(color: _gold, width: 1.5),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14.r),
                  borderSide: const BorderSide(color: _gold, width: 2),
                ),
              ),
            ),
            SizedBox(
              height: ScreenResponsive.getValue(
                context,
                mobile: 12.h,
                tablet: 16.0,
              ),
            ),
            TextField(
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              style: TextStyle(
                fontSize: ScreenResponsive.getValue(
                  context,
                  mobile: 14.sp,
                  tablet: 16.0,
                ),
              ),
              decoration: InputDecoration(
                hintText: 'Phone Number',
                contentPadding: EdgeInsets.symmetric(
                  horizontal: ScreenResponsive.getValue(
                    context,
                    mobile: 16.w,
                    tablet: 20.0,
                  ),
                  vertical: ScreenResponsive.getValue(
                    context,
                    mobile: 14.h,
                    tablet: 16.0,
                  ),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14.r),
                  borderSide: const BorderSide(color: _green, width: 1.5),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14.r),
                  borderSide: const BorderSide(color: _green, width: 2),
                ),
              ),
            ),
            SizedBox(
              height: ScreenResponsive.getValue(
                context,
                mobile: 12.h,
                tablet: 16.0,
              ),
            ),
            TextField(
              controller: _amountController,
              keyboardType: TextInputType.number,
              style: TextStyle(
                fontSize: ScreenResponsive.getValue(
                  context,
                  mobile: 14.sp,
                  tablet: 16.0,
                ),
              ),
              decoration: InputDecoration(
                hintText: 'Udhaar Amount',
                contentPadding: EdgeInsets.symmetric(
                  horizontal: ScreenResponsive.getValue(
                    context,
                    mobile: 16.w,
                    tablet: 20.0,
                  ),
                  vertical: ScreenResponsive.getValue(
                    context,
                    mobile: 14.h,
                    tablet: 16.0,
                  ),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14.r),
                  borderSide: const BorderSide(color: _gold, width: 1.5),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14.r),
                  borderSide: const BorderSide(color: _gold, width: 2),
                ),
              ),
            ),
            SizedBox(
              height: ScreenResponsive.getValue(
                context,
                mobile: 20.h,
                tablet: 24.0,
              ),
            ),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: _green,
                  padding: EdgeInsets.symmetric(
                    vertical: ScreenResponsive.getValue(
                      context,
                      mobile: 15.h,
                      tablet: 18.0,
                    ),
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30.r),
                  ),
                ),
                onPressed: provider.isSaving
                    ? null
                    : () async {
                        final name = _nameController.text.trim();
                        final phone = _phoneController.text.trim();
                        final initialAmount =
                            double.tryParse(_amountController.text.trim()) ??
                            0.0;

                        if (name.isEmpty || phone.isEmpty) return;

                        final customerId = await context
                            .read<UdhaarProvider>()
                            .addnewCustomer(name: name, phone: phone);

                        if (customerId != null &&
                            initialAmount > 0 &&
                            context.mounted) {
                          final createdCustomer = context
                              .read<UdhaarProvider>()
                              .filteredCustomers
                              .where((c) => c.id == customerId)
                              .firstOrNull;

                          if (createdCustomer != null) {
                            await context.read<UdhaarProvider>().saveEntry(
                              customer: createdCustomer,
                              isPaymentWasool: false,
                              amount: initialAmount,
                              note: 'Initial Udhaar',
                              sendWhatsAppReceipt: false,
                            );
                          }
                        }

                        if (context.mounted) Navigator.pop(context);
                      },
                child: Text(
                  provider.isSaving ? 'Saving...' : 'Save Customer',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: ScreenResponsive.getValue(
                      context,
                      mobile: 15.sp,
                      tablet: 18.0,
                    ),
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
