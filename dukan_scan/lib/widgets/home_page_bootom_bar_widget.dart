import 'package:dukan_scan/Classes/dukan_nav_item.dart';
import 'package:dukan_scan/Classes/nav_bar_layout_metrics.dart';
import 'package:dukan_scan/providers/home_screen_provider.dart';
import 'package:dukan_scan/responsive/screen_responsive.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class DukaanFloatingNavBar extends StatefulWidget {
  final HomeScreenProvider provider;

  const DukaanFloatingNavBar({super.key, required this.provider});

  @override
  State<DukaanFloatingNavBar> createState() => _DukaanFloatingNavBarState();
}

class _DukaanFloatingNavBarState extends State<DukaanFloatingNavBar>
    with SingleTickerProviderStateMixin {
  late AnimationController _stretchController;
  int _fromIndex = 0;
  int _toIndex = 0;

  static const Color _primaryGreen = Color(0xFF0C7A43);
  static const Color _darkGreen = Color(0xFF085830);
  static const Color _inactiveColor = Color(0xFF64748B);

  static final List<DukanNavItem> _items = [
    DukanNavItem(
      label: 'Home',
      outlinedIcon: Icons.home_outlined,
      filledIcon: Icons.home_rounded,
    ),
    DukanNavItem(
      label: 'scan',
      outlinedIcon: Icons.qr_code_scanner_outlined,
      filledIcon: Icons.qr_code_scanner_rounded,
    ),
    DukanNavItem(
      label: 'products',
      outlinedIcon: Icons.shopping_bag_outlined,
      filledIcon: Icons.shopping_bag_rounded,
    ),
    DukanNavItem(
      label: 'Hisaab',
      outlinedIcon: Icons.history_edu_outlined,
      filledIcon: Icons.history_edu_rounded,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _fromIndex = widget.provider.navIndexes;
    _toIndex = widget.provider.navIndexes;
    _stretchController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 420),
    );
  }

  @override
  void didUpdateWidget(covariant DukaanFloatingNavBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    final newIndex = widget.provider.navIndexes;
    if (_toIndex != newIndex) {
      _fromIndex = _toIndex;
      _toIndex = newIndex;
      _stretchController.forward(from: 0.0);
    }
  }

  @override
  void dispose() {
    _stretchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final currentIndex = widget.provider.navIndexes;
    final metrics = NavBarLayoutMetrics.fromContext(
      context,
      itemCount: _items.length,
    );

    final double topOffset = metrics.isTablet ? 9 : 8.h;

    return SafeArea(
      top: false,
      child: SizedBox(
        height: metrics.barHeight + (metrics.isTablet ? 18.0 : 16.h),
        child: Align(
          alignment: Alignment.bottomCenter,
          child: Container(
            width: metrics.barWidth,
            height: metrics.barHeight,
            margin: EdgeInsets.only(bottom: 12.h, top: 4.h),
            padding: EdgeInsets.symmetric(
              horizontal: metrics.horizontalPadding,
            ),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(42.r),
              border: Border.all(color: const Color(0xFFE2E8F0), width: 1.2),
              boxShadow: [
                BoxShadow(
                  color: _primaryGreen.withValues(alpha: 0.12),
                  blurRadius: 24,
                  offset: const Offset(0, 10),
                ),
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: AnimatedBuilder(
              animation: _stretchController,
              builder: (context, _) {
                final double t = Curves.easeInOutCubic.transform(
                  _stretchController.value,
                );
                final pill = metrics.calculateAnimatedPill(
                  fromIndex: _fromIndex,
                  toIndex: _toIndex,
                  t: t,
                );

                return Stack(
                  children: [
                    Positioned(
                      top: topOffset,
                      left: pill.left,
                      child: Container(
                        width: pill.width,
                        height: metrics.pillHeight,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [_primaryGreen, _darkGreen],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(24.r),
                          boxShadow: [
                            BoxShadow(
                              color: _primaryGreen.withValues(alpha: 0.35),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                      ),
                    ),

                    Positioned.fill(
                      child: Row(
                        children: List.generate(_items.length, (index) {
                          final item = _items[index];
                          final bool isSelected = currentIndex == index;

                          return Expanded(
                            child: GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: () =>
                                  widget.provider.changeNavIndex(index),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.start,
                                children: [
                                  SizedBox(height: topOffset),
                                  // Icon box ki height = pillHeight (bilkul center mein)
                                  SizedBox(
                                    height: metrics.pillHeight,
                                    child: Center(
                                      child: AnimatedScale(
                                        scale: isSelected ? 1.08 : 1.0,
                                        duration: const Duration(
                                          milliseconds: 250,
                                        ),
                                        child: Icon(
                                          isSelected
                                              ? item.filledIcon
                                              : item.outlinedIcon,
                                          size: ScreenResponsive.getValue(
                                            context,
                                            mobile: 22.sp,
                                            tablet: 26.sp,
                                          ),
                                          color: isSelected
                                              ? Colors.white
                                              : _inactiveColor,
                                        ),
                                      ),
                                    ),
                                  ),
                                  SizedBox(height: 3.h),

                                  Flexible(
                                    child: Text(
                                      item.label,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: ScreenResponsive.getValue(
                                          context,
                                          mobile: 11.sp,
                                          tablet: 14.sp,
                                        ),
                                        fontWeight: isSelected
                                            ? FontWeight.w800
                                            : FontWeight.w500,
                                        color: isSelected
                                            ? _primaryGreen
                                            : _inactiveColor,
                                        decoration: TextDecoration.none,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
