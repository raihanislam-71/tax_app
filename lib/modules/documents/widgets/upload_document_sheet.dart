import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/utils/app_snackbar.dart';

class PickedUploadFile {
  const PickedUploadFile({
    required this.name,
    required this.sizeBytes,
    this.path,
    this.bytes,
    required this.isImage,
  });

  final String name;
  final int sizeBytes;
  final String? path;
  final Uint8List? bytes;
  final bool isImage;
}

class UploadDocumentSheet extends StatefulWidget {
  const UploadDocumentSheet({super.key, required this.onUploadFile});

  final Future<bool> Function(PickedUploadFile file) onUploadFile;

  @override
  State<UploadDocumentSheet> createState() => _UploadDocumentSheetState();
}

class _UploadDocumentSheetState extends State<UploadDocumentSheet> {
  static const int _maxFileSizeBytes = 25 * 1024 * 1024;

  PickedUploadFile? _selectedFile;
  bool _isUploading = false;

  Future<void> _pickFile({required bool isImage, bool allowAll = false}) async {
    if (_isUploading) return;
    final extensions = allowAll
        ? const ['pdf', 'jpg', 'jpeg', 'png']
        : (isImage ? const ['jpg', 'jpeg', 'png'] : const ['pdf']);

    final file = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: extensions,
    );
    if (file == null) return;
    final fileSize = await file.length() ?? 0;
    if (fileSize > _maxFileSizeBytes) {
      AppSnackbar.showError(
        title: 'File Too Large',
        message: 'Please select a file up to 25 MB.',
      );
      return;
    }

    final fileBytes = file.path == null ? await file.readAsBytes() : null;
    final ext = (file.extension ?? '').toLowerCase();
    final pickedIsImage = ext == 'jpg' || ext == 'jpeg' || ext == 'png';
    if (!mounted) return;
    setState(() {
      _selectedFile = PickedUploadFile(
        name: file.name,
        sizeBytes: fileSize,
        path: file.path,
        bytes: fileBytes,
        isImage: pickedIsImage,
      );
    });
  }

  Future<void> _handleUpload() async {
    if (_isUploading) return;
    if (_selectedFile == null) {
      await _pickFile(isImage: false, allowAll: true);
      if (_selectedFile == null) return;
    }

    setState(() => _isUploading = true);
    final success = await widget.onUploadFile(_selectedFile!);
    if (!mounted) return;
    setState(() => _isUploading = false);
    if (success) Get.back();
  }

  String _formatSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  @override
  Widget build(BuildContext context) {
    final bool photoActive = _selectedFile == null || _selectedFile!.isImage;
    final bool pdfActive = _selectedFile != null && !_selectedFile!.isImage;

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
      decoration: const BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.border,
                borderRadius: BorderRadius.circular(999),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Upload your\nDocument',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  height: 1.15,
                  color: AppColors.ink,
                ),
              ),
              InkWell(
                onTap: _isUploading ? null : () => Get.back(),
                borderRadius: BorderRadius.circular(999),
                child: Container(
                  width: 32,
                  height: 32,
                  decoration: const BoxDecoration(
                    color: Color(0xFFF3F6F9),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.close, size: 16, color: AppColors.ink),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          const Text(
            'PDF, JPG or PNG up to 25 MB.',
            style: TextStyle(fontSize: 12.5, color: AppColors.grey),
          ),
          const SizedBox(height: 18),
          _optionTile(
            icon: Icons.camera_alt_outlined,
            title: 'Choose from photos',
            subtitle: 'Pick a screenshot or saved image',
            isHighlighted: photoActive,
            onTap: () => _pickFile(isImage: true),
          ),
          const SizedBox(height: 10),
          _optionTile(
            icon: Icons.description_outlined,
            title: 'Upload a PDF',
            subtitle: 'From Files, email or your bank app',
            isHighlighted: pdfActive,
            onTap: () => _pickFile(isImage: false),
          ),
          if (_selectedFile != null) ...[
            const SizedBox(height: 12),
            _selectedFileChip(),
          ],
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              onPressed: _isUploading ? null : _handleUpload,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
              child: _isUploading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColors.white,
                      ),
                    )
                  : const Text(
                      'Upload',
                      style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _optionTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool isHighlighted,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: _isUploading ? null : onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          gradient: isHighlighted
              ? const LinearGradient(
                  colors: [Color(0xFF0A84A8), Color(0xFF19A7C7)],
                )
              : null,
          color: isHighlighted ? null : const Color(0xFFF8FAFB),
          borderRadius: BorderRadius.circular(18),
          border: isHighlighted ? null : Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: isHighlighted ? AppColors.primary : AppColors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                color: isHighlighted ? AppColors.white : AppColors.ink,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: isHighlighted ? AppColors.white : AppColors.ink,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 11.5,
                      color: isHighlighted
                          ? const Color(0xFFD6F4FA)
                          : AppColors.grey,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right,
              color: isHighlighted ? AppColors.white : AppColors.grey,
            ),
          ],
        ),
      ),
    );
  }

  Widget _selectedFileChip() {
    final file = _selectedFile!;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFF0F9FC),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFBDE6F2)),
      ),
      child: Row(
        children: [
          Icon(
            file.isImage ? Icons.image_outlined : Icons.picture_as_pdf_outlined,
            size: 18,
            color: AppColors.cyan,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              '${file.name} (${_formatSize(file.sizeBytes)})',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: AppColors.ink,
              ),
            ),
          ),
          InkWell(
            onTap: _isUploading
                ? null
                : () => setState(() => _selectedFile = null),
            child: const Icon(Icons.close, size: 16, color: AppColors.grey),
          ),
        ],
      ),
    );
  }
}
