import 'package:dukan_scan/Api/Sccan_model_class.dart';
import 'package:dukan_scan/Api/food_api_class.dart';
import 'package:material_ui/material_ui.dart';

class ScannerProvider extends ChangeNotifier {
  final FoodApiClass _foodApi = FoodApiClass();

  String? _scannedBarcode;
  ScannedProductModel? _apiProduct;
  bool _isTorch = false;
  bool _isFecthApi = false;

  String? get scannedBarcode => _scannedBarcode;
  ScannedProductModel? get apiProduct => _apiProduct;
  bool get isTorchOn => _isTorch;
  bool get isFetchingApi => _isFecthApi;
  bool get isScanned => _scannedBarcode != null && _scannedBarcode!.isNotEmpty;

  void toogleTourch() {
    _isTorch = !_isTorch;
    notifyListeners();
  }

  Future<void> OnBarCodeDetected(String code) async {
    _scannedBarcode = code.trim();
    _isFecthApi = true;
    notifyListeners();

    _apiProduct = await _foodApi.getProduct(_scannedBarcode!);
    _isFecthApi = false;
    notifyListeners();
  }

  void resetScanner() {
    _scannedBarcode = null;
    _apiProduct = null;
    _isFecthApi = false;
    notifyListeners();
  }
}
