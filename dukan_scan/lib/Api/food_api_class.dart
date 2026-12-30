import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dukan_scan/Api/Sccan_model_class.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class FoodApiClass {
  static final _globalRef = FirebaseFirestore.instance.collection(
    'global_products',
  );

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

    try {
      final doc = await _globalRef.doc(barcode).get();
      if (doc.exists && doc.data() != null) {
        final d = doc.data()!;
        final name = (d['name'] ?? '').toString().trim();
        if (name.isNotEmpty) {
          debugPrint('=== FOUND IN FIRESTORE CACHE: $name');
          return ScannedProductModel(
            barcode: barcode,
            name: name,
            brand: (d['brand'] ?? '').toString(),
            quantity: (d['quantity'] ?? '').toString(),
            category: (d['category'] ?? 'General').toString(),
          );
        }
      }
    } catch (e) {
      debugPrint('=== FIRESTORE READ ERROR: $e');
    }

    // 2) Fallback to Open Food / Beauty / Products Facts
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
              await saveToGlobalCache(
                barcode: barcode,
                name: model.name,
                brand: model.brand,
                category: model.category,
              );
              return model;
            }
          }
        }
      } catch (e) {
        continue;
      }
    }

    return null;
  }

  /// 2. Jab dukaandaar khud product save kare, to shared cache mein save karein
  static Future<void> saveToGlobalCache({
    required String barcode,
    required String name,
    String brand = '',
    String category = 'General',
  }) async {
    final cleanCode = barcode.trim();
    final cleanName = name.trim();
    if (cleanCode.isEmpty || cleanName.isEmpty) return;

    try {
      await _globalRef.doc(cleanCode).set({
        'barcode': cleanCode,
        'name': cleanName,
        'brand': brand.trim(),
        'category': category.trim(),
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } catch (e) {
      debugPrint('=== FIRESTORE SAVE ERROR: $e');
    }
  }
}
