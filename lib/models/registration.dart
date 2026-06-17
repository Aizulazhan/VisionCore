class Registration {
  final String registrationId;
  final String studentId;
  final String subjectId;
  final String sectionId;
  final String subjectCode;
  final String subjectName;
  final int creditHours;
  final String schedule;
  final DateTime registrationDate;
  final String registrationStatus;
  final String failureReason;

  Registration({
    required this.registrationId,
    required this.studentId,
    required this.subjectId,
    this.sectionId = '',
    required this.subjectCode,
    required this.subjectName,
    required this.creditHours,
    this.schedule = '',
    required this.registrationDate,
    this.registrationStatus = 'registered',
    this.failureReason = '',
  });

  factory Registration.fromMap(Map<String, dynamic> map, {String? id}) {
    DateTime parsedDate;
    if (map['registrationDate'] is String) {
      parsedDate = DateTime.tryParse(map['registrationDate']) ?? DateTime.now();
    } else if (map['registrationDate'] is int) {
      parsedDate = DateTime.fromMillisecondsSinceEpoch(map['registrationDate']);
    } else {
      parsedDate = DateTime.now();
    }

    return Registration(
      registrationId: id ?? map['registrationId']?.toString() ?? '',
      studentId: map['studentId'] ?? '',
      subjectId: map['subjectId'] ?? '',
      sectionId: map['sectionId'] ?? '',
      subjectCode: map['subjectCode'] ?? '',
      subjectName: map['subjectName'] ?? '',
      creditHours: map['creditHours'] is int
          ? map['creditHours']
          : int.tryParse(map['creditHours']?.toString() ?? '0') ?? 0,
      schedule: map['schedule'] ?? map['subjectSchedule'] ?? '',
      registrationDate: parsedDate,
      registrationStatus:
          map['registrationStatus'] ?? map['status'] ?? 'registered',
      failureReason: map['failureReason'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'registrationId': registrationId,
      'studentId': studentId,
      'subjectId': subjectId,
      'sectionId': sectionId,
      'subjectCode': subjectCode,
      'subjectName': subjectName,
      'creditHours': creditHours,
      'schedule': schedule,
      'registrationDate': registrationDate.toIso8601String(),
      'registrationStatus': registrationStatus,
      'failureReason': failureReason,
    };
  }
}
