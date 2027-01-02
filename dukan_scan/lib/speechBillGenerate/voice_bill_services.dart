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

  /// Fuzzy helper: Spoken text ko local list se match kar ke best product name nikalta hai
  String _matchClosestProductName(String rawName, List<String> knownProducts) {
    if (knownProducts.isEmpty) return rawName;

    final cleanRaw = rawName.toLowerCase().trim();
    String bestName = rawName;
    double highestScore = 0.0;

    for (final prod in knownProducts) {
      final cleanProd = prod.toLowerCase().trim();
      double score = _calculateSimilarity(cleanRaw, cleanProd);

      // Agar aik word dusre ke andar ho (e.g. "freshener" inside "topic freahner")
      if (score < 0.85 &&
          (cleanProd.contains(cleanRaw) || cleanRaw.contains(cleanProd))) {
        score = 0.85;
      }

      // Word-by-word fuzzy check (spelling mistakes ke liye)
      if (score < 0.65) {
        final rawWords = cleanRaw.split(RegExp(r'\s+'));
        final prodWords = cleanProd.split(RegExp(r'\s+'));
        for (final rw in rawWords) {
          if (rw.length < 3) continue;
          for (final pw in prodWords) {
            if (pw.length < 3) continue;
            final wScore = _calculateSimilarity(rw, pw);
            if (wScore > score) score = wScore;
          }
        }
      }

      if (score > highestScore && score >= 0.60) {
        highestScore = score;
        bestName = prod;
      }
    }

    return bestName;
  }

  double _calculateSimilarity(String s1, String s2) {
    if (s1 == s2) return 1.0;
    if (s1.isEmpty || s2.isEmpty) return 0.0;

    final len1 = s1.length;
    final len2 = s2.length;
    final dp = List.generate(len1 + 1, (_) => List.filled(len2 + 1, 0));

    for (int i = 0; i <= len1; i++) dp[i][0] = i;
    for (int j = 0; j <= len2; j++) dp[0][j] = j;

    for (int i = 1; i <= len1; i++) {
      for (int j = 1; j <= len2; j++) {
        final cost = s1[i - 1] == s2[j - 1] ? 0 : 1;
        dp[i][j] = [
          dp[i - 1][j] + 1,
          dp[i][j - 1] + 1,
          dp[i - 1][j - 1] + cost,
        ].reduce((a, b) => a < b ? a : b);
      }
    }

    final maxLen = len1 > len2 ? len1 : len2;
    return 1.0 - (dp[len1][len2] / maxLen);
  }

  Future<VoiceBillResult?> parseSpokenText(
    String spokenText, {
    List<String> knownProductNames = const [],
  }) async {
    final productHint = knownProductNames.isNotEmpty
        ? 'Available shop products: ${knownProductNames.take(100).join(", ")}.'
        : '';

    final systemPrompt =
        '''
You are a Pakistani shopkeeper's billing assistant.
Convert spoken Urdu, Roman Urdu, or English text into strict JSON.
$productHint

Rules:
- MULTIPLE ITEMS: The speaker may list many products in one sentence separated by pauses, "aur", "and", commas, or spaces (e.g., "2 kilo cheeni 1 doodh 3 topic freshener"). Extract EVERY single product as a separate object in the "items" array. Do not stop after the first item.
- FUZZY PRODUCT MATCHING (VERY IMPORTANT): The speaker may pronounce words slightly differently, make spelling errors, or say only part of the product name (e.g., saying "topic freshener", "topik", or "freshener" for a saved product "topic freahner"). Always check the "Available shop products" list and if any product sounds similar or partially matches, return that EXACT saved name from the list in the "name" field.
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

            if (knownProductNames.isNotEmpty && parsedJson['items'] is List) {
              for (final item in parsedJson['items']) {
                if (item is Map && item['name'] != null) {
                  item['name'] = _matchClosestProductName(
                    item['name'].toString(),
                    knownProductNames,
                  );
                }
              }
            }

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