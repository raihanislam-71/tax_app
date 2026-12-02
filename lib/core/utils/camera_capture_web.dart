import 'dart:convert';
import 'dart:js_interop';
import 'dart:typed_data';
import 'dart:ui_web' as ui_web;

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../constants/app_colors.dart';
import 'app_snackbar.dart';

@JS('navigator.mediaDevices')
external _MediaDevices? get _mediaDevices;

extension type _MediaDevices._(JSObject _) implements JSObject {
  external JSPromise<_MediaStream> getUserMedia(_MediaConstraints constraints);
}

extension type _MediaConstraints._(JSObject _) implements JSObject {
  external factory _MediaConstraints({bool video, bool audio});
}

extension type _MediaStream._(JSObject _) implements JSObject {
  external JSArray<_MediaTrack> getTracks();
}

extension type _MediaTrack._(JSObject _) implements JSObject {
  external void stop();
}

@JS('document')
external _Doc get _doc;

extension type _Doc._(JSObject _) implements JSObject {
  external JSObject createElement(String tag);
}

extension type _VideoEl._(JSObject _) implements JSObject {
  external set srcObject(_MediaStream? stream);
  external set autoplay(bool v);
  external set muted(bool v);
  external set playsInline(bool v);
  external _VideoStyle get style;
  external int get videoWidth;
  external int get videoHeight;
}

extension type _VideoStyle._(JSObject _) implements JSObject {
  external set width(String v);
  external set height(String v);
  external set objectFit(String v);
}

extension type _CanvasEl._(JSObject _) implements JSObject {
  external set width(int v);
  external set height(int v);
  external _CanvasCtx getContext(String type);
  external String toDataURL(String type);
}

extension type _CanvasCtx._(JSObject _) implements JSObject {
  external void drawImage(JSObject image, num dx, num dy, num dw, num dh);
}

Future<({Uint8List bytes, String name})?> captureCameraPhotoImpl() async {
  final devices = _mediaDevices;
  if (devices == null) {
    AppSnackbar.showError(title: 'Camera', message: 'Camera is not supported in this browser.');
    return null;
  }

  _MediaStream? stream;
  try {
    stream = await devices.getUserMedia(_MediaConstraints(video: true, audio: false)).toDart;
  } catch (_) {
    AppSnackbar.showError(title: 'Camera', message: 'Camera access denied or no camera found.');
    return null;
  }

  final viewType = 'webcam-view-${DateTime.now().microsecondsSinceEpoch}';
  final video = (_doc.createElement('video') as _VideoEl)
    ..srcObject = stream
    ..autoplay = true
    ..muted = true
    ..playsInline = true;
  video.style
    ..width = '100%'
    ..height = '100%'
    ..objectFit = 'cover';

  ui_web.platformViewRegistry.registerViewFactory(viewType, (int _) => video);

  void stopStream() {
    final tracks = stream?.getTracks().toDart ?? const [];
    for (final t in tracks) {
      t.stop();
    }
  }

  final result = await Get.dialog<({Uint8List bytes, String name})?>(
    Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Take Photo', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: AppColors.ink)),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: SizedBox(width: 280, height: 220, child: HtmlElementView(viewType: viewType)),
            ),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(onPressed: () => Get.back(), child: const Text('Cancel')),
                const SizedBox(width: 8),
                ElevatedButton.icon(
                  onPressed: () {
                    final w = video.videoWidth > 0 ? video.videoWidth : 640;
                    final h = video.videoHeight > 0 ? video.videoHeight : 480;
                    final canvas = (_doc.createElement('canvas') as _CanvasEl)
                      ..width = w
                      ..height = h;
                    canvas.getContext('2d').drawImage(video, 0, 0, w, h);
                    final dataUrl = canvas.toDataURL('image/jpeg');
                    final base64Str = dataUrl.split(',').last;
                    Get.back(result: (bytes: base64Decode(base64Str), name: 'camera_photo.jpg'));
                  },
                  icon: const Icon(Icons.camera_alt, size: 17),
                  label: const Text('Capture'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: AppColors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );

  stopStream();
  return result;
}
