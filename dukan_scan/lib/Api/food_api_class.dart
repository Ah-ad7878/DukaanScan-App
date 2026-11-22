import 'package:dukan_scan/Api/Sccan_model_class.dart';
import 'package:dukan_scan/Api/api_service_class.dart';

class FoodApiClass extends ApiServiceClass {
  @override
  String get apiUrl => '/api/v0';

  Future<ScannedProductModel?> getProduct(String barcode) async {
    final data = await fetch(endpoint: 'product/${barcode.trim()}.json');

    if (data != null && data['status'] == 1 && data['product'] != null) {
      final model = ScannedProductModel.fromJson(data, barcode);
      if (model.fullName.isNotEmpty) {
        return model;
      }
    }
    return null;
  }
}
