import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../models/patient.dart';
import '../../database/database_helper.dart';

class PatientProfileScreen extends StatefulWidget {
  const PatientProfileScreen({super.key});

  @override
  State<PatientProfileScreen> createState() => _PatientProfileScreenState();
}

class _PatientProfileScreenState extends State<PatientProfileScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _dobController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _allergiesController = TextEditingController();
  final _conditionsController = TextEditingController();
  final _emergencyController = TextEditingController();

  String? selectedGender;
  String? selectedBloodGroup;

  int? _patientId;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _loadPatientProfile();
  }

  Future<void> _loadPatientProfile() async {
    try {
      final patientData = await DatabaseHelper.instance.getLatestPatient();

      if (!mounted || patientData == null) return;

      final patient = Patient.fromMap(patientData);

      setState(() {
        _patientId = patient.id;

        _nameController.text = patient.name;
        _dobController.text = patient.dateOfBirth;
        _phoneController.text = patient.phone;
        _emailController.text = patient.email;
        _allergiesController.text = patient.allergies;
        _conditionsController.text = patient.medicalConditions;
        _emergencyController.text = patient.emergencyContact;

        selectedGender = patient.gender;
        selectedBloodGroup = patient.bloodGroup;
      });
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error loading profile: $e')));
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _dobController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _allergiesController.dispose();
    _conditionsController.dispose();
    _emergencyController.dispose();
    super.dispose();
  }

  // Date of birth selection: Year -> Month -> Day
  Future<void> _selectDate() async {
    final now = DateTime.now();

    final selectedYear = await showDialog<int>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Select Birth Year'),
        content: SizedBox(
          height: 300,
          width: 300,
          child: ListView.builder(
            itemCount: now.year - 1900 + 1,
            itemBuilder: (context, index) {
              final year = now.year - index;

              return ListTile(
                title: Text(year.toString()),
                onTap: () => Navigator.pop(context, year),
              );
            },
          ),
        ),
      ),
    );

    if (!mounted || selectedYear == null) return;

    final months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];

    final monthCount = selectedYear == now.year ? now.month : 12;

    final selectedMonth = await showDialog<int>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Select Birth Month'),
        content: SizedBox(
          height: 300,
          width: 300,
          child: ListView.builder(
            itemCount: monthCount,
            itemBuilder: (context, index) {
              return ListTile(
                title: Text(months[index]),
                onTap: () => Navigator.pop(context, index + 1),
              );
            },
          ),
        ),
      ),
    );

    if (!mounted || selectedMonth == null) return;

    final firstDay = DateTime(selectedYear, selectedMonth, 1);
    final monthLastDay = DateTime(selectedYear, selectedMonth + 1, 0);
    final lastDay = monthLastDay.isAfter(now) ? now : monthLastDay;

    final pickedDate = await showDatePicker(
      context: context,
      initialDate: firstDay,
      firstDate: firstDay,
      lastDate: lastDay,
    );

    if (!mounted || pickedDate == null) return;

    setState(() {
      _dobController.text =
          '${pickedDate.day.toString().padLeft(2, '0')}/'
          '${pickedDate.month.toString().padLeft(2, '0')}/'
          '${pickedDate.year}';
    });
  }

  // Reusable text field
  Widget _buildTextField({
    required String label,
    required TextEditingController controller,
    String? hint,
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
    String? Function(String?)? validator,
    Widget? suffixIcon,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        maxLines: maxLines,
        validator:
            validator ??
            (value) {
              if (value == null || value.trim().isEmpty) {
                return 'This field is required.';
              }
              return null;
            },
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          suffixIcon: suffixIcon,
        ),
      ),
    );
  }

  // Reusable dropdown
  Widget _buildDropdown({
    required String label,
    required String? value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: DropdownButtonFormField<String>(
        key: ValueKey('$label-$value'),
        initialValue: value,
        validator: (value) {
          if (value == null || value.isEmpty) {
            return 'Please select $label.';
          }
          return null;
        },
        decoration: InputDecoration(labelText: label),
        items: items.map((item) {
          return DropdownMenuItem(value: item, child: Text(item));
        }).toList(),
        onChanged: onChanged,
      ),
    );
  }

  // Reusable section card
  Widget _buildSectionCard({
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 20),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTheme.cardRadius),
        side: const BorderSide(color: AppTheme.lavender),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(9),
                  decoration: BoxDecoration(
                    color: AppTheme.lavender,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: AppTheme.primaryColor, size: 21),
                ),
                const SizedBox(width: 12),
                Text(
                  title,
                  style: AppTheme.textTheme.titleMedium?.copyWith(
                    color: AppTheme.primaryColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            ...children,
          ],
        ),
      ),
    );
  }

  // Save or update patient profile
  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isSaving = true;
    });

    final patient = Patient(
      id: _patientId,
      name: _nameController.text.trim(),
      dateOfBirth: _dobController.text.trim(),
      gender: selectedGender!,
      bloodGroup: selectedBloodGroup!,
      phone: _phoneController.text.trim(),
      email: _emailController.text.trim(),
      allergies: _allergiesController.text.trim(),
      medicalConditions: _conditionsController.text.trim(),
      emergencyContact: _emergencyController.text.trim(),
    );

    try {
      final patientData = patient.toMap()..remove('id');

      if (_patientId == null) {
        _patientId = await DatabaseHelper.instance.insertPatient(patientData);
      } else {
        await DatabaseHelper.instance.updatePatient(_patientId!, patientData);
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Patient profile saved successfully!')),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error saving profile: $e')));
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Patient Profile')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppTheme.screenPadding),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Personal Information',
                style: AppTheme.textTheme.headlineMedium,
              ),
              const SizedBox(height: 8),
              Text(
                'Keep your personal and medical details up to date.',
                style: AppTheme.textTheme.bodyMedium?.copyWith(
                  color: AppTheme.mutedText,
                ),
              ),
              const SizedBox(height: 24),

              // Basic Details
              _buildSectionCard(
                title: 'Basic Details',
                icon: Icons.person_outline,
                children: [
                  _buildTextField(
                    label: 'Full Name',
                    controller: _nameController,
                    hint: 'Enter patient name',
                  ),
                  GestureDetector(
                    onTap: _selectDate,
                    child: AbsorbPointer(
                      child: _buildTextField(
                        label: 'Date of Birth',
                        controller: _dobController,
                        hint: 'Select date of birth',
                        suffixIcon: const Icon(
                          Icons.calendar_today_outlined,
                          color: AppTheme.primaryColor,
                        ),
                      ),
                    ),
                  ),
                  _buildDropdown(
                    label: 'Gender',
                    value: selectedGender,
                    items: ['Male', 'Female', 'Other'],
                    onChanged: (value) {
                      setState(() {
                        selectedGender = value;
                      });
                    },
                  ),
                  _buildDropdown(
                    label: 'Blood Group',
                    value: selectedBloodGroup,
                    items: ['A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-'],
                    onChanged: (value) {
                      setState(() {
                        selectedBloodGroup = value;
                      });
                    },
                  ),
                ],
              ),

              // Contact Information
              _buildSectionCard(
                title: 'Contact Information',
                icon: Icons.contact_phone_outlined,
                children: [
                  _buildTextField(
                    label: 'Phone Number',
                    controller: _phoneController,
                    hint: 'Enter phone number',
                    keyboardType: TextInputType.phone,
                  ),
                  _buildTextField(
                    label: 'Email Address',
                    controller: _emailController,
                    hint: 'e.g. patient@example.com',
                    keyboardType: TextInputType.emailAddress,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Please enter your email address.';
                      }

                      final emailPattern = RegExp(
                        r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
                      );

                      if (!emailPattern.hasMatch(value.trim())) {
                        return 'Please enter a valid email address.';
                      }

                      return null;
                    },
                  ),
                ],
              ),

              // Medical Information
              _buildSectionCard(
                title: 'Medical Information',
                icon: Icons.medical_information_outlined,
                children: [
                  _buildTextField(
                    label: 'Known Allergies',
                    controller: _allergiesController,
                    hint: 'Enter allergies or Nil if not applicable',
                    maxLines: 2,
                  ),
                  _buildTextField(
                    label: 'Existing Medical Conditions',
                    controller: _conditionsController,
                    hint: 'Enter medical conditions or Nil if not applicable',
                    maxLines: 3,
                  ),
                ],
              ),

              // Emergency Contact
              _buildSectionCard(
                title: 'Emergency Contact',
                icon: Icons.emergency_outlined,
                children: [
                  _buildTextField(
                    label: 'Emergency Contact Number',
                    controller: _emergencyController,
                    hint: 'Enter emergency contact number',
                    keyboardType: TextInputType.phone,
                  ),
                ],
              ),

              const SizedBox(height: 8),

              SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton.icon(
                  onPressed: _isSaving ? null : _saveProfile,
                  icon: _isSaving
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : const Icon(Icons.save_outlined),
                  label: Text(_isSaving ? 'Saving...' : 'Save Patient Profile'),
                ),
              ),

              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }
}
