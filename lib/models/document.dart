import 'dart:typed_data';

class MedicalDocument {
  final int? id;
  final int? patientId;
  final String title;
  final String fileName;
  final String fileType;
  final Uint8List fileBytes;
  final String uploadDate;

  MedicalDocument({
    this.id,
    this.patientId,
    required this.title,
    required this.fileName,
    required this.fileType,
    required this.fileBytes,
    required this.uploadDate,
  });

  // Convert document into a Map for SQLite.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'patientId': patientId,
      'title': title,
      'fileName': fileName,
      'fileType': fileType,
      'fileBytes': fileBytes,
      'uploadDate': uploadDate,
    };
  }

  // Convert SQLite Map back into a document.
  factory MedicalDocument.fromMap(Map<String, dynamic> map) {
    return MedicalDocument(
      id: map['id'] as int?,
      patientId: map['patientId'] as int?,
      title: map['title'] as String,
      fileName: map['fileName'] as String,
      fileType: map['fileType'] as String,
      fileBytes: map['fileBytes'] as Uint8List,
      uploadDate: map['uploadDate'] as String,
    );
  }
}
