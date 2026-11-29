class Patient {
  final int? id;
  final String name;
  final String dateOfBirth;
  final String gender;
  final String bloodGroup;
  final String phone;
  final String email;
  final String allergies;
  final String medicalConditions;
  final String emergencyContact;

  Patient({
    this.id,
    required this.name,
    required this.dateOfBirth,
    required this.gender,
    required this.bloodGroup,
    required this.phone,
    required this.email,
    required this.allergies,
    required this.medicalConditions,
    required this.emergencyContact,
  });

  // Convert Patient object into a Map for SQLite.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'dateOfBirth': dateOfBirth,
      'gender': gender,
      'bloodGroup': bloodGroup,
      'phone': phone,
      'email': email,
      'allergies': allergies,
      'medicalConditions': medicalConditions,
      'emergencyContact': emergencyContact,
    };
  }

  // Convert a database Map back into a Patient object.
  factory Patient.fromMap(Map<String, dynamic> map) {
    return Patient(
      id: map['id'] as int?,
      name: map['name'] as String,
      dateOfBirth: map['dateOfBirth'] as String,
      gender: map['gender'] as String,
      bloodGroup: map['bloodGroup'] as String,
      phone: map['phone'] as String,
      email: map['email'] as String,
      allergies: map['allergies'] as String,
      medicalConditions: map['medicalConditions'] as String,
      emergencyContact: map['emergencyContact'] as String,
    );
  }
}
