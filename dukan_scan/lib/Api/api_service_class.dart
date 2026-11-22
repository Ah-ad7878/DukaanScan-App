import 'dart:convert';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:http/http.dart' as http;

extension StatusCode on http.Response {
  bool get isScusses => statusCode >= 200 && statusCode < 300;
}

abstract class ApiServiceClass {
  static const String baseUrl = 'https://world.openfoodfacts.org';
  String get apiUrl;

  String get url => '$baseUrl/$apiUrl';

  Future<dynamic> fetch({String endpoint = ''}) async {
    try {
      final String fullUrl = endpoint.isEmpty ? url : '$url/$endpoint';
      final uri = Uri.parse(fullUrl);

      final response = await http.get(
        uri,
        headers: {'User-Agent': 'DukaanScanApp - Android - Version 1.0'},
      );

      if (response.isScusses) {
        return jsonDecode(response.body);
      }
      return null;
    } catch (e) {
      return const Center(child: Text('Data not loaded'));
    }
  }
}
