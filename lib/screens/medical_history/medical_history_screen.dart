import 'package:flutter/material.dart';

import '../../database/database_helper.dart';
import '../../models/medical_event.dart';

class MedicalHistoryScreen extends StatefulWidget {
  const MedicalHistoryScreen({super.key});

  @override
  State<MedicalHistoryScreen> createState() => _MedicalHistoryScreenState();
}

class _MedicalHistoryScreenState extends State<MedicalHistoryScreen> {
  List<MedicalEvent> _events = [];
  bool _isLoading = true;

  final List<String> _eventTypes = [
    'Diagnosis',
    'Surgery',
    'Hospitalization',
    'Consultation',
    'Other',
  ];

  @override
  void initState() {
    super.initState();
    _loadEvents();
  }

  // Load medical events from the database.
  Future<void> _loadEvents() async {
    final data = await DatabaseHelper.instance.getMedicalEvents();

    if (!mounted) return;

    setState(() {
      _events = data.map((item) => MedicalEvent.fromMap(item)).toList();
      _isLoading = false;
    });
  }

  // Open the form for adding a medical event.

  Future<void> _showEventForm({MedicalEvent? event}) async {
    final formKey = GlobalKey<FormState>();

    final titleController = TextEditingController(text: event?.title ?? '');
    final descriptionController = TextEditingController(
      text: event?.description ?? '',
    );
    final doctorController = TextEditingController(
      text: event?.doctorName ?? '',
    );
    final hospitalController = TextEditingController(
      text: event?.hospitalName ?? '',
    );

    String selectedType = _eventTypes.contains(event?.type)
        ? event!.type
        : 'Diagnosis';

    DateTime selectedDate =
        DateTime.tryParse(event?.eventDate ?? '') ?? DateTime.now();

    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text(
                event == null ? 'Add Medical Event' : 'Edit Medical Event',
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
                            labelText: 'Event Title',
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Please enter an event title';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 12),
                        DropdownButtonFormField<String>(
                          initialValue: selectedType,
                          decoration: const InputDecoration(
                            labelText: 'Event Type',
                          ),
                          items: _eventTypes.map((type) {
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
                        Align(
                          alignment: Alignment.centerLeft,
                          child: TextButton.icon(
                            onPressed: () async {
                              final date = await showDatePicker(
                                context: context,
                                initialDate: selectedDate,
                                firstDate: DateTime(1900),
                                lastDate: DateTime.now(),
                              );

                              if (date != null) {
                                setDialogState(() {
                                  selectedDate = date;
                                });
                              }
                            },
                            icon: const Icon(Icons.calendar_month),
                            label: Text(
                              'Date: ${selectedDate.day}/'
                              '${selectedDate.month}/'
                              '${selectedDate.year}',
                            ),
                          ),
                        ),
                        TextFormField(
                          controller: descriptionController,
                          decoration: const InputDecoration(
                            labelText: 'Description',
                          ),
                          maxLines: 3,
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Please enter a description';
                            }
                            return null;
                          },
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
                            labelText: 'Hospital / Clinic Name',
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
                  onPressed: () async {
                    if (!formKey.currentState!.validate()) return;

                    try {
                      final updatedEvent = MedicalEvent(
                        id: event?.id,
                        patientId: event?.patientId,
                        title: titleController.text.trim(),
                        type: selectedType,
                        eventDate: selectedDate
                            .toIso8601String()
                            .split('T')
                            .first,
                        description: descriptionController.text.trim(),
                        doctorName: doctorController.text.trim(),
                        hospitalName: hospitalController.text.trim(),
                      );

                      final eventMap = updatedEvent.toMap()..remove('id');

                      if (event == null) {
                        final patient = await DatabaseHelper.instance
                            .getLatestPatient();

                        eventMap['patientId'] = patient?['id'];

                        await DatabaseHelper.instance.insertMedicalEvent(
                          eventMap,
                        );
                      } else {
                        await DatabaseHelper.instance.updateMedicalEvent(
                          event.id!,
                          eventMap,
                        );
                      }

                      if (!dialogContext.mounted) return;

                      // Close the dialog and return success.
                      Navigator.pop(dialogContext, true);
                    } catch (error) {
                      if (!dialogContext.mounted) return;

                      ScaffoldMessenger.of(dialogContext).showSnackBar(
                        SnackBar(content: Text('Could not save event: $error')),
                      );
                    }
                  },
                  child: Text(event == null ? 'Save Event' : 'Update Event'),
                ),
              ],
            );
          },
        );
      },
    );

    // Dispose controllers after the dialog has closed.
    titleController.dispose();
    descriptionController.dispose();
    doctorController.dispose();
    hospitalController.dispose();

    // Refresh the screen only after the dialog has closed.
    if (saved == true && mounted) {
      await _loadEvents();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            event == null
                ? 'Medical event added successfully!'
                : 'Medical event updated successfully!',
          ),
        ),
      );
    }
  }

  // Confirm before deleting a medical event.
  Future<void> _confirmDeleteEvent(MedicalEvent event) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Delete Medical Event?'),
          content: Text(
            'Are you sure you want to delete "${event.title}"? '
            'This action cannot be undone.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || event.id == null) return;

    try {
      await DatabaseHelper.instance.deleteMedicalEvent(event.id!);
      await _loadEvents();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Medical event deleted successfully!')),
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Could not delete event: $error')));
    }
  }

  // Display complete event details with Edit and Delete options.
  Future<void> _showEventDetails(MedicalEvent event) async {
    await showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(event.title),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Type: ${event.type}'),
                const SizedBox(height: 10),
                Text('Date: ${event.eventDate}'),
                const SizedBox(height: 10),
                Text('Description: ${event.description}'),
                const SizedBox(height: 10),
                Text(
                  'Doctor: ${event.doctorName.isEmpty ? "Not provided" : event.doctorName}',
                ),
                const SizedBox(height: 10),
                Text(
                  'Hospital: ${event.hospitalName.isEmpty ? "Not provided" : event.hospitalName}',
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Close'),
            ),
            TextButton.icon(
              onPressed: () {
                Navigator.pop(dialogContext);
                _showEventForm(event: event);
              },
              icon: const Icon(Icons.edit_outlined),
              label: const Text('Edit'),
            ),
            TextButton.icon(
              onPressed: () {
                Navigator.pop(dialogContext);
                _confirmDeleteEvent(event);
              },
              icon: const Icon(Icons.delete_outline, color: Colors.red),
              label: const Text('Delete', style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Medical History',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Your Medical Journey',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'Keep track of your diagnoses, surgeries and other medical events.',
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 24),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => _showEventForm(),
                icon: const Icon(Icons.add),
                label: const Text('Add Medical Event'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF245B4A),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.all(16),
                ),
              ),
            ),

            const SizedBox(height: 24),

            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _events.isEmpty
                  ? const Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.history,
                            size: 55,
                            color: Color(0xFFA8C9B5),
                          ),
                          SizedBox(height: 12),
                          Text(
                            'No medical events yet',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          SizedBox(height: 6),
                          Text(
                            'Your medical records will appear here.',
                            style: TextStyle(color: Colors.grey),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      itemCount: _events.length,
                      itemBuilder: (context, index) {
                        final event = _events[index];

                        return Card(
                          margin: const EdgeInsets.only(bottom: 12),
                          child: ListTile(
                            onTap: () {
                              _showEventDetails(event);
                            },
                            leading: const CircleAvatar(
                              backgroundColor: Color(0xFFDCEBE3),
                              child: Icon(
                                Icons.medical_information_outlined,
                                color: Color(0xFF245B4A),
                              ),
                            ),
                            title: Text(
                              event.title,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            subtitle: Text(
                              '${event.type} • ${event.eventDate}\n'
                              '${event.description}',
                            ),
                            isThreeLine: true,
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
