import 'dart:developer';
import 'dart:io';

import 'package:construction_technect/app/core/utils/imports.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart' show getTemporaryDirectory;

class CommonConstant {
  Future<File> compressImage(File file, {int maxSize = 1048576}) async {
    // If file is already under the max size, return it immediately
    if (file.lengthSync() <= maxSize) {
      log('No compression needed: ${file.lengthSync()} bytes');
      return file;
    }

    log('Compressing file: ${file.lengthSync()} bytes');
    
    // Single pass compression is much faster than iterative loop
    // 80 quality with 1024px dimensions is usually plenty to get well under 1MB
    final File? compressedFile = await _compressFile(file, 80);
    
    if (compressedFile != null) {
      log('Compressed to: ${compressedFile.lengthSync()} bytes');
      return compressedFile;
    }

    return file;
  }

  Future<File?> _compressFile(File file, int quality) async {
    try {
      final Directory tempDir = await getTemporaryDirectory();
      final String targetPath =
          '${tempDir.path}/compressed_${DateTime.now().millisecondsSinceEpoch}.jpg';

      final XFile? compressedFile =
          await FlutterImageCompress.compressAndGetFile(
            file.absolute.path,
            targetPath,
            quality: quality,
            minWidth: 1024, 
            minHeight: 1024,
          );

      if (compressedFile != null) {
        return File(compressedFile.path);
      }
    } catch (e) {
      debugPrint("Compression failed: $e");
    }
    return null;
  }

  Future<XFile?> filePick() async {
    final FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['jpg', 'jpeg', 'png'],
    );
    XFile? file;
    if (result != null) {
      final newFile = await compressImage(File(result.files.first.path ?? ''));
      file = XFile(newFile.path);
    }

    return file;
  }

  Future<XFile?> pickImageFromGallery() async {
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? image = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1920,
        maxHeight: 1080,
        imageQuality: 85,
      );

      if (image != null) {
        // Compress the image
        final compressedFile = await compressImage(File(image.path));
        return XFile(compressedFile.path);
      }
    } catch (e) {
      debugPrint("Error picking image from gallery: $e");
    }
    return null;
  }
}
