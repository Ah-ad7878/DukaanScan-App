import 'dart:convert';

import 'package:dukan_scan/speechBillGenerate/voice_bill_result.dart';
import 'package:http/http.dart' as http;

class VoiceBillService {
  final String groqApiKey;

  VoiceBillService({required this.groqApiKey});

  Future<VoiceBillResult?> parseSpokenText(
    String spokenText, {
    List<String> knownProductNames = const [],
  }) async {
    final url = Uri.parse('https://api.groq.com/openai/v1/chat/completions');

    final productHint = knownProductNames.isNotEmpty
        ? 'Available shop products (match names closely when possible): ${knownProductNames.take(40).join(", ")}.'
        : '';

    final systemPrompt =
        '''
You are a Pakistani shopkeeper's billing assistant.
Convert spoken Urdu, Roman Urdu, or English text into strict JSON.
$productHint

Rules:
- If the speaker mentions "khata", "udhaar", "udhar", "account", or a person's name to put the bill on credit, set "action" to "udhaar" and extract "customer_name". Otherwise set "action" to "cash_bill" and "customer_name" to null.
- Return ONLY valid JSON in this exact format:
{
  "action": "udhaar" | "cash_bill",
  "customer_name": string | null,
  "items": [
    {
      "name": string,
      "quantity": number,
      "unit": "kg" | "g" | "liter" | "piece" | "pack"
    }
  ]
}
''';

    final response = await http.post(
      url,
      headers: {
        'Authorization': 'Bearer $groqApiKey',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'model': 'llama-3.1-8b-instant',
        'response_format': {'type': 'json_object'},
        'temperature': 0.1,
        'messages': [
          {'role': 'system', 'content': systemPrompt},
          {'role': 'user', 'content': spokenText},
        ],
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final content = data['choices'][0]['message']['content'] as String;
      final parsedJson = jsonDecode(content) as Map<String, dynamic>;
      return VoiceBillResult.fromJson(parsedJson);
    } else {
      throw Exception(
        'Groq API error: ${response.statusCode} - ${response.body}',
      );
    }
  }
}
