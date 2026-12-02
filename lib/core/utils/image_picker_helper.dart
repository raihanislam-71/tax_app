import 'dart:typed_data';

import 'image_picker_helper_io.dart'
    if (dart.library.js_interop) 'image_picker_helper_web.dart' as impl;

Future<({Uint8List bytes, String name})?> pickImage({bool fromCamera = false}) {
  return impl.pickImageImpl(fromCamera: fromCamera);
}
