import 'dart:convert';

import 'package:dukan_scan/Api/Sccan_model_class.dart';
import 'package:http/http.dart' as http;

class FoodApiClass {
  static const List _apis = [
    {
      'baseUrl': 'https://world.openfoodfacts.org/api/v0/product/',
      'defaultCategory': 'Kiryana',
    },
    {
      'baseUrl': 'https://world.openbeautyfacts.org/api/v0/product/',
      'defaultCategory': 'Beauty / Care',
    },
    {
      'baseUrl': 'https://world.openproductsfacts.org/api/v0/product/',
      'defaultCategory': 'General',
    },
  ];

  Future<ScannedProductModel?> getProduct(String rawBarcode) async {
    final barcode = rawBarcode.trim();
    if (barcode.isEmpty) return null;

    for (final api in _apis) {
      try {
        final url = Uri.parse('${api['baseUrl']}$barcode.json');
        final response = await http
            .get(url, headers: {'User-Agent': 'DukaanScan/1.0 (Flutter App)'})
            .timeout(const Duration(seconds: 5));

        if (response.statusCode == 200) {
          final data = jsonDecode(response.body) as Map<String, dynamic>;

          if (data['status'] == 1 && data['product'] != null) {
            final model = ScannedProductModel.fromJson(
              data,
              barcode,
              category: api['defaultCategory']!,
            );

            if (model.name.isNotEmpty) {
              return model;
            }
          }
        }
      } catch (_) {
        continue;
      }
    }

    return null;
  }
}
