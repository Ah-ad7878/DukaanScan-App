import 'package:dukan_scan/Classes/billing_helper_class.dart';
import 'package:dukan_scan/providers/bill_scan_provider.dart';
import 'package:dukan_scan/providers/product_page_provider.dart';
import 'package:dukan_scan/responsive/screen_responsive.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:provider/provider.dart';

class ScanPageCameraSection extends StatefulWidget {
  const ScanPageCameraSection({super.key});

  @override
  State<ScanPageCameraSection> createState() => _ScanPageCameraSectionState();
}

class _ScanPageCameraSectionState extends State<ScanPageCameraSection>
    with SingleTickerProviderStateMixin {
  final MobileScannerController _cameraController = MobileScannerController(
    detectionSpeed: DetectionSpeed.normal,
  );

  late AnimationController _laserController;

  @override
  void initState() {
    super.initState();
    _laserController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _laserController.dispose();
    _cameraController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final billingProvider = context.read<BillingProvider>();
    final productProvider = context.read<ProductProvider>();
    return Container(
      width: double.infinity,
      height: ScreenResponsive.getValue(context, mobile: 175.h, tablet: 220.h),
      decoration: BoxDecoration(
        color: const Color(0xFF142119),
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(color: const Color(0xFFE5A922), width: 2.w),
      ),

      child: ClipRRect(
        borderRadius: BorderRadius.circular(16.r),
        child: Stack(
          alignment: .center,
          children: [
            MobileScanner(
              controller: _cameraController,
              onDetect: (capture) => BillingHelper.onBarcodeDetect(
                context: context,
                capture: capture,
                billingProvider: billingProvider,
                productProvider: productProvider,
              ),
            ),
            Container(color: const Color(0xFF142119).withValues(alpha: 0.45)),
            AnimatedBuilder(
              animation: _laserController,
              builder: (context, child) {
                final offsetY = (_laserController.value - 0.5) * 100.h;

                return Transform.translate(
                  offset: Offset(0, offsetY),
                  child: Container(
                    width: double.infinity,
                    height: 2.h,
                    color: const Color(0xFFEF4444),
                  ),
                );
              },
            ),

            Positioned(
              bottom: 12.h,
              child: Text(
                'Barcode ko frame mein rakhein',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.85),
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
