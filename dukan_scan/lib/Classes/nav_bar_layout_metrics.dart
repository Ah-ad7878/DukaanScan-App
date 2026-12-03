import 'package:dukan_scan/responsive/screen_responsive.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class NavBarLayoutMetrics {
  final bool isTablet;
  final double barWidth;
  final double barHeight;
  final double horizontalPadding;
  final double innerWidth;
  final double slotWidth;
  final double pillWidth;
  final double pillHeight;
  final double pillTopOffset;
  final double iconSize;
  final double fontSize;

  const NavBarLayoutMetrics._({
    required this.isTablet,
    required this.barWidth,
    required this.barHeight,
    required this.horizontalPadding,
    required this.innerWidth,
    required this.slotWidth,
    required this.pillWidth,
    required this.pillHeight,
    required this.pillTopOffset,
    required this.iconSize,
    required this.fontSize,
  });

  factory NavBarLayoutMetrics.fromContext(
    BuildContext context, {
    required int itemCount,
  }) {
    final isTablet = ScreenResponsive.isTablet(context);
    final screenWidth = MediaQuery.of(context).size.width;

    final double barWidth = isTablet
        ? (screenWidth * 0.68).clamp(480.0, 620.0)
        : screenWidth - 32.w;
    final double barHeight = isTablet ? 96.0 : 82.h;
    final double horizontalPadding = isTablet ? 18.0 : 12.w;
    final double innerWidth = barWidth - (horizontalPadding * 2);
    final double slotWidth = innerWidth / itemCount;
    final double pillWidth = slotWidth * 0.76;
    final double pillHeight = isTablet ? 44.0 : 38.h;
    final double pillTopOffset = isTablet ? 10.0 : 8.h;

    final double iconSize = isTablet ? 24.0 : 22.sp;
    final double fontSize = isTablet ? 13.0 : 11.sp;

    return NavBarLayoutMetrics._(
      isTablet: isTablet,
      barWidth: barWidth,
      barHeight: barHeight,
      horizontalPadding: horizontalPadding,
      innerWidth: innerWidth,
      slotWidth: slotWidth,
      pillWidth: pillWidth,
      pillHeight: pillHeight,
      pillTopOffset: pillTopOffset,
      iconSize: iconSize,
      fontSize: fontSize,
    );
  }

  ({double left, double width}) calculateAnimatedPill({
    required int fromIndex,
    required int toIndex,
    required double t,
  }) {
    final double startLeft =
        (fromIndex * slotWidth) + (slotWidth - pillWidth) / 2;
    final double endLeft = (toIndex * slotWidth) + (slotWidth - pillWidth) / 2;

    final double stretchFactor = 1.0 + (0.45 * (1.0 - (2 * t - 1).abs()));
    final double currentWidth = pillWidth * stretchFactor;

    final double centerStart = startLeft + pillWidth / 2;
    final double centerEnd = endLeft + pillWidth / 2;
    final double currentCenter = centerStart + (centerEnd - centerStart) * t;
    final double currentLeft = (currentCenter - currentWidth / 2).clamp(
      0.0,
      innerWidth - currentWidth,
    );

    return (left: currentLeft, width: currentWidth);
  }
}
