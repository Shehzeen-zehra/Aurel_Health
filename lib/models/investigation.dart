class Investigation {
  final int? id;
  final int? patientId;
  final String title;
  final String type;
  final String investigationDate;
  final String result;
  final String doctorName;
  final String hospitalName;
  final String notes;

  Investigation({
    this.id,
    this.patientId,
    required this.title,
    required this.type,
    required this.investigationDate,
    required this.result,
    required this.doctorName,
    required this.hospitalName,
    required this.notes,
  });

  // Convert Investigation object into a Map for SQLite.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'patientId': patientId,
      'title': title,
      'type': type,
      'investigationDate': investigationDate,
      'result': result,
      'doctorName': doctorName,
      'hospitalName': hospitalName,
      'notes': notes,
    };
  }

  // Convert SQLite Map into an Investigation object.
  factory Investigation.fromMap(Map<String, dynamic> map) {
    return Investigation(
      id: map['id'] as int?,
      patientId: map['patientId'] as int?,
      title: map['title'] as String,
      type: map['type'] as String,
      investigationDate: map['investigationDate'] as String,
      result: map['result'] as String,
      doctorName: map['doctorName'] as String,
      hospitalName: map['hospitalName'] as String,
      notes: map['notes'] as String,
    );
  }
}
