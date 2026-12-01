import 'dart:io';
import 'dart:typed_data';

Future<String> savePdfToDeviceImpl(Uint8List bytes, String fileName) async {
  final safeName = fileName.endsWith('.pdf') ? fileName : '$fileName.pdf';
  final cleanName = safeName.replaceAll(RegExp(r'[^\w.\-]+'), '_');
  final dir = await _resolveDownloadDir();
  final file = File('${dir.path}${Platform.pathSeparator}$cleanName');
  await file.writeAsBytes(bytes, flush: true);
  return file.path;
}

Future<Directory> _resolveDownloadDir() async {
  if (Platform.isAndroid) {
    final androidDownloads = Directory('/storage/emulated/0/Download');
    try {
      if (await androidDownloads.exists()) {
        final probe = File('${androidDownloads.path}/.tax_app_probe');
        await probe.writeAsString('');
        await probe.delete();
        return androidDownloads;
      }
    } catch (_) {
      // Fall back to systemTemp when scoped storage denies direct /Download write.
    }
  } else {
    final home = Platform.environment['USERPROFILE'] ?? Platform.environment['HOME'];
    if (home != null && home.isNotEmpty) {
      final downloads = Directory('$home${Platform.pathSeparator}Downloads');
      if (await downloads.exists()) return downloads;
    }
  }
  return Directory.systemTemp;
}
