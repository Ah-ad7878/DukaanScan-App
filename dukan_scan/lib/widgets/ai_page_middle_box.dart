import 'package:dukan_scan/providers/ai_report_provider.dart';
import 'package:dukan_scan/responsive/screen_responsive.dart';
import 'package:dukan_scan/widgets/ai_data_show_formet.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

class AiPageMiddleBox extends StatelessWidget {
  final AiReportProvider provider;
  const AiPageMiddleBox({super.key, required this.provider});

  @override
  Widget build(BuildContext context) {
    final isTablet = ScreenResponsive.isTablet(context);

    return Expanded(
      child: Align(
        alignment: Alignment.topCenter,
        child: SizedBox(
          width: isTablet ? 520.w : double.infinity,
          child: Padding(
            padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 10.h),
            child: Container(
              width: double.infinity,
              padding: EdgeInsets.all(18.w),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18.r),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.04),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: provider.isLoading
                  ? Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const CircularProgressIndicator(
                          color: Color(0xFF0C7A43),
                        ),
                        SizedBox(height: 14.h),
                        Text(
                          'AI Munshi pichhle ${provider.selectedDays} din ka hisaab dekh raha hai...',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF64748B),
                          ),
                        ),
                      ],
                    )
                  : SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.analytics_outlined,
                                color: const Color(0xFF0C7A43),
                                size: 20.sp,
                              ),
                              SizedBox(width: 8.w),
                              Text(
                                'Pichhle ${provider.selectedDays} Din Ki Report',
                                style: TextStyle(
                                  fontSize: 15.sp,
                                  fontWeight: FontWeight.w800,
                                  color: const Color(0xFF0C7A43),
                                ),
                              ),
                            ],
                          ),
                          Padding(
                            padding: EdgeInsets.symmetric(vertical: 12.h),
                            child: const Divider(color: Color(0xFFE2E8F0)),
                          ),
                          provider.reportText.isEmpty
                              ? Text(
                                  'Upar se 7, 15, ya 30 din select karke apni report dekhein.',
                                  style: TextStyle(
                                    fontSize: 14.5.sp,
                                    height: 1.55,
                                    color: const Color(0xFF64748B),
                                    fontWeight: FontWeight.w500,
                                  ),
                                )
                              : buildFormattedReport(provider.reportText),
                        ],
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
