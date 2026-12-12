import 'package:flutter/material.dart';
import '../../database/database_helper.dart';
import '../../models/medication.dart';
import '../../core/theme/app_theme.dart';

class MedicationsScreen extends StatefulWidget {
  const MedicationsScreen({super.key});

  @override
  State<MedicationsScreen> createState() => _MedicationsScreenState();
}

class _MedicationsScreenState extends State<MedicationsScreen> {
  // Common dosage options.
  static const List<String> dosageOptions = [
    '5 mg',
    '10 mg',
    '20 mg',
    '25 mg',
    '50 mg',
    '100 mg',
    '200 mg',
    '250 mg',
    '500 mg',
    '650 mg',
    '1 g',
    '5 ml',
    '10 ml',
    '1 tablet',
    '2 tablets',
    'Custom',
  ];

  // Controllers store the text entered by the user.
  final nameController = TextEditingController();
  final dosageController = TextEditingController();
  final frequencyController = TextEditingController();
  final startDateController = TextEditingController();
  final endDateController = TextEditingController();
  final instructionsController = TextEditingController();

  // Stores medications retrieved from SQLite.
  List<Medication> medications = [];

  // Tracks whether medications are loading.
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadMedications();
  }

  @override
  void dispose() {
    nameController.dispose();
    dosageController.dispose();
    frequencyController.dispose();
    startDateController.dispose();
    endDateController.dispose();
    instructionsController.dispose();
    super.dispose();
  }

  // Fetch medications from SQLite.
  Future<void> _loadMedications() async {
    final result = await DatabaseHelper.instance.getMedications();

    if (!mounted) return;

    setState(() {
      medications = result.map((map) => Medication.fromMap(map)).toList();
      isLoading = false;
    });
  }

  // Open the Add/Edit Medication form.
  Future<void> _showMedicationDialog({Medication? medication}) async {
    final formKey = GlobalKey<FormState>();

    // Fill fields when editing; otherwise clear them.
    nameController.text = medication?.name ?? '';
    dosageController.text = medication?.dosage ?? '';
    frequencyController.text = medication?.frequency ?? '';
    startDateController.text = medication?.startDate ?? '';
    endDateController.text = medication?.endDate ?? '';
    instructionsController.text = medication?.instructions ?? '';

    // Identify whether the saved dosage is common or custom.
    String selectedDosage = dosageOptions.contains(dosageController.text)
        ? dosageController.text
        : 'Custom';

    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            Future<void> pickDate(bool isStartDate) async {
              DateTime firstDate = DateTime(2000);

              // End date cannot be selected before the start date.
              if (!isStartDate) {
                if (startDateController.text.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Please select the start date first.'),
                    ),
                  );
                  return;
                }

                firstDate = DateTime.parse(startDateController.text);
              }

              final existingEndDate = DateTime.tryParse(endDateController.text);

              final existingStartDate = DateTime.tryParse(
                startDateController.text,
              );

              final initialDate = isStartDate
                  ? (existingStartDate ?? DateTime.now())
                  : (existingEndDate != null &&
                            !existingEndDate.isBefore(firstDate)
                        ? existingEndDate
                        : firstDate);

              final pickedDate = await showDatePicker(
                context: context,
                initialDate: initialDate,
                firstDate: firstDate,
                lastDate: DateTime(2100),
              );

              if (pickedDate != null) {
                final formattedDate =
                    '${pickedDate.year}-'
                    '${pickedDate.month.toString().padLeft(2, '0')}-'
                    '${pickedDate.day.toString().padLeft(2, '0')}';

                setDialogState(() {
                  if (isStartDate) {
                    startDateController.text = formattedDate;

                    // Clear end date if the new start date is later.
                    if (existingEndDate != null &&
                        existingEndDate.isBefore(pickedDate)) {
                      endDateController.clear();
                    }
                  } else {
                    endDateController.text = formattedDate;
                  }
                });
              }
            }

            return AlertDialog(
              title: Text(
                medication == null ? 'Add Medication' : 'Edit Medication',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              content: SizedBox(
                width: 400,
                child: SingleChildScrollView(
                  child: Form(
                    key: formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Medication name.
                        TextFormField(
                          controller: nameController,
                          decoration: const InputDecoration(
                            labelText: 'Medication Name',
                            hintText: 'e.g. Paracetamol',
                            prefixIcon: Icon(Icons.medication_outlined),
                            border: OutlineInputBorder(),
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Please enter medication name';
                            }
                            return null;
                          },
                        ),

                        const SizedBox(height: 14),

                        // Dosage dropdown.
                        DropdownButtonFormField<String>(
                          initialValue: selectedDosage,
                          decoration: const InputDecoration(
                            labelText: 'Dosage',
                            prefixIcon: Icon(Icons.scale_outlined),
                            border: OutlineInputBorder(),
                          ),
                          isExpanded: true,
                          items: dosageOptions.map((dosage) {
                            return DropdownMenuItem<String>(
                              value: dosage,
                              child: Text(dosage),
                            );
                          }).toList(),
                          onChanged: (value) {
                            if (value == null) return;

                            setDialogState(() {
                              selectedDosage = value;

                              if (value != 'Custom') {
                                dosageController.text = value;
                              } else {
                                dosageController.clear();
                              }
                            });
                          },
                        ),

                        // Custom dosage input.
                        if (selectedDosage == 'Custom') ...[
                          const SizedBox(height: 14),
                          TextFormField(
                            controller: dosageController,
                            decoration: const InputDecoration(
                              labelText: 'Enter Custom Dosage',
                              hintText: 'e.g. 2.5 ml, 75 mcg',
                              prefixIcon: Icon(Icons.edit_outlined),
                              border: OutlineInputBorder(),
                            ),
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'Please enter dosage';
                              }
                              return null;
                            },
                          ),
                        ],

                        const SizedBox(height: 14),

                        // Frequency.
                        TextFormField(
                          controller: frequencyController,
                          decoration: const InputDecoration(
                            labelText: 'Frequency',
                            hintText: 'e.g. Twice daily',
                            prefixIcon: Icon(Icons.schedule),
                            border: OutlineInputBorder(),
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Please enter frequency';
                            }
                            return null;
                          },
                        ),

                        const SizedBox(height: 14),

                        // Start date.
                        TextFormField(
                          controller: startDateController,
                          readOnly: true,
                          onTap: () => pickDate(true),
                          decoration: const InputDecoration(
                            labelText: 'Start Date',
                            hintText: 'Select start date',
                            prefixIcon: Icon(Icons.calendar_today),
                            border: OutlineInputBorder(),
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please select start date';
                            }
                            return null;
                          },
                        ),

                        const SizedBox(height: 14),

                        // End date.
                        TextFormField(
                          controller: endDateController,
                          readOnly: true,
                          onTap: () => pickDate(false),
                          decoration: const InputDecoration(
                            labelText: 'End Date',
                            hintText: 'Select end date',
                            prefixIcon: Icon(Icons.event),
                            border: OutlineInputBorder(),
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please select end date';
                            }

                            final startDate = DateTime.tryParse(
                              startDateController.text,
                            );

                            final endDate = DateTime.tryParse(value);

                            if (startDate != null &&
                                endDate != null &&
                                endDate.isBefore(startDate)) {
                              return 'End date cannot be before start date';
                            }

                            return null;
                          },
                        ),

                        const SizedBox(height: 14),

                        // Special instructions.
                        TextFormField(
                          controller: instructionsController,
                          maxLines: 3,
                          decoration: const InputDecoration(
                            labelText: 'Special Instructions',
                            hintText: 'e.g. Take after meals',
                            prefixIcon: Icon(Icons.notes),
                            border: OutlineInputBorder(),
                            alignLabelWithHint: true,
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
                    if (selectedDosage != 'Custom') {
                      dosageController.text = selectedDosage;
                    }

                    if (formKey.currentState!.validate()) {
                      Navigator.pop(dialogContext, true);
                    }
                  },
                  child: Text(medication == null ? 'Save' : 'Update'),
                ),
              ],
            );
          },
        );
      },
    );

    if (!mounted) return;

    // Save a new medication or update an existing one.
    if (saved == true) {
      try {
        final patient = medication == null
            ? await DatabaseHelper.instance.getLatestPatient()
            : null;

        final updatedMedication = Medication(
          id: medication?.id,
          patientId: medication?.patientId ?? (patient?['id'] as int?),
          name: nameController.text.trim(),
          dosage: dosageController.text.trim(),
          frequency: frequencyController.text.trim(),
          startDate: startDateController.text,
          endDate: endDateController.text,
          instructions: instructionsController.text.trim(),
        );

        if (medication == null) {
          await DatabaseHelper.instance.insertMedication(
            updatedMedication.toMap(),
          );
        } else {
          await DatabaseHelper.instance.updateMedication(
            medication.id!,
            updatedMedication.toMap(),
          );
        }

        await _loadMedications();

        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              medication == null
                  ? 'Medication added successfully!'
                  : 'Medication updated successfully!',
            ),
          ),
        );
      } catch (e) {
        if (!mounted) return;

        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    }
  }

  // Delete a medication after confirmation.
  Future<void> _deleteMedication(Medication medication) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete Medication?'),
        content: Text('Are you sure you want to delete ${medication.name}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.alertText,
              foregroundColor: Colors.white,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        await DatabaseHelper.instance.deleteMedication(medication.id!);

        await _loadMedications();

        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Medication deleted successfully!')),
        );
      } catch (e) {
        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error deleting medication: $e')),
        );
      }
    }
  }

  // Build the Medication screen.
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Medications',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : medications.isEmpty
          ? Center(
              child: Text(
                'No medications added yet.',
                style: AppTheme.textTheme.bodyLarge?.copyWith(
                  color: AppTheme.mutedText,
                ),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: medications.length,
              itemBuilder: (context, index) {
                final medication = medications[index];

                return Card(
                  color: AppTheme.white,
                  margin: const EdgeInsets.only(bottom: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                    side: const BorderSide(color: AppTheme.lavender),
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(14),
                    leading: CircleAvatar(
                      backgroundColor: AppTheme.lavender,
                      child: Icon(
                        Icons.medication_outlined,
                        color: AppTheme.primaryColor,
                      ),
                    ),
                    title: Text(
                      medication.name,
                      style: AppTheme.textTheme.titleMedium,
                    ),
                    subtitle: Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(
                        'Dosage: ${medication.dosage}\n'
                        'Frequency: ${medication.frequency}\n'
                        'Start: ${medication.startDate}\n'
                        'End: ${medication.endDate}\n'
                        'Instructions: ${medication.instructions}',
                        style: AppTheme.textTheme.bodySmall,
                      ),
                    ),
                    trailing: PopupMenuButton<String>(
                      onSelected: (value) {
                        if (value == 'edit') {
                          _showMedicationDialog(medication: medication);
                        } else if (value == 'delete') {
                          _deleteMedication(medication);
                        }
                      },
                      itemBuilder: (context) => [
                        const PopupMenuItem(
                          value: 'edit',
                          child: Row(
                            children: [
                              Icon(Icons.edit_outlined),
                              SizedBox(width: 10),
                              Text('Edit'),
                            ],
                          ),
                        ),
                        const PopupMenuItem(
                          value: 'delete',
                          child: Row(
                            children: [
                              Icon(Icons.delete_outline, color: Colors.red),
                              SizedBox(width: 10),
                              Text('Delete'),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showMedicationDialog(),
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Add Medication'),
      ),
    );
  }
}
