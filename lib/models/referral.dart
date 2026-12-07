class Referral {
  final int? id;
  final int patientId;
  final String doctorName;
  final String specialty;
  final String hospitalName;
  final String referralDate;
  final String followUpDate;
  final String reason;
  final String status;
  final String notes;

  Referral({
    this.id,
    required this.patientId,
    required this.doctorName,
    required this.specialty,
    required this.hospitalName,
    required this.referralDate,
    required this.followUpDate,
    required this.reason,
    this.status = 'Pending',
    this.notes = '',
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'patientId': patientId,
      'doctorName': doctorName,
      'specialty': specialty,
      'hospitalName': hospitalName,
      'referralDate': referralDate,
      'followUpDate': followUpDate,
      'reason': reason,
      'status': status,
      'notes': notes,
    };
  }

  factory Referral.fromMap(Map<String, dynamic> map) {
    return Referral(
      id: map['id'] as int?,
      patientId: map['patientId'] as int,
      doctorName: map['doctorName'] as String,
      specialty: map['specialty'] as String,
      hospitalName: map['hospitalName'] as String,
      referralDate: map['referralDate'] as String,
      followUpDate: map['followUpDate'] as String,
      reason: map['reason'] as String,
      status: map['status'] as String? ?? 'Pending',
      notes: map['notes'] as String? ?? '',
    );
  }
}
