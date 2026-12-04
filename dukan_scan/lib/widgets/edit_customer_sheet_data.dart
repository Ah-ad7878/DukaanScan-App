import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dukan_scan/Classes/udhar_customer.dart';
import 'package:dukan_scan/responsive/screen_responsive.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

class EditCustomerSheet extends StatefulWidget {
  final UdhaarCustomer customer;
  final String uid;

  const EditCustomerSheet({
    super.key,
    required this.customer,
    required this.uid,
  });

  @override
  State<EditCustomerSheet> createState() => _EditCustomerSheetState();
}

class _EditCustomerSheetState extends State<EditCustomerSheet> {
  late final TextEditingController _nameCtrl;
  late final TextEditingController _phoneCtrl;

  static const Color _green = Color(0xFF0C7A43);

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.customer.name);
    _phoneCtrl = TextEditingController(text: widget.customer.phone);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isTablet = ScreenResponsive.isTablet(context);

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
              'Edit Customer Details',
              style: TextStyle(
                fontSize: isTablet ? 22.0 : 18.sp,
                fontWeight: FontWeight.w800,
                color: _green,
              ),
            ),
            SizedBox(height: 14.h),
            TextField(
              controller: _nameCtrl,
              decoration: InputDecoration(
                labelText: 'Name',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14.r),
                ),
              ),
            ),
            SizedBox(height: 12.h),
            TextField(
              controller: _phoneCtrl,
              keyboardType: TextInputType.phone,
              decoration: InputDecoration(
                labelText: 'Phone Number',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14.r),
                ),
              ),
            ),
            SizedBox(height: 16.h),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: _green,
                  padding: EdgeInsets.symmetric(vertical: 14.h),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30.r),
                  ),
                ),
                onPressed: () async {
                  if (_nameCtrl.text.trim().isEmpty ||
                      _phoneCtrl.text.trim().isEmpty) {
                    return;
                  }
                  await FirebaseFirestore.instance
                      .collection('users')
                      .doc(widget.uid)
                      .collection('customers')
                      .doc(widget.customer.id)
                      .update({
                        'name': _nameCtrl.text.trim(),
                        'phone': _phoneCtrl.text.trim(),
                      });
                  if (context.mounted) Navigator.pop(context);
                },
                child: const Text(
                  'Update Customer',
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
