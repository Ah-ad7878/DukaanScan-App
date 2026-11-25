import 'package:dukan_scan/providers/home_screen_provider.dart';
import 'package:dukan_scan/responsive/screen_responsive.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

Widget buildBottomNavItem(
  BuildContext context, {
  required HomeScreenProvider provider,
  required int index,
  required String label,
  required IconData icon,
}) {
  final bool isActive = provider.navIndexes == index;
  final color = isActive ? const Color(0xFF0C7A43) : const Color(0xFF64748B);

  return InkWell(
    onTap: () => provider.changeNavIndex(index),
    child: Padding(
      padding: EdgeInsets.all(4.w),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            color: color,
            size: ScreenResponsive.getValue(
              context,
              mobile: 24.sp,
              tablet: 28.sp,
            ),
          ),
          SizedBox(height: 3.h),
          Text(
            label,
            style: TextStyle(
              fontSize: ScreenResponsive.getValue(
                context,
                mobile: 11.sp,
                tablet: 14.sp,
              ),
              fontWeight: isActive ? FontWeight.bold : FontWeight.w500,
              color: color,
            ),
          ),
        ],
      ),
    ),
  );
}
