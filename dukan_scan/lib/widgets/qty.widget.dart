import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

Widget qtyButton({
  required IconData icon,
  required bool isPrimary,
  required VoidCallback onTap,
}) {
  return InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(20.r),
    child: Container(
      width: 34.w,
      height: 34.w,
      decoration: BoxDecoration(
        color: isPrimary ? const Color(0xFF0C7A43) : Colors.white,
        shape: BoxShape.circle,
        border: isPrimary
            ? null
            : Border.all(color: const Color(0xFFCBD5E1), width: 1.2),
      ),
      child: Icon(
        icon,
        size: 18.sp,
        color: isPrimary ? Colors.white : const Color(0xFF475569),
      ),
    ),
  );
}
