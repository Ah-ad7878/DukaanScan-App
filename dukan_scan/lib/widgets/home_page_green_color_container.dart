import 'package:dukan_scan/navigator/navigator_class.dart';
import 'package:dukan_scan/providers/home_screen_provider.dart';
import 'package:dukan_scan/responsive/screen_responsive.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class HomePageGreenColorContainer extends StatelessWidget {
  final HomeScreenProvider provider;
  const HomePageGreenColorContainer({super.key, required this.provider});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(
        ScreenResponsive.getValue(context, mobile: 20.w, tablet: 28.w),
      ),
      decoration: BoxDecoration(
        color: const Color(0xFF0C7A43),
        borderRadius: BorderRadius.circular(22.r),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1E293B).withValues(alpha: 0.1),
            blurRadius: 16,
            spreadRadius: 0,
            offset: const Offset(6, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Aaj kii Sale',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.85),
                  fontWeight: FontWeight.w500,
                  fontSize: ScreenResponsive.getValue(
                    context,
                    mobile: 13.sp,
                    tablet: 17.sp,
                  ),
                ),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  GestureDetector(
                    onTap: () {
                      Navigator.pushNamed(
                        context,
                        NavigatorClass.udhaarKhataScreenRouteName,
                      );
                    },
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: ScreenResponsive.getValue(
                          context,
                          mobile: 10.w,
                          tablet: 14.w,
                        ),
                        vertical: ScreenResponsive.getValue(
                          context,
                          mobile: 6.h,
                          tablet: 8.h,
                        ),
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(20.r),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.35),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.menu_book_rounded,
                            size: ScreenResponsive.getValue(
                              context,
                              mobile: 14.sp,
                              tablet: 18.sp,
                            ),
                            color: Colors.white,
                          ),
                          SizedBox(width: 4.w),
                          Text(
                            'Udhaar',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: ScreenResponsive.getValue(
                                context,
                                mobile: 12.sp,
                                tablet: 15.sp,
                              ),
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(width: 8.w),
                  GestureDetector(
                    onTap: () {
                      Navigator.pushNamed(
                        context,
                        NavigatorClass.aiChatBotPageRouteName,
                      );
                    },
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: ScreenResponsive.getValue(
                          context,
                          mobile: 12.w,
                          tablet: 16.w,
                        ),
                        vertical: ScreenResponsive.getValue(
                          context,
                          mobile: 6.h,
                          tablet: 8.h,
                        ),
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE5A922),
                        borderRadius: BorderRadius.circular(20.r),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.auto_awesome,
                            size: ScreenResponsive.getValue(
                              context,
                              mobile: 14.sp,
                              tablet: 18.sp,
                            ),
                            color: const Color(0xFF1E293B),
                          ),
                          SizedBox(width: 5.w),
                          Text(
                            'AI Munshi',
                            style: TextStyle(
                              color: const Color(0xFF1E293B),
                              fontSize: ScreenResponsive.getValue(
                                context,
                                mobile: 12.sp,
                                tablet: 15.sp,
                              ),
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          SizedBox(height: 6.h),
          Text(
            'Rs ${provider.salseAmount.toStringAsFixed(0)}',
            style: TextStyle(
              color: const Color(0xFFE5A922),
              fontSize: ScreenResponsive.getValue(
                context,
                mobile: 32.sp,
                tablet: 42.sp,
              ),
              fontWeight: FontWeight.w800,
            ),
          ),
          SizedBox(height: 8.h),
          Text(
            '${provider.todayBills} bill · ${provider.salseAmount}',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.9),
              fontSize: ScreenResponsive.getValue(
                context,
                mobile: 13.sp,
                tablet: 16.sp,
              ),
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
