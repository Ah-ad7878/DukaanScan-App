import 'package:dukan_scan/speechBillGenerate/voice_bill_result.dart';
import 'package:dukan_scan/speechBillGenerate/voice_bill_services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:speech_to_text/speech_to_text.dart';

class VoiceBillProvider extends ChangeNotifier {
  final SpeechToText _speech = SpeechToText();
  final VoiceBillService _service;

  VoiceBillProvider({required String groqApiKey})
    : _service = VoiceBillService(groqApiKey: groqApiKey);

  bool _isInitialized = false;
  bool _isListening = false;
  bool _isProcessing = false;
  String _spokenText = '';
  String? _errorMessage;
  VoiceBillResult? _lastResult;

  bool get isListening => _isListening;
  bool get isProcessing => _isProcessing;
  String get spokenText => _spokenText;
  String? get errorMessage => _errorMessage;
  VoiceBillResult? get lastResult => _lastResult;

  Future<bool> _initSpeech() async {
    if (_isInitialized) return true;
    _isInitialized = await _speech.initialize(
      onError: (error) {
        _errorMessage = 'Mic error: ${error.errorMsg}';
        _isListening = false;
        notifyListeners();
      },
      onStatus: (status) {
        if (status == 'done' || status == 'notListening') {
          _isListening = false;
          notifyListeners();
        }
      },
    );
    return _isInitialized;
  }

  Future<void> startListening({String localeId = 'en_PK'}) async {
    _errorMessage = null;
    _lastResult = null;
    _spokenText = '';

    final ok = await _initSpeech();
    if (!ok) {
      _errorMessage = 'Speech recognition available nahi hai.';
      notifyListeners();
      return;
    }

    _isListening = true;
    notifyListeners();

    await _speech.listen(
      listenOptions: SpeechListenOptions(
        listenMode: ListenMode.dictation,
        partialResults: true,
        localeId: localeId,
      ),
      onResult: (result) {
        _spokenText = result.recognizedWords;
        notifyListeners();
      },
    );
  }

  Future<VoiceBillResult?> stopAndParse({
    List<String> knownProductNames = const [],
  }) async {
    if (_isListening) {
      await _speech.stop();
      _isListening = false;
    }

    if (_spokenText.trim().isEmpty) {
      _errorMessage = 'Kuch sunai nahi diya, dobara bolein.';
      notifyListeners();
      return null;
    }

    _isProcessing = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _lastResult = await _service.parseSpokenText(
        _spokenText,
        knownProductNames: knownProductNames,
      );
      return _lastResult;
    } catch (e) {
      _errorMessage = 'Bill parse karne mein masla aaya: $e';
      return null;
    } finally {
      _isProcessing = false;
      notifyListeners();
    }
  }

  void clear() {
    _spokenText = '';
    _errorMessage = null;
    _lastResult = null;
    notifyListeners();
  }
}
