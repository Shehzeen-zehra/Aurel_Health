class Handoff {
  final int? id;
  final int patientId;
  final String title;
  final String summary;
  final String createdDate;
  final String additionalNotes;

  Handoff({
    this.id,
    required this.patientId,
    required this.title,
    required this.summary,
    required this.createdDate,
    this.additionalNotes = '',
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'patientId': patientId,
      'title': title,
      'summary': summary,
      'createdDate': createdDate,
      'additionalNotes': additionalNotes,
    };
  }

  factory Handoff.fromMap(Map<String, dynamic> map) {
    return Handoff(
      id: map['id'] as int?,
      patientId: map['patientId'] as int,
      title: map['title'] as String,
      summary: map['summary'] as String,
      createdDate: map['createdDate'] as String,
      additionalNotes: map['additionalNotes'] as String? ?? '',
    );
  }
}
