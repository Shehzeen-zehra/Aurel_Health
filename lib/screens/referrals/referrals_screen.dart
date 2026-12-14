import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../database/database_helper.dart';
import '../../models/referral.dart';

class ReferralsScreen extends StatefulWidget {
  const ReferralsScreen({super.key});

  @override
  State<ReferralsScreen> createState() => _ReferralsScreenState();
}

class _ReferralsScreenState extends State<ReferralsScreen> {
  final _formKey = GlobalKey<FormState>();
  final ScrollController _scrollController = ScrollController();

  final _doctorController = TextEditingController();
  final _specialtyController = TextEditingController();
  final _hospitalController = TextEditingController();
  final _reasonController = TextEditingController();
  final _notesController = TextEditingController();

  int? _patientId;
  DateTime? _referralDate;
  DateTime? _followUpDate;

  String _status = 'Pending';
  int? _editingReferralId;

  List<Referral> _referrals = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final patient = await DatabaseHelper.instance.getLatestPatient();

    if (!mounted) return;

    _patientId = patient?['id'] as int?;

    if (_patientId != null) {
      final data = await DatabaseHelper.instance.getReferrals(
        patientId: _patientId,
      );

      _referrals = data.map((map) => Referral.fromMap(map)).toList();
    }

    if (!mounted) return;

    setState(() {
      _isLoading = false;
    });
  }

  Future<void> _selectDate(bool isReferralDate) async {
    final selectedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );

    if (selectedDate == null) return;

    setState(() {
      if (isReferralDate) {
        _referralDate = selectedDate;
      } else {
        _followUpDate = selectedDate;
      }
    });
  }

  String _formatDate(DateTime? date) {
    if (date == null) return 'Select date';

    return '${date.day}/${date.month}/${date.year}';
  }

  Future<void> _saveReferral() async {
    if (!_formKey.currentState!.validate()) return;

    if (_patientId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please create a patient profile first.')),
      );
      return;
    }

    if (_referralDate == null || _followUpDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select both dates.')),
      );
      return;
    }

    if (_followUpDate!.isBefore(_referralDate!)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Follow-up date cannot be before referral date.'),
        ),
      );
      return;
    }

    final isEditing = _editingReferralId != null;

    final referral = Referral(
      patientId: _patientId!,
      doctorName: _doctorController.text.trim(),
      specialty: _specialtyController.text.trim(),
      hospitalName: _hospitalController.text.trim(),
      referralDate: _referralDate!.toIso8601String(),
      followUpDate: _followUpDate!.toIso8601String(),
      reason: _reasonController.text.trim(),
      status: _status,
      notes: _notesController.text.trim(),
    );

    if (!isEditing) {
      await DatabaseHelper.instance.insertReferral(referral.toMap());
    } else {
      await DatabaseHelper.instance.updateReferral(
        _editingReferralId!,
        referral.toMap(),
      );
    }

    if (!mounted) return;

    _doctorController.clear();
    _specialtyController.clear();
    _hospitalController.clear();
    _reasonController.clear();
    _notesController.clear();

    setState(() {
      _editingReferralId = null;
      _referralDate = null;
      _followUpDate = null;
      _status = 'Pending';
    });

    await _loadData();

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          isEditing
              ? 'Referral updated successfully!'
              : 'Referral saved successfully!',
        ),
      ),
    );
  }

  Future<void> _deleteReferral(int id) async {
    await DatabaseHelper.instance.deleteReferral(id);

    await _loadData();

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Referral deleted successfully!')),
    );
  }

  void _editReferral(Referral referral) {
    setState(() {
      _editingReferralId = referral.id;

      _doctorController.text = referral.doctorName;
      _specialtyController.text = referral.specialty;
      _hospitalController.text = referral.hospitalName;
      _reasonController.text = referral.reason;
      _notesController.text = referral.notes;

      _referralDate = DateTime.tryParse(referral.referralDate);
      _followUpDate = DateTime.tryParse(referral.followUpDate);

      _status = referral.status;
    });

    _scrollController.animateTo(
      0,
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeInOut,
    );
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _doctorController.dispose();
    _specialtyController.dispose();
    _hospitalController.dispose();
    _reasonController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Referrals & Follow-ups')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              controller: _scrollController,
              padding: const EdgeInsets.all(AppTheme.screenPadding),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Add New Referral',
                    style: AppTheme.textTheme.headlineSmall,
                  ),

                  const SizedBox(height: 20),

                  Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        _buildField(
                          controller: _doctorController,
                          label: 'Doctor Name',
                        ),

                        const SizedBox(height: 16),

                        _buildField(
                          controller: _specialtyController,
                          label: 'Specialty',
                          hint: 'e.g. Cardiologist',
                        ),

                        const SizedBox(height: 16),

                        _buildField(
                          controller: _hospitalController,
                          label: 'Hospital / Clinic',
                        ),

                        const SizedBox(height: 16),

                        _buildField(
                          controller: _reasonController,
                          label: 'Reason for Referral',
                          maxLines: 3,
                        ),

                        const SizedBox(height: 16),

                        _buildDateField(
                          'Referral Date',
                          _referralDate,
                          () => _selectDate(true),
                        ),

                        const SizedBox(height: 16),

                        _buildDateField(
                          'Follow-up Date',
                          _followUpDate,
                          () => _selectDate(false),
                        ),

                        const SizedBox(height: 16),

                        DropdownButtonFormField<String>(
                          initialValue: _status,
                          decoration: const InputDecoration(
                            labelText: 'Referral Status',
                            border: OutlineInputBorder(),
                          ),
                          items: ['Pending', 'Completed', 'Cancelled']
                              .map(
                                (status) => DropdownMenuItem(
                                  value: status,
                                  child: Text(status),
                                ),
                              )
                              .toList(),
                          onChanged: (value) {
                            if (value != null) {
                              setState(() {
                                _status = value;
                              });
                            }
                          },
                        ),

                        const SizedBox(height: 16),

                        _buildField(
                          controller: _notesController,
                          label: 'Additional Notes (Optional)',
                          maxLines: 3,
                          required: false,
                        ),

                        const SizedBox(height: 24),

                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: _saveReferral,
                            icon: const Icon(Icons.save_outlined),
                            label: Text(
                              _editingReferralId == null
                                  ? 'Save Referral'
                                  : 'Update Referral',
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 32),

                  Text(
                    'Saved Referrals',
                    style: AppTheme.textTheme.headlineSmall,
                  ),

                  const SizedBox(height: 12),

                  if (_referrals.isEmpty)
                    Center(
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Text(
                          'No referrals added yet.',
                          style: AppTheme.textTheme.bodyLarge?.copyWith(
                            color: AppTheme.mutedText,
                          ),
                        ),
                      ),
                    ),

                  ..._referrals.map(
                    (referral) => Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: ListTile(
                        title: Text(
                          referral.doctorName,
                          style: AppTheme.textTheme.titleMedium,
                        ),
                        subtitle: Text(
                          '${referral.specialty}\n'
                          '${referral.hospitalName}\n'
                          'Follow-up: ${referral.followUpDate.split('T').first}\n'
                          'Status: ${referral.status}',
                          style: AppTheme.textTheme.bodySmall,
                        ),
                        isThreeLine: true,
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit_outlined),
                              onPressed: () => _editReferral(referral),
                            ),
                            IconButton(
                              icon: const Icon(
                                Icons.delete_outline,
                                color: AppTheme.alertText,
                              ),
                              onPressed: () => _deleteReferral(referral.id!),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildField({
    required TextEditingController controller,
    required String label,
    String? hint,
    int maxLines = 1,
    bool required = true,
  }) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        border: const OutlineInputBorder(),
      ),
      validator: (value) {
        if (required && (value == null || value.trim().isEmpty)) {
          return 'Please enter $label';
        }
        return null;
      },
    );
  }

  Widget _buildDateField(String label, DateTime? date, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
          suffixIcon: const Icon(Icons.calendar_today),
        ),
        child: Text(_formatDate(date), style: AppTheme.textTheme.bodyMedium),
      ),
    );
  }
}
