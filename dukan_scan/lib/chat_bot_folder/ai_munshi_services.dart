import 'dart:convert';

import 'package:http/http.dart' as http;

class AiMunshiService {
  final String _apiKey;

  static const String _systemPrompt =
      'Tum DukaanScan ke AI Munshi ho jo Pakistani retail aur kiryana '
      'dukaandaron ki madad karte ho. Jawab hamesha seedhi, asaan Roman Urdu '
      'mein 4-5 bullet points ke sath do. Sirf diye gaye shop data ki bunyad par '
      'baat karo, apne paas se numbers mat banao.';

  AiMunshiService({required String apiKey}) : _apiKey = apiKey;

  Future<String> generateReport({
    required String periodLabel,
    required Map<String, dynamic> shopSummary,
    String? customQuestion,
  }) async {
    final prompt = customQuestion != null && customQuestion.trim().isNotEmpty
        ? 'Shop Data ($periodLabel): ${jsonEncode(shopSummary)}\n\n'
              'Dukaandar ka sawal: $customQuestion'
        : 'Shop Data ($periodLabel): ${jsonEncode(shopSummary)}\n\n'
              'Is data ki bunyad par ek mukhtasar report likho:\n'
              '1. Kul Sale aur Bills ka khulasa\n'
              '2. Top Bikne Wali Cheezein\n'
              '3. Foran Mangwane Wali Cheezein (Low Stock Alert)\n'
              '4. Sale barhane ka 1 practical mashwara';

    try {
      final response = await http
          .post(
            Uri.parse('https://api.groq.com/openai/v1/chat/completions'),
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $_apiKey',
            },
            body: jsonEncode({
              'model': 'llama-3.3-70b-versatile',
              'messages': [
                {'role': 'system', 'content': _systemPrompt},
                {'role': 'user', 'content': prompt},
              ],
              'temperature': 0.4,
              'max_tokens': 450,
            }),
          )
          .timeout(const Duration(seconds: 12));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        final text = data['choices']?[0]?['message']?['content'];
        if (text != null && text.toString().trim().isNotEmpty) {
          return text.toString().trim();
        }
      }

      final err = jsonDecode(response.body);
      return 'AI Error (${response.statusCode}): ${err['error']?['message'] ?? 'Dobara koshish karein'}';
    } catch (e) {
      return 'Internet connection slow hai, dobara refresh karein.';
    }
  }
}
