/// Model representing a subject registration record by a student.
class RegistrationModel {
  final String registrationId;
  final String studentId;
  final String subjectId;
  final String subjectCode;
  final String subjectName;
  final int creditHour;
  final String schedule;
  final DateTime registrationDate;
  final String status;

  RegistrationModel({
    required this.registrationId,
    required this.studentId,
    required this.subjectId,
    required this.subjectCode,
    required this.subjectName,
    required this.creditHour,
    required this.schedule,
    required this.registrationDate,
    this.status = 'registered',
  });

  /// Factory to construct a RegistrationModel from a map.
  factory RegistrationModel.fromMap(Map<String, dynamic> map, String id) {
    DateTime parsedDate;
    if (map['registrationDate'] is String) {
      parsedDate = DateTime.tryParse(map['registrationDate']) ?? DateTime.now();
    } else if (map['registrationDate'] is int) {
      parsedDate = DateTime.fromMillisecondsSinceEpoch(map['registrationDate']);
    } else {
      parsedDate = DateTime.now();
    }

    return RegistrationModel(
      registrationId: id,
      studentId: map['studentId'] ?? '',
      subjectId: map['subjectId'] ?? '',
      subjectCode: map['subjectCode'] ?? '',
      subjectName: map['subjectName'] ?? '',
      creditHour: map['creditHour'] is int
          ? map['creditHour']
          : int.tryParse(map['creditHour']?.toString() ?? '0') ?? 0,
      schedule: map['schedule'] ?? '',
      registrationDate: parsedDate,
      status: map['status'] ?? 'registered',
    );
  }

  /// Converts a RegistrationModel to a Map.
  Map<String, dynamic> toMap() {
    return {
      'registrationId': registrationId,
      'studentId': studentId,
      'subjectId': subjectId,
      'subjectCode': subjectCode,
      'subjectName': subjectName,
      'creditHour': creditHour,
      'schedule': schedule,
      'registrationDate': registrationDate.toIso8601String(),
      'status': status,
    };
  }
}
