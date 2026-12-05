import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';

class FileService {
  // Select a PDF or image.
  Future<PlatformFile?> pickDocument() async {
    return await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png'],
    );
  }

  // Read the selected file as bytes.
  Future<Uint8List> readDocument(PlatformFile file) async {
    return await file.readAsBytes();
  }
}
