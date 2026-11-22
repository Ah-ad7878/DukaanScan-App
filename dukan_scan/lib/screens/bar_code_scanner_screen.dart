import 'package:dukan_scan/Api/Sccan_model_class.dart';
import 'package:dukan_scan/providers/scanner_provider.dart';
import 'package:dukan_scan/responsive/screen_responsive.dart';
import 'package:dukan_scan/screens/manual_barcode_sheet.dart';
import 'package:dukan_scan/widgets/Circle_icon_button.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:provider/provider.dart';

class BarcodeScanResult {
  final String barcode;
  final ScannedProductModel? apiProduct;

  BarcodeScanResult({required this.barcode, this.apiProduct});
}

class BarcodeScannerScreen extends StatefulWidget {
  const BarcodeScannerScreen({super.key});

  @override
  State<BarcodeScannerScreen> createState() => _BarcodeScannerScreenState();
}

class _BarcodeScannerScreenState extends State<BarcodeScannerScreen>
    with SingleTickerProviderStateMixin {
  final MobileScannerController _cameraController = MobileScannerController(
    detectionSpeed: DetectionSpeed.noDuplicates,
  );
  late final AnimationController _laserController;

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

  void _confirmAndClose(ScannerProvider provider) {
    if (provider.scannedBarcode == null) return;
    Navigator.pop(
      context,
      BarcodeScanResult(
        barcode: provider.scannedBarcode!,
        apiProduct: provider.apiProduct,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => ScannerProvider(),
      child: Consumer<ScannerProvider>(
        builder: (context, provider, _) {
          final isTablet = ScreenResponsive.isTablet(context);
          final frameSize = ScreenResponsive.getValue(
            context,
            mobile: 245.w,
            tablet: 300.w,
          );

          return Scaffold(
            backgroundColor: const Color(0xFF121D16),
            body: Stack(
              children: [
                Positioned.fill(
                  child: MobileScanner(
                    controller: _cameraController,
                    onDetect: (capture) {
                      final barcodes = capture.barcodes;
                      if (barcodes.isNotEmpty &&
                          barcodes.first.rawValue != null) {
                        provider.OnBarCodeDetected(barcodes.first.rawValue!);
                      }
                    },
                  ),
                ),
                Positioned.fill(
                  child: Container(
                    color: const Color(0xFF121D16).withValues(alpha: 0.72),
                  ),
                ),
                SafeArea(
                  child: Column(
                    children: [
                      Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 20.w,
                          vertical: 14.h,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            circleIconButton(
                              icon: Icons.arrow_back_rounded,
                              iconColor: Colors.white,
                              onTap: () => Navigator.pop(context),
                            ),
                            Text(
                              'Barcode Scan Karein',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: ScreenResponsive.getValue(
                                  context,
                                  mobile: 18.sp,
                                  tablet: 22.sp,
                                ),
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            circleIconButton(
                              icon: provider.isTorchOn
                                  ? Icons.flashlight_on_rounded
                                  : Icons.flashlight_off_rounded,
                              iconColor: const Color(0xFFE5A922),
                              onTap: () async {
                                await _cameraController.toggleTorch();
                                provider.toogleTourch();
                              },
                            ),
                          ],
                        ),
                      ),
                      const Spacer(flex: 2),
                      Container(
                        width: frameSize,
                        height: frameSize,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.05),
                          borderRadius: BorderRadius.circular(20.r),
                          border: Border.all(
                            color: provider.isScanned
                                ? const Color(0xFF10B981)
                                : const Color(0xFFE5A922),
                            width: 3.5.w,
                          ),
                        ),
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            Icon(
                              Icons.qr_code_2_rounded,
                              size: frameSize * 0.55,
                              color: const Color(0xFFF8F4EA)
                                  .withValues(alpha: 0.9),
                            ),
                            if (!provider.isScanned)
                              AnimatedBuilder(
                                animation: _laserController,
                                builder: (_, _) {
                                  final offsetY =
                                      (_laserController.value - 0.5) *
                                      (frameSize * 0.65);
                                  return Transform.translate(
                                    offset: Offset(0, offsetY),
                                    child: Container(
                                      width: frameSize * 0.78,
                                      height: 2.5.h,
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFEF4444),
                                        boxShadow: [
                                          BoxShadow(
                                            color: const Color(0xFFEF4444)
                                                .withValues(alpha: 0.7),
                                            blurRadius: 8,
                                            spreadRadius: 1,
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              ),
                          ],
                        ),
                      ),
                      if (!provider.isScanned) ...[
                        SizedBox(height: 28.h),
                        Text(
                          'Barcode ko frame mein rakhein',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        SizedBox(height: 6.h),
                        Text(
                          'Product ka barcode khud pehchan liya jayega',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.65),
                            fontSize: 13.sp,
                          ),
                        ),
                      ],
                      const Spacer(flex: 3),
                      if (!provider.isScanned)
                        Padding(
                          padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 26.h),
                          child: SizedBox(
                            width: isTablet ? 460.w : double.infinity,
                            height: 52.h,
                            child: OutlinedButton(
                              onPressed: () async {
                                final manualCode =
                                    await ManualBarcodeSheet.show(context);
                                if (manualCode != null) {
                                  await provider.OnBarCodeDetected(manualCode);
                                }
                              },
                              style: OutlinedButton.styleFrom(
                                backgroundColor: Colors.white.withValues(
                                  alpha: 0.08,
                                ),
                                side: BorderSide(
                                  color: Colors.white.withValues(alpha: 0.2),
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14.r),
                                ),
                              ),
                              child: Text(
                                'Barcode number khud likhein',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 15.sp,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                if (provider.isScanned)
                  Align(
                    alignment: Alignment.bottomCenter,
                    child: Container(
                      width: double.infinity,
                      padding: EdgeInsets.fromLTRB(20.w, 12.h, 20.w, 26.h),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8F4EA),
                        borderRadius: BorderRadius.vertical(
                          top: Radius.circular(28.r),
                        ),
                      ),
                      child: Center(
                        heightFactor: 1.0,
                        child: SizedBox(
                          width: isTablet ? 460.w : double.infinity,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 38.w,
                                height: 4.h,
                                decoration: BoxDecoration(
                                  color: const Color(0xFFCBD5E1),
                                  borderRadius: BorderRadius.circular(10.r),
                                ),
                              ),
                              SizedBox(height: 16.h),
                              Row(
                                children: [
                                  Container(
                                    width: 26.w,
                                    height: 26.w,
                                    decoration: const BoxDecoration(
                                      color: Color(0xFF0C7A43),
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(
                                      Icons.check_rounded,
                                      color: Colors.white,
                                      size: 16.sp,
                                    ),
                                  ),
                                  SizedBox(width: 10.w),
                                  Text(
                                    'Barcode mil gaya',
                                    style: TextStyle(
                                      fontSize: 17.sp,
                                      fontWeight: FontWeight.w800,
                                      color: const Color(0xFF1E293B),
                                    ),
                                  ),
                                  if (provider.isFetchingApi) ...[
                                    const Spacer(),
                                    SizedBox(
                                      width: 16.w,
                                      height: 16.w,
                                      child: const CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Color(0xFF0C7A43),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                              SizedBox(height: 14.h),
                              Container(
                                width: double.infinity,
                                padding: EdgeInsets.symmetric(
                                  vertical: 14.h,
                                  horizontal: 16.w,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(14.r),
                                ),
                                child: Column(
                                  children: [
                                    Text(
                                      provider.scannedBarcode!,
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontSize: 20.sp,
                                        fontWeight: FontWeight.w800,
                                        letterSpacing: 1.1,
                                        color: const Color(0xFF0C7A43),
                                      ),
                                    ),
                                    if (provider.apiProduct != null) ...[
                                      SizedBox(height: 4.h),
                                      Text(
                                        provider.apiProduct!.fullName,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 13.sp,
                                          fontWeight: FontWeight.w600,
                                          color: const Color(0xFF475569),
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                              SizedBox(height: 14.h),
                              SizedBox(
                                width: double.infinity,
                                height: 50.h,
                                child: ElevatedButton(
                                  onPressed: () => _confirmAndClose(provider),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFF0C7A43),
                                    foregroundColor: Colors.white,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(14.r),
                                    ),
                                  ),
                                  child: Text(
                                    'Is barcode ko istemal karein',
                                    style: TextStyle(
                                      fontSize: 15.sp,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ),
                              SizedBox(height: 12.h),
                              GestureDetector(
                                onTap: provider.resetScanner,
                                child: Text(
                                  'Dobara scan karein',
                                  style: TextStyle(
                                    fontSize: 14.sp,
                                    fontWeight: FontWeight.w700,
                                    color: const Color(0xFF0C7A43),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}
