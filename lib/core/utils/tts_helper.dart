import 'tts_helper_io.dart'
    if (dart.library.js_interop) 'tts_helper_web.dart' as impl;

void speakText(String text, {void Function()? onEnd}) {
  impl.speakTextImpl(text, onEnd: onEnd);
}

void stopSpeech() {
  impl.stopSpeechImpl();
}
