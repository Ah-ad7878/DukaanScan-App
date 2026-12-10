import 'package:dukan_scan/screens/add_udhaar_to_udhaar_screen.dart';
import 'package:dukan_scan/screens/ai_chat_page.dart';
import 'package:dukan_scan/screens/customer_detail_screen.dart';
import 'package:dukan_scan/screens/home_screen.dart';
import 'package:dukan_scan/screens/login_screen.dart';
import 'package:dukan_scan/screens/sign_up_screen.dart';
import 'package:dukan_scan/screens/splash_screen.dart';
import 'package:dukan_scan/screens/udhaar_khata_screeb.dart';
import 'package:material_ui/material_ui.dart';

class NavigatorClass {
  static const String splahScreenRouteName = '/';
  static const String signUpScreenRouteName = '/signup';
  static const String loginScreenRouteName = '/login';
  static const String homeScreenRouteName = '/home';
  static const String aiChatBotPageRouteName = '/aiPage';
  static const String udhaarKhataScreenRouteName = '/udhaarKhata';
  static const String customerDetailscreenRouteName = '/customerDetail';
  static const String addBillToUdhaarScreeen = '/addBillToUdhaar';

  static Route<dynamic> onGenerate(RouteSettings setting) {
    if (setting.name == splahScreenRouteName) {
      return MaterialPageRoute(builder: (context) => const SplashScreen());
    } else if (setting.name == homeScreenRouteName) {
      return MaterialPageRoute(builder: (context) => const HomeScreen());
    } else if (setting.name == signUpScreenRouteName) {
      return MaterialPageRoute(builder: (context) => const SignUpScreen());
    } else if (setting.name == loginScreenRouteName) {
      return MaterialPageRoute(builder: (context) => const LoginScreen());
    } else if (setting.name == aiChatBotPageRouteName) {
      return MaterialPageRoute(builder: (context) => const AiChatPage());
    } else if (setting.name == udhaarKhataScreenRouteName) {
      final shopName = setting.arguments as String? ?? 'DukaanScan Store';
      return MaterialPageRoute(
        builder: (context) => UdhaarKhataScreeb(shopName: shopName),
      );
    } else if (setting.name == customerDetailscreenRouteName) {
      final args = setting.arguments as Map<String, dynamic>;
      return MaterialPageRoute(
        builder: (context) => CustomerDetailScreen(
          customerId: args['customerId'] as String,
          shopName: args['shopName'] as String? ?? 'DukaanScan Store',
        ),
      );
    } else if (setting.name == addBillToUdhaarScreeen) {
      final args = setting.arguments as Map<String, dynamic>;
      return MaterialPageRoute(
        builder: (context) => AddBillToUdhaarScreen(
          prefilledItems: args['items'] as String,
          prefilledAmount: args['amount'] as double,
        ),
      );
    } else {
      return MaterialPageRoute(
        builder: (context) =>
            const Scaffold(body: Center(child: Text('Route not found'))),
      );
    }
  }
}
