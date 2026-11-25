import 'package:dukan_scan/providers/ai_report_provider.dart';
import 'package:dukan_scan/responsive/screen_responsive.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

class AiPageRowWiseData extends StatelessWidget {
  final AiReportProvider provider;
  const AiPageRowWiseData({super.key, required this.provider});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            IconButton(
              onPressed: () => Navigator.pop(context),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
              icon: Icon(
                Icons.arrow_back_ios_new_rounded,
                color: Colors.white,
                size: 20.sp,
              ),
            ),
            SizedBox(width: 10.w),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Ai Munshi',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: ScreenResponsive.getValue(
                      context,
                      mobile: 21.sp,
                      tablet: 25.sp,
                    ),
                  ),
                ),
                Text(
                  'Dukaan ka smart hisaab aur mashwara',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.85),
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ],
        ),
        IconButton(
          onPressed: provider.isLoading
              ? null
              : () => provider.fetchReport(days: provider.selectedDays),
          icon: Icon(Icons.refresh_rounded, color: Colors.white, size: 24.sp),
        ),
      ],
    );
  }
}
