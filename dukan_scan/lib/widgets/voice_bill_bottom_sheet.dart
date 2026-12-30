import 'package:dukan_scan/providers/voice_bill_provider.dart';
import 'package:dukan_scan/speechBillGenerate/voice_bill_result.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class VoiceBillBottomSheet extends StatelessWidget {
  final List<String> shopProductNames;
  final Function(VoiceBillResult result) onConfirmed;

  const VoiceBillBottomSheet({
    super.key,
    required this.shopProductNames,
    required this.onConfirmed,
  });

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<VoiceBillProvider>();

    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'Bolo aur Bill Banao (AI)',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            provider.isListening
                ? 'Sun raha hoon... Example:\n"2 kilo cheeni aur 1 liter oil Ali ke khate mein daal do"'
                : 'Mic button daba kar bill bolein',
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 16),

          if (provider.spokenText.isNotEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                provider.spokenText,
                style: const TextStyle(fontSize: 15),
              ),
            ),

          if (provider.errorMessage != null) ...[
            const SizedBox(height: 10),
            Text(
              provider.errorMessage!,
              style: const TextStyle(color: Colors.red),
            ),
          ],

          const SizedBox(height: 16),

          if (provider.lastResult != null) ...[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.green.shade50,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.green.shade200),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    provider.lastResult!.action == 'udhaar'
                        ? 'Udhaar Khata: ${provider.lastResult!.customerName ?? "Unknown"}'
                        : 'Cash Bill',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const Divider(),
                  ...provider.lastResult!.items.map(
                    (item) =>
                        Text('• ${item.quantity} ${item.unit} - ${item.name}'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  onConfirmed(provider.lastResult!);
                  Navigator.pop(context);
                },
                child: const Text('Confirm & Add to Bill / Udhaar'),
              ),
            ),
          ],

          const SizedBox(height: 12),

          // Mic Action Button
          if (provider.isProcessing)
            const CircularProgressIndicator()
          else
            FloatingActionButton.large(
              backgroundColor: provider.isListening ? Colors.red : Colors.green,
              onPressed: () {
                if (provider.isListening) {
                  provider.stopAndParse(knownProductNames: shopProductNames);
                } else {
                  provider.startListening();
                }
              },
              child: Icon(
                provider.isListening ? Icons.stop : Icons.mic,
                color: Colors.white,
              ),
            ),
        ],
      ),
    );
  }
}
