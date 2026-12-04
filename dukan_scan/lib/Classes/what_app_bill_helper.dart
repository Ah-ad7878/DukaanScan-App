import 'package:url_launcher/url_launcher.dart';

class WhatsAppBillHelper {
  static String _formatPakistanPhone(String rawPhone) {
    String digits = rawPhone.replaceAll(RegExp(r'\D'), '');
    if (digits.startsWith('0')) {
      digits = '92${digits.substring(1)}';
    } else if (!digits.startsWith('92')) {
      digits = '92$digits';
    }
    return digits;
  }

  static Future<void> sendUdhaarBill({
    required String customerName,
    required String customerPhone,
    required String shopName,
    required String itemsSummary,
    required double currentBill,
    required double remainingUdhaar,
  }) async {
    final formattedPhone = _formatPakistanPhone(customerPhone);

    final message =
        '''
*🧾 $shopName — Digital Udhaar Receipt*
Dear *$customerName*,
Here are your updated account details:

🛒 *Today's Bill:* Rs ${currentBill.toStringAsFixed(0)}
📝 *Items:* $itemsSummary
💰 *Total Remaining Udhaar:* Rs ${remainingUdhaar.toStringAsFixed(0)}

Thank you! (Powered by DukaanScan)''';

    final uri = Uri.parse(
      'https://wa.me/$formattedPhone?text=${Uri.encodeComponent(message)}',
    );

    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }
}
