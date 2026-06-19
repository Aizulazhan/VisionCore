class Subject {
  final String subjectId;
  final String subjectCode;
  final String subjectName;
  final String subjectDescription;
  final int creditHour;
  final String prerequisite;
  final String lecturer;
  final String venue;
  final String schedule;
  final int totalSlot;
  final int availableSlot;
  final String subjectStatus;

  Subject({
    required this.subjectId,
    required this.subjectCode,
    required this.subjectName,
    this.subjectDescription = '',
    required this.creditHour,
    this.prerequisite = '',
    this.lecturer = '',
    this.venue = '',
    this.schedule = '',
    this.totalSlot = 0,
    required this.availableSlot,
    this.subjectStatus = 'active',
  });

  int get creditHours => creditHour;
  String get status => subjectStatus;

  factory Subject.fromMap(Map<String, dynamic> map, {String? id}) {
    return Subject(
      subjectId: id ?? map['subjectId']?.toString() ?? '',
      subjectCode: map['subjectCode'] ?? map['code'] ?? '',
      subjectName: map['subjectName'] ?? map['name'] ?? '',
      subjectDescription: map['subjectDescription'] ?? map['description'] ?? '',
      creditHour: map['creditHour'] is int
          ? map['creditHour']
          : int.tryParse(map['creditHour']?.toString() ?? '0') ?? 0,
      prerequisite: map['prerequisite'] ?? map['prerequisites'] ?? '',
      lecturer: map['lecturer'] ?? '',
      venue: map['venue'] ?? '',
      schedule: map['schedule'] ?? '',
      totalSlot: map['totalSlot'] is int
          ? map['totalSlot']
          : int.tryParse(map['totalSlot']?.toString() ?? '0') ?? 0,
      availableSlot: map['availableSlot'] is int
          ? map['availableSlot']
          : int.tryParse(map['availableSlot']?.toString() ?? '0') ?? 0,
      subjectStatus: map['subjectStatus'] ?? map['status'] ?? 'active',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'subjectId': subjectId,
      'subjectCode': subjectCode,
      'subjectName': subjectName,
      'subjectDescription': subjectDescription,
      'creditHour': creditHour,
      'prerequisite': prerequisite,
      'lecturer': lecturer,
      'venue': venue,
      'schedule': schedule,
      'totalSlot': totalSlot,
      'availableSlot': availableSlot,
      'subjectStatus': subjectStatus,
    };
  }
}

/// Compatibility model representing a simplified Subject mapping used across
/// the app. Kept here so callers can import a single file `subject.dart`.
class SubjectModel {
  final String subjectId;
  final String subjectCode;
  final String subjectName;
  final int creditHour;
  final String lecturer;
  final String venue;
  final String schedule;
  final int availableSlot;
  final String status;

  SubjectModel({
    required this.subjectId,
    required this.subjectCode,
    required this.subjectName,
    required this.creditHour,
    required this.lecturer,
    required this.venue,
    required this.schedule,
    required this.availableSlot,
    required this.status,
  });

  factory SubjectModel.fromMap(Map<String, dynamic> map, String id) {
    return SubjectModel(
      subjectId: id,
      subjectCode: map['subjectCode'] ?? '',
      subjectName: map['subjectName'] ?? '',
      creditHour: map['creditHour'] is int
          ? map['creditHour']
          : int.tryParse(map['creditHour']?.toString() ?? '0') ?? 0,
      lecturer: map['lecturer'] ?? '',
      venue: map['venue'] ?? '',
      schedule: map['schedule'] ?? '',
      availableSlot: map['availableSlot'] is int
          ? map['availableSlot']
          : int.tryParse(map['availableSlot']?.toString() ?? '0') ?? 0,
      status: map['status'] ?? 'active',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'subjectId': subjectId,
      'subjectCode': subjectCode,
      'subjectName': subjectName,
      'creditHour': creditHour,
      'lecturer': lecturer,
      'venue': venue,
      'schedule': schedule,
      'availableSlot': availableSlot,
      'status': status,
    };
  }
}
