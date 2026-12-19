import 'package:dukan_scan/Billing/dukan_pro_provider.dart';
import 'package:dukan_scan/Billing/feature_lock.dart';
import 'package:dukan_scan/Billing/paywall.dart';
import 'package:dukan_scan/providers/home_screen_provider.dart';
import 'package:dukan_scan/responsive/screen_responsive.dart';
import 'package:dukan_scan/widgets/home_page_bootom_bar_widget.dart';
import 'package:dukan_scan/widgets/home_screen_uper_widget.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, this.fromSignup = false});

  final bool fromSignup;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _shownSignupPaywall = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!widget.fromSignup || _shownSignupPaywall) return;

    final pro = context.read<DukanProProvider>();
    if (!pro.isLoading && !pro.isPro) {
      _shownSignupPaywall = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          showDukanPaywallSheet(context, strictLock: true);
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isTablet = ScreenResponsive.isTablet(context);
    final provider = context.watch<HomeScreenProvider>();
    final pro = context.watch<DukanProProvider>();
    final bool isPro = pro.isPro;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F4EA),
      extendBody: false,
      body: ProFeatureLock(
        lockedTitle: 'DukaanScan Pro Required',
        lockedSubtitle: 'Billing, udhaar khata, AI Munshi aur cloud backup ke liye activation code ya Pro unlock karein.',
        child: buildCurrentTab(context, isTablet, provider),
      ),
      bottomNavigationBar: IgnorePointer(
        ignoring: !isPro,
        child: Opacity(
          opacity: isPro ? 1.0 : 0.45,
          child: DukaanFloatingNavBar(provider: provider),
        ),
      ),
    );
  }
}
