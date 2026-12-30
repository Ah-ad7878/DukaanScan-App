import 'dart:convert';

import 'package:dukan_scan/speechBillGenerate/voice_bill_result.dart';
import 'package:http/http.dart' as http;

class VoiceBillService {
  final String groqApiKey;
  String? _cachedWorkingModel;

  VoiceBillService({required this.groqApiKey});

  Future<List<String>> _getAvailableModels() async {
    if (_cachedWorkingModel != null) {
      return [_cachedWorkingModel!];
    }

    try {
      final res = await http
          .get(
            Uri.parse('https://api.groq.com/openai/v1/models'),
            headers: {'Authorization': 'Bearer $groqApiKey'},
          )
          .timeout(const Duration(seconds: 8));

      if (res.statusCode == 200) {
        final data = jsonDecode(res.body) as Map<String, dynamic>;
        final list = (data['data'] as List<dynamic>? ?? []);

        final chatModels = list
            .map((m) => (m['id'] ?? '').toString())
            .where(
              (id) =>
                  id.isNotEmpty &&
                  !id.contains('whisper') &&
                  !id.contains('guard') &&
                  !id.contains('tts') &&
                  !id.contains('orpheus'),
            )
            .toList();

        if (chatModels.isNotEmpty) {
          chatModels.sort((a, b) {
            int score(String s) {
              if (s.contains('gpt-oss-20b')) return 0;
              if (s.contains('qwen')) return 1;
              if (s.contains('gpt-oss-120b')) return 2;
              if (s.contains('llama-3.1-8b')) return 3;
              return 4;
            }

            return score(a).compareTo(score(b));
          });
          return chatModels;
        }
      }
    } catch (_) {}

    return ['openai/gpt-oss-20b', 'qwen/qwen3.8-27b', 'openai/gpt-oss-120b'];
  }

  Future<VoiceBillResult?> parseSpokenText(
    String spokenText, {
    List<String> knownProductNames = const [],
  }) async {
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
- Return ONLY valid JSON in this exact format (no extra text, no markdown):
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

    final models = await _getAvailableModels();
    String lastError = 'Koi active model nahi mila';

    for (final modelId in models) {
      try {
        final response = await http
            .post(
              Uri.parse('https://api.groq.com/openai/v1/chat/completions'),
              headers: {
                'Authorization': 'Bearer $groqApiKey',
                'Content-Type': 'application/json',
              },
              body: jsonEncode({
                'model': modelId,
                'response_format': {'type': 'json_object'},
                'temperature': 0.1,
                'messages': [
                  {'role': 'system', 'content': systemPrompt},
                  {'role': 'user', 'content': spokenText},
                ],
              }),
            )
            .timeout(const Duration(seconds: 12));

        if (response.statusCode == 200) {
          final data = jsonDecode(response.body) as Map<String, dynamic>;
          final content = data['choices']?[0]?['message']?['content'];

          if (content != null && content.toString().trim().isNotEmpty) {
            _cachedWorkingModel = modelId;

            final cleaned = content
                .toString()
                .replaceAll(RegExp(r'<think>[\s\S]*?</think>'), '')
                .replaceAll(RegExp(r'```json|```'), '')
                .trim();

            final parsedJson = jsonDecode(cleaned) as Map<String, dynamic>;
            return VoiceBillResult.fromJson(parsedJson);
          }
        } else {
          final err = jsonDecode(response.body);
          lastError =
              '(${response.statusCode}): ${err['error']?['message'] ?? modelId}';
          continue;
        }
      } catch (e) {
        lastError = e.toString();
        continue;
      }
    }

    throw Exception('Groq API error: $lastError');
  }
}
