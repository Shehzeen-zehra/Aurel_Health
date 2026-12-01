class Medication {
  final int? id;
  final int? patientId;
  final String name;
  final String dosage;
  final String frequency;
  final String startDate;
  final String endDate;
  final String instructions;

  Medication({
    this.id,
    this.patientId,
    required this.name,
    required this.dosage,
    required this.frequency,
    required this.startDate,
    required this.endDate,
    required this.instructions,
  });

  // Convert Medication object into a Map for SQLite.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'patientId': patientId,
      'name': name,
      'dosage': dosage,
      'frequency': frequency,
      'startDate': startDate,
      'endDate': endDate,
      'instructions': instructions,
    };
  }

  // Convert SQLite Map into a Medication object.
  factory Medication.fromMap(Map<String, dynamic> map) {
    return Medication(
      id: map['id'] as int?,
      patientId: map['patientId'] as int?,
      name: map['name'] as String,
      dosage: map['dosage'] as String,
      frequency: map['frequency'] as String,
      startDate: map['startDate'] as String,
      endDate: map['endDate'] as String,
      instructions: map['instructions'] as String,
    );
  }
}
