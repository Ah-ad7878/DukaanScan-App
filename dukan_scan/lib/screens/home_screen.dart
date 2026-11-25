import 'package:dukan_scan/providers/home_screen_provider.dart';
import 'package:dukan_scan/responsive/screen_responsive.dart';
import 'package:dukan_scan/widgets/home_page_bootom_bar_widget.dart';
import 'package:dukan_scan/widgets/home_screen_uper_widget.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final bool isTablet = ScreenResponsive.isTablet(context);
    final provider = context.watch<HomeScreenProvider>();

    return Scaffold(
      backgroundColor: const Color(0xFFF8F4EA),
      body: buildCurrentTab(context, isTablet, provider),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: Color(0xFFE2E8F0), width: 1)),
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 8.h),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              buildBottomNavItem(
                context,
                provider: provider,
                index: 0,
                label: 'Home',
                icon: Icons.home_rounded,
              ),
              buildBottomNavItem(
                context,
                provider: provider,
                index: 1,
                label: 'scan',
                icon: Icons.qr_code_scanner_outlined,
              ),
              buildBottomNavItem(
                context,
                provider: provider,
                index: 2,
                label: 'products',
                icon: Icons.shopping_bag_outlined,
              ),
              buildBottomNavItem(
                context,
                provider: provider,
                index: 3,
                label: 'Hisaab',
                icon: Icons.history_edu_rounded,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
