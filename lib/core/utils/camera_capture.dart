import 'dart:typed_data';

import 'camera_capture_io.dart'
    if (dart.library.js_interop) 'camera_capture_web.dart' as impl;

Future<({Uint8List bytes, String name})?> captureCameraPhoto() {
  return impl.captureCameraPhotoImpl();
}
