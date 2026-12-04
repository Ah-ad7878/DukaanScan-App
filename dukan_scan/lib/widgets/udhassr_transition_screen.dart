import 'package:dukan_scan/Classes/udhar_customer.dart';
import 'package:dukan_scan/providers/udhaar_provider.dart';
import 'package:dukan_scan/responsive/screen_responsive.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class UdhaarTransactionSheet extends StatefulWidget {
  final UdhaarCustomer customer;
  final bool isReceivePayment;
  final String shopName;

  const UdhaarTransactionSheet({
    super.key,
    required this.customer,
    required this.isReceivePayment,
    required this.shopName,
  });

  @override
  State<UdhaarTransactionSheet> createState() => _UdhaarTransactionSheetState();
}

class _UdhaarTransactionSheetState extends State<UdhaarTransactionSheet> {
  final _amountCtrl = TextEditingController();
  final _noteCtrl = TextEditingController();
  bool _sendWhatsApp = true;

  static const Color _green = Color(0xFF0C7A43);
  static const Color _gold = Color(0xFFD99B26);

  @override
  void dispose() {
    _amountCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isTablet = ScreenResponsive.isTablet(context);
    final accent = widget.isReceivePayment ? _green : _gold;

    return Center(
      heightFactor: 1.0,
      child: Container(
        width: isTablet ? 520.0 : double.infinity,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
        ),
        padding: EdgeInsets.fromLTRB(
          20.w,
          16.h,
          20.w,
          MediaQuery.of(context).viewInsets.bottom + 24.h,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              widget.isReceivePayment ? 'Receive Payment' : 'Add Udhaar',
              style: TextStyle(
                fontSize: isTablet ? 22.0 : 18.sp,
                fontWeight: FontWeight.w800,
                color: accent,
              ),
            ),
            SizedBox(height: 14.h),
            TextField(
              controller: _amountCtrl,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                hintText: 'Enter Amount (Rs)',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14.r),
                ),
              ),
            ),
            SizedBox(height: 10.h),
            TextField(
              controller: _noteCtrl,
              decoration: InputDecoration(
                hintText: 'Note (Optional)',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14.r),
                ),
              ),
            ),
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              value: _sendWhatsApp,
              activeColor: _green,
              title: const Text('Send receipt on WhatsApp'),
              onChanged: (val) => setState(() => _sendWhatsApp = val ?? true),
            ),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: accent,
                  padding: EdgeInsets.symmetric(vertical: 14.h),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30.r),
                  ),
                ),
                onPressed: () async {
                  final amount =
                      double.tryParse(_amountCtrl.text.trim()) ?? 0.0;
                  if (amount <= 0) return;
                  await context.read<UdhaarProvider>().saveEntry(
                    customer: widget.customer,
                    isPaymentWasool: widget.isReceivePayment,
                    amount: amount,
                    note: _noteCtrl.text,
                    sendWhatsAppReceipt: _sendWhatsApp,
                    shopName: widget.shopName,
                  );
                  if (context.mounted) Navigator.pop(context);
                },
                child: const Text(
                  'Save',
                  style: TextStyle(
                    color: Colors.white,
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
