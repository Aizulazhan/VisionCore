/// Model representing an academic subject in the VisionCore system.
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

  /// Factory to construct a SubjectModel from a Firestore map.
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

  /// Converts a SubjectModel to a Map for Firestore storage.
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
