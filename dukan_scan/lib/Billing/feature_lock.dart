import 'package:dukan_scan/Billing/dukan_pro_provider.dart';
import 'package:dukan_scan/Billing/paywall.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class ProFeatureLock extends StatelessWidget {
  const ProFeatureLock({
    super.key,
    required this.child,
    this.lockedTitle = 'DukaanScan Pro Required',
    this.lockedSubtitle =
        'Is feature ko use karne ke liye one-time Pro unlock karein.',
  });

  final Widget child;
  final String lockedTitle;
  final String lockedSubtitle;

  @override
  Widget build(BuildContext context) {
    final pro = context.watch<DukanProProvider>();

    if (pro.isPro) return child;

    if (pro.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => showDukanPaywallSheet(context, strictLock: true),
      child: AbsorbPointer(
        absorbing: true,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Opacity(opacity: 0.22, child: child),
            Center(
              child: Card(
                margin: const EdgeInsets.all(24),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.lock, size: 36),
                      const SizedBox(height: 10),
                      Text(
                        lockedTitle,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(lockedSubtitle, textAlign: TextAlign.center),
                      const SizedBox(height: 14),
                      const Chip(label: Text('Tap to Unlock Pro')),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
