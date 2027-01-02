import 'dart:async';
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
  List<String> _lastKnownProducts = const [];
  Timer? _silenceTimer;

  bool get isListening => _isListening;
  bool get isProcessing => _isProcessing;
  String get spokenText => _spokenText;
  String? get errorMessage => _errorMessage;
  VoiceBillResult? get lastResult => _lastResult;

  Future<bool> _initSpeech() async {
    if (_isInitialized) return true;
    _isInitialized = await _speech.initialize(
      onError: (error) {
        _silenceTimer?.cancel();
        _errorMessage = 'Mic error: ${error.errorMsg}';
        _isListening = false;
        notifyListeners();
      },
      onStatus: (status) {
        if (status == 'done' || status == 'notListening') {
          _silenceTimer?.cancel();
          _isListening = false;
          notifyListeners();

          if (_spokenText.trim().isNotEmpty &&
              !_isProcessing &&
              _lastResult == null) {
            stopAndParse(knownProductNames: _lastKnownProducts);
          }
        }
      },
    );
    return _isInitialized;
  }

  Future<void> startListening({
    String localeId = 'en_PK',
    List<String> knownProductNames = const [],
  }) async {
    _silenceTimer?.cancel();
    _errorMessage = null;
    _lastResult = null;
    _spokenText = '';
    _lastKnownProducts = knownProductNames;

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
        listenFor: const Duration(seconds: 60), // 1 minute tak lagatar bol sake
        pauseFor: const Duration(seconds: 8),   // Android mic ko jaldi band hone se rokega
      ),
      onResult: (result) {
        _spokenText = result.recognizedWords;
        notifyListeners();

        // Har naye lafz par purana timer cancel kar ke naya 3.5 sec ka timer lagao
        _silenceTimer?.cancel();
        _silenceTimer = Timer(const Duration(milliseconds: 3500), () {
          if (_isListening &&
              _spokenText.trim().isNotEmpty &&
              !_isProcessing) {
            stopAndParse(knownProductNames: _lastKnownProducts);
          }
        });
      },
    );
  }

  Future<VoiceBillResult?> stopAndParse({
    List<String> knownProductNames = const [],
  }) async {
    _silenceTimer?.cancel();
    if (_isProcessing) return _lastResult;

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
      final products = knownProductNames.isNotEmpty
          ? knownProductNames
          : _lastKnownProducts;

      _lastResult = await _service.parseSpokenText(
        _spokenText,
        knownProductNames: products,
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
    _silenceTimer?.cancel();
    _spokenText = '';
    _errorMessage = null;
    _lastResult = null;
    _lastKnownProducts = const [];
    notifyListeners();
  }

  @override
  void dispose() {
    _silenceTimer?.cancel();
    super.dispose();
  }
}