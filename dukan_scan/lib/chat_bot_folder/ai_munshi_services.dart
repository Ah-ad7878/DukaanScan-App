import 'dart:convert';

import 'package:google_generative_ai/google_generative_ai.dart';

class AiMunshiServices {
  final GenerativeModel _model;
  
  AiMunshiServices({required String apiKey})
    : _model = GenerativeModel(
        model: 'gemini-2.5-flash',
        apiKey: apiKey,
        systemInstruction: Content.system(
          'Tum DukaanScan ke AI Munshi ho jo Pakistani retail aur kiryana '
          'dukaandaron ki madad karte ho. Jawab hamesha seedhi, asaan Roman Urdu '
          'mein bullet points ke sath do. Sirf diye gaye shop data ki bunyad par '
          'baat karo, apne paas se numbers mat banao.',
        ),
      );

  Future<String> generateReport({
    required String periodLabel,
    required Map<String, dynamic> shopSummary,
    String? customQuestion,
  }) async {
    final prompt = customQuestion != null && customQuestion.trim().isNotEmpty
        ? 'Shop Data ($periodLabel): ${jsonEncode(shopSummary)}\n\n'
              'Dukaandar ka sawal: $customQuestion'
        : 'Shop Data ($periodLabel): ${jsonEncode(shopSummary)}\n\n'
              'Is data ki bunyad par ek mukhtasar aur faiday-mand report banao '
              'jis mein yeh 4 cheezein hon:\n'
              '1. Kul Sale aur Bills ka khulasa\n'
              '2. Top Bikne Wali Cheezein\n'
              '3. Foran Mangwane Wali Cheezein (Low Stock Alert)\n'
              '4. Sale barhane ke liye 1-2 practical mashwaray';

    final response = await _model.generateContent([Content.text(prompt)]);
    return response.text ??
        'Report tayyar nahi ho saki, dobara koshish karein.';
  }
}
