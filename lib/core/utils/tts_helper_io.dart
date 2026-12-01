void speakTextImpl(String text, {void Function()? onEnd}) {
  onEnd?.call();
}

void stopSpeechImpl() {}
