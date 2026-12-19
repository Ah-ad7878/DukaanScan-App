import 'package:dukan_scan/Billing/direct_license_dialoag.dart';
import 'package:dukan_scan/Billing/dukaan_config.dart';
import 'package:dukan_scan/Billing/dukan_pro_provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

Future<void> showDukanPaywallSheet(
  BuildContext context, {
  bool strictLock = false,
}) {
  if (!context.mounted) return Future.value();

  return showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    isDismissible: !strictLock,
    enableDrag: !strictLock,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => PopScope(
      canPop: !strictLock,
      child: const _DukanPaywallContent(),
    ),
  );
}

class _DukanPaywallContent extends StatelessWidget {
  const _DukanPaywallContent();

  @override
  Widget build(BuildContext context) {
    final pro = context.watch<DukanProProvider>();
    final priceLabel = pro.formattedPrice ?? 'One-Time Unlock';

    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        20,
        20,
        24 + MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'DukaanScan Pro (Lifetime)',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          const Text(
            'Billing, udhaar khata, AI Munshi, aur cloud backup ke liye Pro unlock karein.',
          ),
          const SizedBox(height: 16),
          if (pro.isPro)
            const Chip(label: Text('Pro Active'))
          else
            ElevatedButton(
              onPressed: pro.isLoading
                  ? null
                  : () async {
                      if (DukaanConfig.isDirectApk) {
                        await showDirectLicenseDialog(context);
                        if (!context.mounted) return;
                        if (context.read<DukanProProvider>().isPro) {
                          Navigator.of(context, rootNavigator: true).pop();
                        }
                      } else {
                        await pro.buyLifetimePro();
                      }
                    },
              child: pro.isLoading
                  ? const SizedBox(
                      height: 18,
                      width: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(
                      DukaanConfig.isDirectApk
                          ? 'Enter Activation Code'
                          : 'Unlock Forever • $priceLabel',
                    ),
            ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              if (!DukaanConfig.isDirectApk)
                TextButton(
                  onPressed: pro.isLoading ? null : pro.restorePurchases,
                  child: const Text('Restore Purchase'),
                )
              else
                const SizedBox.shrink(),
              TextButton(
                onPressed: pro.isLoading
                    ? null
                    : () async {
                        final rootNav = Navigator.of(
                          context,
                          rootNavigator: true,
                        );
                        if (rootNav.canPop()) {
                          rootNav.pop();
                        }
                        await FirebaseAuth.instance.signOut();
                      },
                child: const Text('Logout'),
              ),
            ],
          ),
          if (pro.statusMessage != null) ...[
            const SizedBox(height: 8),
            Text(
              pro.statusMessage!,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Theme.of(context).colorScheme.secondary,
                fontSize: 12,
              ),
            ),
          ],
        ],
      ),
    );
  }
}