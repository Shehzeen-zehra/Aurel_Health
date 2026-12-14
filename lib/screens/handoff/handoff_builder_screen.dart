import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../database/database_helper.dart';
import '../../models/handoff.dart';

class HandoffBuilderScreen extends StatefulWidget {
  const HandoffBuilderScreen({super.key});

  @override
  State<HandoffBuilderScreen> createState() => _HandoffBuilderScreenState();
}

class _HandoffBuilderScreenState extends State<HandoffBuilderScreen> {
  final _formKey = GlobalKey<FormState>();

  final _titleController = TextEditingController();
  final _summaryController = TextEditingController();
  final _notesController = TextEditingController();

  int? _patientId;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadPatient();
  }

  // Load the latest patient profile.
  Future<void> _loadPatient() async {
    final patient = await DatabaseHelper.instance.getLatestPatient();

    if (!mounted) return;

    setState(() {
      _patientId = patient?['id'] as int?;
      _isLoading = false;
    });
  }

  // Save the handoff in the database.
  Future<void> _saveHandoff() async {
    if (!_formKey.currentState!.validate()) return;

    if (_patientId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please create a patient profile first.')),
      );
      return;
    }

    final handoff = Handoff(
      patientId: _patientId!,
      title: _titleController.text.trim(),
      summary: _summaryController.text.trim(),
      createdDate: DateTime.now().toIso8601String(),
      additionalNotes: _notesController.text.trim(),
    );

    await DatabaseHelper.instance.insertHandoff(handoff.toMap());

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Handoff saved successfully!')),
    );

    _titleController.clear();
    _summaryController.clear();
    _notesController.clear();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _summaryController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Create Medical Handoff')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(AppTheme.screenPadding),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Prepare Patient Handoff',
                      style: AppTheme.textTheme.headlineSmall,
                    ),

                    const SizedBox(height: 8),

                    Text(
                      'Create a medical summary to share '
                      'with another healthcare professional.',
                      style: AppTheme.textTheme.bodyMedium?.copyWith(
                        color: AppTheme.mutedText,
                      ),
                    ),

                    const SizedBox(height: 24),

                    TextFormField(
                      controller: _titleController,
                      decoration: const InputDecoration(
                        labelText: 'Handoff Title',
                        hintText: 'e.g. Patient Transfer Summary',
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Please enter a handoff title';
                        }
                        return null;
                      },
                    ),

                    const SizedBox(height: 18),

                    TextFormField(
                      controller: _summaryController,
                      maxLines: 5,
                      decoration: const InputDecoration(
                        labelText: 'Medical Summary',
                        hintText: 'Enter important patient information...',
                        alignLabelWithHint: true,
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Please enter a medical summary';
                        }
                        return null;
                      },
                    ),

                    const SizedBox(height: 18),

                    TextFormField(
                      controller: _notesController,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        labelText: 'Additional Notes (Optional)',
                        hintText: 'Enter any extra information...',
                        alignLabelWithHint: true,
                        border: OutlineInputBorder(),
                      ),
                    ),

                    const SizedBox(height: 28),

                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: _saveHandoff,
                        icon: const Icon(Icons.save_outlined),
                        label: const Text('Save Handoff'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
