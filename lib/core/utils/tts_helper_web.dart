import 'dart:js_interop';

@JS('window.speechSynthesis')
external _SpeechSynthesis? get _speechSynthesis;

@JS('SpeechSynthesisUtterance')
extension type _SpeechSynthesisUtterance._(JSObject _) implements JSObject {
  external factory _SpeechSynthesisUtterance(String text);
  external set rate(double value);
  external set onend(JSFunction? callback);
}

extension type _SpeechSynthesis._(JSObject _) implements JSObject {
  external void cancel();
  external void speak(_SpeechSynthesisUtterance utterance);
}

void speakTextImpl(String text, {void Function()? onEnd}) {
  final synth = _speechSynthesis;
  if (synth == null) return;
  synth.cancel();
  final utterance = _SpeechSynthesisUtterance(text)..rate = 1.0;
  if (onEnd != null) {
    utterance.onend = onEnd.toJS;
  }
  synth.speak(utterance);
}

void stopSpeechImpl() {
  _speechSynthesis?.cancel();
}
