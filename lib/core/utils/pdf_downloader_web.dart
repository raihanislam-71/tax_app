import 'dart:js_interop';
import 'dart:typed_data';

@JS('URL.createObjectURL')
external String _createObjectUrl(JSObject blob);

@JS('URL.revokeObjectURL')
external void _revokeObjectUrl(String url);

@JS('Blob')
extension type _JsBlob._(JSObject _) implements JSObject {
  external factory _JsBlob(JSArray<JSUint8Array> parts, _BlobOptions options);
}

extension type _BlobOptions._(JSObject _) implements JSObject {
  external factory _BlobOptions({String type});
}

@JS('document')
external _JsDocument get _document;

extension type _JsDocument._(JSObject _) implements JSObject {
  external _JsAnchor createElement(String tag);
  external _JsElement? get body;
}

extension type _JsElement._(JSObject _) implements JSObject {
  external void append(JSObject child);
}

extension type _JsAnchor._(JSObject _) implements JSObject {
  external set href(String value);
  external set download(String value);
  external void click();
  external void remove();
}

Future<String> savePdfToDeviceImpl(Uint8List bytes, String fileName) async {
  final safeName = fileName.endsWith('.pdf') ? fileName : '$fileName.pdf';
  final blob = _JsBlob(
    <JSUint8Array>[bytes.toJS].toJS,
    _BlobOptions(type: 'application/pdf'),
  );
  final url = _createObjectUrl(blob);
  final anchor = _document.createElement('a')
    ..href = url
    ..download = safeName;
  _document.body?.append(anchor);
  anchor.click();
  anchor.remove();
  _revokeObjectUrl(url);
  return safeName;
}
