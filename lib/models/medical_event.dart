class MedicalEvent {
  final int? id;
  final int? patientId;
  final String title;
  final String type;
  final String eventDate;
  final String description;
  final String doctorName;
  final String hospitalName;

  MedicalEvent({
    this.id,
    this.patientId,
    required this.title,
    required this.type,
    required this.eventDate,
    required this.description,
    required this.doctorName,
    required this.hospitalName,
  });

  // Convert a MedicalEvent object into a Map.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'patientId': patientId,
      'title': title,
      'type': type,
      'eventDate': eventDate,
      'description': description,
      'doctorName': doctorName,
      'hospitalName': hospitalName,
    };
  }

  // Convert a database Map into a MedicalEvent object.
  factory MedicalEvent.fromMap(Map<String, dynamic> map) {
    return MedicalEvent(
      id: map['id'] as int?,
      patientId: map['patientId'] as int?,
      title: map['title'] as String,
      type: map['type'] as String,
      eventDate: map['eventDate'] as String,
      description: map['description'] as String,
      doctorName: map['doctorName'] as String,
      hospitalName: map['hospitalName'] as String,
    );
  }
}
