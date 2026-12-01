import 'dart:typed_data';

import 'pdf_downloader_io.dart'
    if (dart.library.js_interop) 'pdf_downloader_web.dart' as impl;

Future<String> savePdfToDevice(Uint8List bytes, String fileName) {
  return impl.savePdfToDeviceImpl(bytes, fileName);
}
