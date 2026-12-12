import 'package:flutter/material.dart';

import '../../database/database_helper.dart';
import '../../models/investigation.dart';
import '../../core/theme/app_theme.dart';

class InvestigationsScreen extends StatefulWidget {
  const InvestigationsScreen({super.key});

  @override
  State<InvestigationsScreen> createState() => _InvestigationsScreenState();
}

class _InvestigationsScreenState extends State<InvestigationsScreen> {
  List<Investigation> investigations = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadInvestigations();
  }

  Future<void> _loadInvestigations() async {
    final data = await DatabaseHelper.instance.getInvestigations();

    if (!mounted) return;

    setState(() {
      investigations = data.map((item) => Investigation.fromMap(item)).toList();
      isLoading = false;
    });
  }

  // Add or edit an investigation.
  Future<void> _showInvestigationDialog({Investigation? investigation}) async {
    final formKey = GlobalKey<FormState>();

    final titleController = TextEditingController(
      text: investigation?.title ?? '',
    );
    final dateController = TextEditingController(
      text: investigation?.investigationDate ?? '',
    );
    final resultController = TextEditingController(
      text: investigation?.result ?? '',
    );
    final doctorController = TextEditingController(
      text: investigation?.doctorName ?? '',
    );
    final hospitalController = TextEditingController(
      text: investigation?.hospitalName ?? '',
    );
    final notesController = TextEditingController(
      text: investigation?.notes ?? '',
    );

    String selectedType = investigation?.type ?? 'Blood Test';

    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            Future<void> pickDate() async {
              final pickedDate = await showDatePicker(
                context: context,
                initialDate:
                    DateTime.tryParse(dateController.text) ?? DateTime.now(),
                firstDate: DateTime(2000),
                lastDate: DateTime(2100),
              );

              if (pickedDate != null) {
                setDialogState(() {
                  dateController.text =
                      '${pickedDate.year}-'
                      '${pickedDate.month.toString().padLeft(2, '0')}-'
                      '${pickedDate.day.toString().padLeft(2, '0')}';
                });
              }
            }

            return AlertDialog(
              title: Text(
                investigation == null
                    ? 'Add Investigation'
                    : 'Edit Investigation',
              ),
              content: SizedBox(
                width: 400,
                child: SingleChildScrollView(
                  child: Form(
                    key: formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        TextFormField(
                          controller: titleController,
                          decoration: const InputDecoration(
                            labelText: 'Investigation Name',
                            hintText: 'e.g. Complete Blood Count',
                          ),
                          validator: (value) =>
                              value == null || value.trim().isEmpty
                              ? 'Enter investigation name'
                              : null,
                        ),
                        const SizedBox(height: 12),

                        DropdownButtonFormField<String>(
                          initialValue: selectedType,
                          decoration: const InputDecoration(
                            labelText: 'Investigation Type',
                          ),
                          items:
                              [
                                'Blood Test',
                                'Imaging',
                                'Urine Test',
                                'Cardiac Test',
                                'Other',
                              ].map((type) {
                                return DropdownMenuItem(
                                  value: type,
                                  child: Text(type),
                                );
                              }).toList(),
                          onChanged: (value) {
                            if (value != null) {
                              setDialogState(() {
                                selectedType = value;
                              });
                            }
                          },
                        ),
                        const SizedBox(height: 12),

                        TextFormField(
                          controller: dateController,
                          readOnly: true,
                          onTap: pickDate,
                          decoration: const InputDecoration(
                            labelText: 'Investigation Date',
                            suffixIcon: Icon(Icons.calendar_today),
                          ),
                          validator: (value) => value == null || value.isEmpty
                              ? 'Select investigation date'
                              : null,
                        ),
                        const SizedBox(height: 12),

                        TextFormField(
                          controller: resultController,
                          decoration: const InputDecoration(
                            labelText: 'Result',
                            hintText: 'Enter investigation result',
                          ),
                          validator: (value) =>
                              value == null || value.trim().isEmpty
                              ? 'Enter result'
                              : null,
                        ),
                        const SizedBox(height: 12),

                        TextFormField(
                          controller: doctorController,
                          decoration: const InputDecoration(
                            labelText: 'Doctor Name',
                          ),
                        ),
                        const SizedBox(height: 12),

                        TextFormField(
                          controller: hospitalController,
                          decoration: const InputDecoration(
                            labelText: 'Hospital Name',
                          ),
                        ),
                        const SizedBox(height: 12),

                        TextFormField(
                          controller: notesController,
                          maxLines: 3,
                          decoration: const InputDecoration(
                            labelText: 'Additional Notes',
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext, false),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () {
                    if (formKey.currentState!.validate()) {
                      Navigator.pop(dialogContext, true);
                    }
                  },
                  child: const Text('Save'),
                ),
              ],
            );
          },
        );
      },
    );

    if (saved == true) {
      int? patientId = investigation?.patientId;

      // Only find the latest patient when adding a new record.
      if (investigation == null) {
        final patient = await DatabaseHelper.instance.getLatestPatient();

        if (patient == null) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Please add a patient profile first.'),
              ),
            );
          }
        } else {
          patientId = patient['id'] as int;
        }
      }

      if (patientId != null) {
        final investigationData = {
          'patientId': patientId,
          'title': titleController.text.trim(),
          'type': selectedType,
          'investigationDate': dateController.text,
          'result': resultController.text.trim(),
          'doctorName': doctorController.text.trim(),
          'hospitalName': hospitalController.text.trim(),
          'notes': notesController.text.trim(),
        };

        if (investigation == null) {
          await DatabaseHelper.instance.insertInvestigation(investigationData);
        } else {
          await DatabaseHelper.instance.updateInvestigation(
            investigation.id!,
            investigationData,
          );
        }

        await _loadInvestigations();

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                investigation == null
                    ? 'Investigation added successfully!'
                    : 'Investigation updated successfully!',
              ),
            ),
          );
        }
      }
    }

    titleController.dispose();
    dateController.dispose();
    resultController.dispose();
    doctorController.dispose();
    hospitalController.dispose();
    notesController.dispose();
  }

  // Delete an investigation after confirmation.
  Future<void> _deleteInvestigation(Investigation investigation) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Delete Investigation'),
          content: const Text(
            'Are you sure you want to delete this investigation?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (confirm == true && investigation.id != null) {
      await DatabaseHelper.instance.deleteInvestigation(investigation.id!);

      await _loadInvestigations();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Investigation deleted successfully!')),
        );
      }
    }
  }

  // Show investigation details.
  Future<void> _showInvestigationDetails(Investigation investigation) async {
    final action = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(investigation.title),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Type: ${investigation.type}'),
                const SizedBox(height: 10),
                Text('Date: ${investigation.investigationDate}'),
                const SizedBox(height: 10),
                Text('Result: ${investigation.result}'),
                const SizedBox(height: 10),
                Text('Doctor: ${investigation.doctorName}'),
                const SizedBox(height: 10),
                Text('Hospital: ${investigation.hospitalName}'),
                const SizedBox(height: 10),
                Text('Notes: ${investigation.notes}'),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, 'close'),
              child: const Text('Close'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, 'edit'),
              child: const Text('Edit'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, 'delete'),
              child: const Text(
                'Delete',
                style: TextStyle(color: AppTheme.alertText),
              ),
            ),
          ],
        );
      },
    );

    if (!mounted) return;

    if (action == 'edit') {
      await _showInvestigationDialog(investigation: investigation);
    } else if (action == 'delete') {
      await _deleteInvestigation(investigation);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Investigations')),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : investigations.isEmpty
          ? Center(
              child: Text(
                'No investigations added yet.',
                style: AppTheme.textTheme.bodyLarge?.copyWith(
                  color: AppTheme.mutedText,
                ),
              ),
            )
          : ListView.builder(
              itemCount: investigations.length,
              itemBuilder: (context, index) {
                final investigation = investigations[index];

                return Card(
                  margin: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 6,
                  ),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: AppTheme.lavender,
                      child: Icon(
                        Icons.biotech_outlined,
                        color: AppTheme.primaryColor,
                      ),
                    ),
                    title: Text(
                      investigation.title,
                      style: AppTheme.textTheme.titleMedium,
                    ),
                    subtitle: Text(
                      '${investigation.type} • ${investigation.investigationDate}',
                      style: AppTheme.textTheme.bodySmall,
                    ),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                    onTap: () => _showInvestigationDetails(investigation),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
        onPressed: () => _showInvestigationDialog(),
        child: const Icon(Icons.add),
      ),
    );
  }
}
