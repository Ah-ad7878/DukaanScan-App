import 'dart:async';

import 'package:speech_to_text/speech_to_text.dart' as stt;

class MultiItemVoiceController {
  final stt.SpeechToText _speech = stt.SpeechToText();
  Timer? _silenceTimer;
  String _fullSpokenText = '';
  bool _isListening = false;

  Future<void> startListening({
    required Function(String liveText) onTextUpdate,
    required Function(String finalCompleteText) onSilenceDone,
  }) async {
    final available = await _speech.initialize();
    if (!available) return;

    _fullSpokenText = '';
    _isListening = true;

    _speech.listen(
      localeId: 'ur_PK',
      listenOptions: stt.SpeechListenOptions(
        listenMode: stt.ListenMode.dictation,
        partialResults: true,
        cancelOnError: false,
      ),
      onResult: (result) {
        _fullSpokenText = result.recognizedWords;
        onTextUpdate(_fullSpokenText);

        _silenceTimer?.cancel();
        _silenceTimer = Timer(const Duration(milliseconds: 3500), () {
          if (_isListening && _fullSpokenText.trim().isNotEmpty) {
            stopListening();
            onSilenceDone(_fullSpokenText.trim());
          }
        });
      },
    );
  }

  void stopListening() {
    _silenceTimer?.cancel();
    _isListening = false;
    _speech.stop();
  }
}
