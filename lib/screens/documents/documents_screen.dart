import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../database/database_helper.dart';
import '../../models/document.dart';
import '../../services/file_service.dart';
import 'dart:typed_data';
import 'package:pdfx/pdfx.dart';
import '../../core/theme/app_theme.dart';

class DocumentsScreen extends StatefulWidget {
  const DocumentsScreen({super.key});

  @override
  State<DocumentsScreen> createState() => _DocumentsScreenState();
}

class _DocumentsScreenState extends State<DocumentsScreen> {
  final FileService _fileService = FileService();

  List<MedicalDocument> documents = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadDocuments();
  }

  // Load documents from SQLite.
  Future<void> _loadDocuments() async {
    final result = await DatabaseHelper.instance.getDocuments();

    if (!mounted) return;

    setState(() {
      documents = result.map((map) => MedicalDocument.fromMap(map)).toList();
      isLoading = false;
    });
  }

  // Upload a document.
  Future<void> _uploadDocument() async {
    final selectedFile = await _fileService.pickDocument();

    if (selectedFile == null) return;

    final fileBytes = await _fileService.readDocument(selectedFile);

    if (fileBytes.lengthInBytes > 10 * 1024 * 1024) {
      _showMessage('File size must be 10 MB or less.');
      return;
    }

    if (!mounted) return;

    final titleController = TextEditingController(text: selectedFile.name);

    final formKey = GlobalKey<FormState>();

    final title = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Document Details'),
          content: Form(
            key: formKey,
            child: TextFormField(
              controller: titleController,
              decoration: const InputDecoration(
                labelText: 'Document Title',
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter a title.';
                }
                return null;
              },
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                if (formKey.currentState!.validate()) {
                  Navigator.pop(dialogContext, titleController.text.trim());
                }
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );

    titleController.dispose();

    if (title == null || !mounted) return;

    final patient = await DatabaseHelper.instance.getLatestPatient();

    final document = MedicalDocument(
      patientId: patient?['id'] as int?,
      title: title,
      fileName: selectedFile.name,
      fileType: selectedFile.extension ?? 'unknown',
      fileBytes: fileBytes,
      uploadDate: DateTime.now().toIso8601String(),
    );

    await DatabaseHelper.instance.insertDocument(document.toMap());

    await _loadDocuments();

    if (!mounted) return;
    _showMessage('Document uploaded successfully!');
  }

  void _viewDocument(MedicalDocument document) {
    final isPdf = document.fileType.toLowerCase() == 'pdf';

    if (isPdf) {
      showDialog(
        context: context,
        builder: (dialogContext) {
          return Dialog(
            insetPadding: const EdgeInsets.all(20),
            child: SizedBox(
              width: 800,
              height: 700,
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            document.title,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        IconButton(
                          onPressed: () => Navigator.pop(dialogContext),
                          icon: const Icon(Icons.close),
                        ),
                      ],
                    ),
                  ),
                  const Divider(height: 1),
                  Expanded(
                    child: _PdfDocumentViewer(bytes: document.fileBytes),
                  ),
                ],
              ),
            ),
          );
        },
      );
      return;
    }

    // Existing image preview.
    showDialog(
      context: context,
      builder: (dialogContext) {
        return Dialog(
          insetPadding: const EdgeInsets.all(20),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        document.title,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(dialogContext),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxHeight: 450,
                    maxWidth: 500,
                  ),
                  child: InteractiveViewer(
                    child: Image.memory(
                      document.fileBytes,
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) {
                        return const Icon(
                          Icons.broken_image_outlined,
                          size: 80,
                        );
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text('File: ${document.fileName}'),
                Text('Type: ${document.fileType.toUpperCase()}'),
                Text(
                  'Uploaded: ${DateFormat('dd MMM yyyy').format(DateTime.parse(document.uploadDate))}',
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // Delete a document.
  Future<void> _deleteDocument(MedicalDocument document) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Delete Document?'),
          content: Text('Are you sure you want to delete "${document.title}"?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text(
                'Delete',
                style: TextStyle(color: AppTheme.alertText),
              ),
            ),
          ],
        );
      },
    );

    if (confirmed != true) return;

    await DatabaseHelper.instance.deleteDocument(document.id!);

    await _loadDocuments();

    if (!mounted) return;
    _showMessage('Document deleted successfully.');
  }

  // Display a message.
  void _showMessage(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Document Vault',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : documents.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.folder_open_outlined,
                    size: 75,
                    color: AppTheme.primaryLight,
                  ),
                  SizedBox(height: 16),
                  Text(
                    'No documents uploaded yet.',
                    style: TextStyle(fontSize: 16),
                  ),
                  SizedBox(height: 6),
                  Text(
                    'Upload your medical reports and records.',
                    style: AppTheme.textTheme.bodySmall?.copyWith(
                      color: AppTheme.mutedText,
                    ),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: documents.length,
              itemBuilder: (context, index) {
                final document = documents[index];
                final isPdf = document.fileType.toLowerCase() == 'pdf';

                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    leading: Icon(
                      isPdf ? Icons.picture_as_pdf : Icons.image_outlined,
                      color: isPdf ? AppTheme.alertText : AppTheme.primaryColor,
                      size: 32,
                    ),
                    title: Text(
                      document.title,
                      style: AppTheme.textTheme.titleMedium,
                    ),
                    subtitle: Text(
                      style: AppTheme.textTheme.bodySmall,
                      '${document.fileType.toUpperCase()} • '
                      '${DateFormat('dd MMM yyyy').format(DateTime.parse(document.uploadDate))}',
                    ),
                    onTap: () => _viewDocument(document),
                    trailing: IconButton(
                      icon: const Icon(
                        Icons.delete_outline,
                        color: AppTheme.alertText,
                      ),
                      onPressed: () => _deleteDocument(document),
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _uploadDocument,
        icon: const Icon(Icons.upload_file),
        label: const Text('Upload Document'),
      ),
    );
  }
}

class _PdfDocumentViewer extends StatefulWidget {
  final Uint8List bytes;

  const _PdfDocumentViewer({required this.bytes});

  @override
  State<_PdfDocumentViewer> createState() => _PdfDocumentViewerState();
}

class _PdfDocumentViewerState extends State<_PdfDocumentViewer> {
  late final PdfControllerPinch _pdfController;

  @override
  void initState() {
    super.initState();

    _pdfController = PdfControllerPinch(
      document: PdfDocument.openData(widget.bytes),
    );
  }

  @override
  void dispose() {
    _pdfController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PdfViewPinch(controller: _pdfController);
  }
}
