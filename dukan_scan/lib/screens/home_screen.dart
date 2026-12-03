import 'package:dukan_scan/providers/home_screen_provider.dart';
import 'package:dukan_scan/responsive/screen_responsive.dart';
import 'package:dukan_scan/widgets/home_page_bootom_bar_widget.dart';
import 'package:dukan_scan/widgets/home_screen_uper_widget.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final bool isTablet = ScreenResponsive.isTablet(context);
    final provider = context.watch<HomeScreenProvider>();

    return Scaffold(
      backgroundColor: const Color(0xFFF8F4EA),
      extendBody: false,
      body: buildCurrentTab(context, isTablet, provider),

      bottomNavigationBar: DukaanFloatingNavBar(provider: provider),
    );
  }
}
