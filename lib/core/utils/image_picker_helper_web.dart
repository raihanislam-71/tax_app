import 'dart:async';
import 'dart:js_interop';
import 'dart:typed_data';

@JS('document')
external _JsDoc get _document;

extension type _JsDoc._(JSObject _) implements JSObject {
  external _JsInput createElement(String tag);
}

extension type _JsInput._(JSObject _) implements JSObject {
  external set type(String value);
  external set accept(String value);
  external set capture(String value);
  external set onchange(JSFunction? fn);
  external _JsFileList? get files;
  external void click();
}

extension type _JsFileList._(JSObject _) implements JSObject {
  external int get length;
  external _JsFile? item(int index);
}

extension type _JsFile._(JSObject _) implements JSObject {
  external String get name;
  external JSPromise<JSArrayBuffer> arrayBuffer();
}

Future<({Uint8List bytes, String name})?> pickImageImpl({bool fromCamera = false}) async {
  final completer = Completer<({Uint8List bytes, String name})?>();
  final input = _document.createElement('input')
    ..type = 'file'
    ..accept = 'image/*';
  if (fromCamera) input.capture = 'environment';

  input.onchange = ((JSAny? _) async {
    try {
      final file = input.files?.item(0);
      if (file == null) {
        if (!completer.isCompleted) completer.complete(null);
        return;
      }
      final buf = await file.arrayBuffer().toDart;
      final bytes = buf.toDart.asUint8List();
      if (!completer.isCompleted) completer.complete((bytes: bytes, name: file.name));
    } catch (_) {
      if (!completer.isCompleted) completer.complete(null);
    }
  }).toJS;

  input.click();
  return completer.future.timeout(const Duration(minutes: 2), onTimeout: () => null);
}
