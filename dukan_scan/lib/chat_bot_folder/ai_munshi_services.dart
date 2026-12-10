import 'dart:convert';

import 'package:http/http.dart' as http;

class AiMunshiService {
  final String _apiKey;
  String? _cachedWorkingModel;

  static const String _systemPrompt = '''
Tum "DukaanScan" ke tajurbakar Pakistani AI Munshi ho. Tumhara kaam dukaandar ko us ki dukaan ka hisaab bilkul saaf, asaan Roman Urdu mein samjhana hai.

ZAROORI RULES:
1. Kabhi bhi angrezi ke technical alfaaz (JSON, summary, totalBills, lowStockAlerts, pendingUdhaar) ya raw data mat likho.
2. Har raqam ke saath "Rs." aur comma lagao (maslan: Rs. 15,400).
3. Har section ke darmiyan ek khali line chhoro taake parhne mein aasani ho.
4. Jawab bilkul is exact format mein do:

📊 *KUL HISAAB*
• Total Bills: [number] bills bane
• Kul Sale: Rs. [amount]
• Har Bill Ki Ausat (Average): Rs. [amount]

📒 *UDHAAR KHATA REPORT*
• Kul Baqaya Wasooli: Rs. [totalUdhaar]
• Udhaar Wale Gahak: [customerCount] gahak
• Top Baqaya: [Customer 1] (Rs. [amount]), [Customer 2] (Rs. [amount])
(Agar koi udhaar nahi to likho: Alhamdulillah, kisi gahak ke zimme udhaar baqi nahi hai!)

🔥 *SAB SE ZYADA BIKNE WALA MAAL*
• [Item 1] — [qty] adad bike
• [Item 2] — [qty] adad bike

⚠️ *FORAN MANGWANE WALA MAAL (Low Stock)*
• [Item name] (sirf [stock] baqi hain)
(Agar koi item kam nahi to likho: Alhamdulillah, saara stock poora hai!)

💡 *MUNSHI KA MASHWARA*
• [1-2 line ka practical karobari mashwara]

❓ *Aap yeh bhi pooch sakte hain:*
• "[Sawal 1]"
• "[Sawal 2]"
''';

  AiMunshiService({required this._apiKey});

  Future<List<String>> _getAvailableModels() async {
    if (_cachedWorkingModel != null) {
      return [_cachedWorkingModel!];
    }

    try {
      final res = await http
          .get(
            Uri.parse('https://api.groq.com/openai/v1/models'),
            headers: {'Authorization': 'Bearer $_apiKey'},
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
                  !id.contains('tts'),
            )
            .toList();

        if (chatModels.isNotEmpty) {
          chatModels.sort((a, b) {
            int score(String s) {
              if (s.contains('llama-3.1-8b')) return 0;
              if (s.contains('70b') || s.contains('120b')) return 1;
              if (s.contains('qwen') || s.contains('llama')) return 2;
              return 3;
            }

            return score(a).compareTo(score(b));
          });
          return chatModels;
        }
      }
    } catch (_) {}

    return [
      'llama-3.1-8b-instant',
      'openai/gpt-oss-120b',
      'openai/gpt-oss-20b',
      'qwen/qwen3-32b',
    ];
  }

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
              '2. Udhaar Khata Report (kul baqaya aur jin gahakon se wasooli karni hai)\n'
              '3. Top Bikne Wali Cheezein\n'
              '4. Foran Mangwane Wali Cheezein (Low Stock Alert)\n'
              '5. Sale aur wasooli barhane ka 1 practical mashwara';

    final models = await _getAvailableModels();
    String lastError = 'Koi active model nahi mila';

    for (final modelId in models) {
      try {
        final response = await http
            .post(
              Uri.parse('https://api.groq.com/openai/v1/chat/completions'),
              headers: {
                'Content-Type': 'application/json',
                'Authorization': 'Bearer $_apiKey',
              },
              body: jsonEncode({
                'model': modelId,
                'messages': [
                  {'role': 'system', 'content': _systemPrompt},
                  {'role': 'user', 'content': prompt},
                ],
                'temperature': 0.4,
                'max_tokens': 1200,
              }),
            )
            .timeout(const Duration(seconds: 12));

        if (response.statusCode == 200) {
          final data = jsonDecode(response.body) as Map<String, dynamic>;
          final text = data['choices']?[0]?['message']?['content'];
          if (text != null && text.toString().trim().isNotEmpty) {
            _cachedWorkingModel = modelId;

            final cleaned = text
                .toString()
                .replaceAll(RegExp(r'<think>[\s\S]*?</think>'), '')
                .trim();
            return cleaned;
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

    return 'AI Error $lastError';
  }
}
