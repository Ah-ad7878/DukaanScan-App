import 'package:dukan_scan/Billing/dukaan_license_services.dart';
import 'package:material_ui/material_ui.dart';

Future<void> showDirectLicenseDialog(BuildContext context) async {
  if (!context.mounted) return;

  final controller = TextEditingController();
  final service = DirectLicenseService();
  bool loading = false;
  String? message;

  try {
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (innerContext, setState) {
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
                      : () => Navigator.of(dialogContext).pop(),
                  child: const Text('Close'),
                ),
                ElevatedButton(
                  onPressed: loading
                      ? null
                      : () async {
                          final code = controller.text.trim();
                          if (code.isEmpty) {
                            setState(() => message = 'Code enter karein.');
                            return;
                          }

                          setState(() {
                            loading = true;
                            message = null;
                          });

                          final result = await service.redeemCode(code);
                          if (!innerContext.mounted || !dialogContext.mounted) {
                            return;
                          }

                          setState(() {
                            loading = false;
                            message = result.message;
                          });

                          if (result.ok) {
                            Navigator.of(dialogContext).pop();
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
