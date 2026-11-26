import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

Widget buildFormattedReport(String rawText) {
  final lines = rawText.split('\n');

  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: lines.map((line) {
      final trimmed = line.trim();
      if (trimmed.isEmpty) {
        return SizedBox(height: 8.h);
      }

      final isHeading =
          trimmed.startsWith('📊') ||
          trimmed.startsWith('🔥') ||
          trimmed.startsWith('⚠️') ||
          trimmed.startsWith('💡') ||
          trimmed.startsWith('❓') ||
          (trimmed.startsWith('*') && trimmed.endsWith('*'));

      final cleanLine = trimmed.replaceAll('*', '').replaceAll('#', '').trim();

      if (isHeading) {
        return Padding(
          padding: EdgeInsets.only(top: 6.h, bottom: 4.h),
          child: SelectableText(
            cleanLine,
            style: TextStyle(
              fontSize: 15.sp,
              fontWeight: FontWeight.w800,
              color: const Color(0xFF0C7A43),
            ),
          ),
        );
      }

      return Padding(
        padding: EdgeInsets.only(bottom: 4.h, left: 4.w),
        child: SelectableText(
          cleanLine,
          style: TextStyle(
            fontSize: 14.sp,
            height: 1.45,
            color: const Color(0xFF1E293B),
            fontWeight: FontWeight.w500,
          ),
        ),
      );
    }).toList(),
  );
}
