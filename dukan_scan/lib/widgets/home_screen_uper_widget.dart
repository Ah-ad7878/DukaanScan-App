import 'package:dukan_scan/providers/home_screen_provider.dart';
import 'package:dukan_scan/responsive/screen_responsive.dart';
import 'package:dukan_scan/screens/hisaab_screen.dart';
import 'package:dukan_scan/screens/product_screen.dart';
import 'package:dukan_scan/screens/scan_screen.dart';
import 'package:dukan_scan/widgets/home_data_list.dart';
import 'package:dukan_scan/widgets/home_page_green_color_container.dart';
import 'package:dukan_scan/widgets/home_page_row_wise_box.dart';
import 'package:dukan_scan/widgets/logout_dialog.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

Widget buildCurrentTab(
  BuildContext context,
  bool isTablet,
  HomeScreenProvider provider,
) {
  switch (provider.navIndexes) {
    case 1:
      return const BillingScreen();
    case 2:
      return const ProductScreen();
    case 3:
      return const BillPreviewScreen();
    case 0:
    default:
      return SafeArea(
        child: SingleChildScrollView(
          child: Center(
            child: Container(
              width: isTablet ? 520.w : double.infinity,
              padding: EdgeInsets.symmetric(
                horizontal: ScreenResponsive.getValue(
                  context,
                  mobile: 20.w,
                  tablet: 32.w,
                ),
                vertical: ScreenResponsive.getValue(
                  context,
                  mobile: 16.h,
                  tablet: 24.h,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Aslam O Alikum',
                              style: TextStyle(
                                color: const Color(0xFF64748B),
                                fontSize: ScreenResponsive.getValue(
                                  context,
                                  mobile: 14.sp,
                                  tablet: 18.sp,
                                ),
                              ),
                            ),
                            SizedBox(height: 2.h),
                            Text(
                              provider.shopName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: Colors.black,
                                fontWeight: FontWeight.bold,
                                fontSize: ScreenResponsive.getValue(
                                  context,
                                  mobile: 22.sp,
                                  tablet: 26.sp,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.red.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                        child: IconButton(
                          icon: Icon(
                            Icons.logout_rounded,
                            color: Colors.redAccent,
                            size: ScreenResponsive.getValue(
                              context,
                              mobile: 22.sp,
                              tablet: 26.sp,
                            ),
                          ),
                          tooltip: 'Logout',
                          onPressed: () => showLogoutDialog(context),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 20.h),
                  HomePageGreenColorContainer(provider: provider),
                  SizedBox(height: 16.h),
                  HomePageRowWiseBox(provider: provider),
                  SizedBox(height: 17.h),
                  HomeDataList(provider: provider),
                ],
              ),
            ),
          ),
        ),
      );
  }
}
