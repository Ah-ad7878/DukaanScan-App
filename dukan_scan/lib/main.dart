import 'package:dukan_scan/firebase_options.dart';
import 'package:dukan_scan/navigator/navigator_class.dart';
import 'package:dukan_scan/providers/ai_report_provider.dart';
import 'package:dukan_scan/providers/bill_perview_page_provider.dart';
import 'package:dukan_scan/providers/bill_scan_provider.dart';
import 'package:dukan_scan/providers/home_screen_provider.dart';
import 'package:dukan_scan/providers/login_page_provider.dart';
import 'package:dukan_scan/providers/product_page_provider.dart';
import 'package:dukan_scan/providers/scanner_provider.dart';
import 'package:dukan_scan/providers/signup_screen_provider.dart';
import 'package:dukan_scan/providers/splash_screen_provider.dart';
import 'package:dukan_scan/providers/udhaar_provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await ScreenUtil.ensureScreenSize();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (context) => SplashProvider()),
        ChangeNotifierProvider(create: (context) => SignupScreenProvider()),
        ChangeNotifierProvider(create: (context) => LoginPageProvider()),
        ChangeNotifierProvider(create: (context) => HomeScreenProvider()),
        ChangeNotifierProvider(create: (context) => ProductProvider()),
        ChangeNotifierProvider(create: (context) => ScannerProvider()),
        ChangeNotifierProvider(create: (context) => BillingProvider()),
        ChangeNotifierProvider(create: (context) => BillPreviewProvider()),
        ChangeNotifierProvider(
          create: (context) => AiReportProvider(
            apiKey: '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',
          ),
        ),

        ChangeNotifierProvider(create: (context) => UdhaarProvider()),
      ],
      child: const NameBar(),
    ),
  );
}

class NameBar extends StatelessWidget {
  const NameBar({super.key});

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(393, 852),
      splitScreenMode: true,
      minTextAdapt: true,
      useInheritedMediaQuery: true,
      builder: (context, child) {
        return MaterialApp(
          title: 'DukanScan',
          debugShowCheckedModeBanner: false,
          initialRoute: FirebaseAuth.instance.currentUser != null
              ? NavigatorClass.homeScreenRouteName
              : NavigatorClass.splahScreenRouteName,
          onGenerateRoute: NavigatorClass.onGenerate,
        );
      },
    );
  }
}
