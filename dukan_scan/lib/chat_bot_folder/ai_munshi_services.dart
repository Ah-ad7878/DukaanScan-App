import 'dart:convert';

import 'package:http/http.dart' as http;

class AiMunshiService {
  final String _apiKey;

  static const String modelName = 'gemini-3.5-flash-lite';

  static const String _systemPrompt =
      'Tum DukaanScan ke AI Munshi ho. Seedhi, mukhtasar Roman Urdu mein '
      '4-5 bullet points ka jawab do. Sirf diye gaye shop data ki bunyad par baat karo.';

  AiMunshiService({required this._apiKey});

  Future<String> generateReport({
    required String periodLabel,
    required Map<String, dynamic> shopSummary,
    String? customQuestion,
  }) async {
    final prompt = customQuestion != null && customQuestion.trim().isNotEmpty
        ? 'Data ($periodLabel): ${jsonEncode(shopSummary)}\nSawal: $customQuestion'
        : 'Data ($periodLabel): ${jsonEncode(shopSummary)}\n'
              'Mukhtasar report likho: 1) Kul Sale/Bills, 2) Top Items, 3) Low Stock Alert, 4) 1 Mashwara.';

    final body = jsonEncode({
      'systemInstruction': {
        'parts': [
          {'text': _systemPrompt},
        ],
      },
      'contents': [
        {
          'parts': [
            {'text': prompt},
          ],
        },
      ],
      'generationConfig': {'maxOutputTokens': 350, 'temperature': 0.4},
    });

    String lastError = '';

    for (final model in <String>[modelName]) {
      final uri = Uri.parse(
        'https://generativelanguage.googleapis.com/v1beta/models/$model:generateContent?key=$_apiKey',
      );

      try {
        final response = await http
            .post(
              uri,
              headers: {'Content-Type': 'application/json'},
              body: body,
            )
            .timeout(const Duration(seconds: 10));

        if (response.statusCode == 200) {
          final data = jsonDecode(response.body) as Map<String, dynamic>;
          final candidates = data['candidates'] as List<dynamic>?;
          if (candidates != null && candidates.isNotEmpty) {
            final parts = candidates[0]['content']?['parts'] as List<dynamic>?;
            if (parts != null && parts.isNotEmpty) {
              return (parts[0]['text'] ?? '').toString().trim();
            }
          }
        } else {
          final errData = jsonDecode(response.body);
          lastError =
              '($model - ${response.statusCode}): ${errData['error']?['message'] ?? ''}';
          continue;
        }
      } catch (e) {
        lastError = '($model): $e';
        continue;
      }
    }

    return 'Report load nahi ho saki.\nDetails: $lastError';
  }
}
