import 'package:dukan_scan/Billing/dukaan_license_services.dart';
import 'package:material_ui/material_ui.dart';

Future<void> showDirectLicenseDialog(BuildContext context) async {
  final controller = TextEditingController();
  final service = DirectLicenseService();

  try {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        bool loading = false;
        String? message;

        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text('Unlock Direct APK'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Apna activation code enter karein.'),
                  const SizedBox(height: 12),
                  TextField(
                    controller: controller,
                    textCapitalization: TextCapitalization.characters,
                    decoration: const InputDecoration(
                      hintText: 'DUKAAN-XXXX',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  if (message != null) ...[
                    const SizedBox(height: 8),
                    Text(message!, style: const TextStyle(fontSize: 12)),
                  ],
                ],
              ),
              actions: [
                TextButton(
                  onPressed: loading
                      ? null
                      : () => Navigator.pop(dialogContext),
                  child: const Text('Close'),
                ),
                ElevatedButton(
                  onPressed: loading
                      ? null
                      : () async {
                          setState(() {
                            loading = true;
                            message = null;
                          });

                          final result = await service.redeemCode(
                            controller.text,
                          );
                          if (!context.mounted || !dialogContext.mounted) {
                            return;
                          }

                          setState(() {
                            loading = false;
                            message = result.message;
                          });

                          if (result.ok) {
                            Navigator.pop(dialogContext);
                          }
                        },
                  child: loading
                      ? const SizedBox(
                          height: 16,
                          width: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Activate'),
                ),
              ],
            );
          },
        );
      },
    );
  } finally {
    controller.dispose();
  }
}
