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
  final double iconSize;
  final double fontSize;
  final double borderRadius;

  const NavBarLayoutMetrics._({
    required this.isTablet,
    required this.barWidth,
    required this.barHeight,
    required this.horizontalPadding,
    required this.innerWidth,
    required this.slotWidth,
    required this.pillWidth,
    required this.pillHeight,
    required this.iconSize,
    required this.fontSize,
    required this.borderRadius,
  });

  factory NavBarLayoutMetrics.fromContext(
    BuildContext context, {
    required int itemCount,
  }) {
    final size = MediaQuery.of(context).size;
    final bool isTablet = size.shortestSide >= 600 || size.width >= 600;

    final double barWidth = isTablet
        ? (size.width * 0.65).clamp(500.0, 640.0)
        : size.width - 32.w;
    final double barHeight = isTablet ? 96.0 : 76.h;
    final double horizontalPadding = isTablet ? 20.0 : 12.w;
    final double innerWidth = barWidth - (horizontalPadding * 2) - 2.4;
    final double slotWidth = innerWidth / itemCount;
    final double pillWidth = slotWidth * 0.74;
    final double pillHeight = isTablet ? 44.0 : 38.h;

    final double iconSize = isTablet ? 24.0 : 21.sp;
    final double fontSize = isTablet ? 13.0 : 11.sp;
    final double borderRadius = isTablet ? 48.0 : 42.r;

    return NavBarLayoutMetrics._(
      isTablet: isTablet,
      barWidth: barWidth,
      barHeight: barHeight,
      horizontalPadding: horizontalPadding,
      innerWidth: innerWidth,
      slotWidth: slotWidth,
      pillWidth: pillWidth,
      pillHeight: pillHeight,
      iconSize: iconSize,
      fontSize: fontSize,
      borderRadius: borderRadius,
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
