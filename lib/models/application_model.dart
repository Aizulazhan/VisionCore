/// Model representing a student's registration application awaiting registrar approval.
class ApplicationModel {
  final String applicationId;
  final String studentId;
  final String studentName;
  final String studentMatricId;
  final String type; // 'subject' or 'curriculum'
  final String itemId;
  final String itemCode;
  final String itemName;
  final int credits;
  final String status; // 'pending', 'approved', 'rejected'
  final DateTime applicationDate;
  final DateTime? approvalDate;
  final String? approvalNotes;
  final String? schedule;
  final String? venue;
  final String? lecturer;

  ApplicationModel({
    required this.applicationId,
    required this.studentId,
    required this.studentName,
    required this.studentMatricId,
    required this.type,
    required this.itemId,
    required this.itemCode,
    required this.itemName,
    required this.credits,
    required this.status,
    required this.applicationDate,
    this.approvalDate,
    this.approvalNotes,
    this.schedule,
    this.venue,
    this.lecturer,
  });

  /// Factory to construct an ApplicationModel from a map.
  factory ApplicationModel.fromMap(Map<String, dynamic> map, String id) {
    DateTime parsedAppDate;
    if (map['applicationDate'] is String) {
      parsedAppDate =
          DateTime.tryParse(map['applicationDate']) ?? DateTime.now();
    } else if (map['applicationDate'] is int) {
      parsedAppDate = DateTime.fromMillisecondsSinceEpoch(
        map['applicationDate'],
      );
    } else {
      parsedAppDate = DateTime.now();
    }

    DateTime? parsedApprovalDate;
    if (map['approvalDate'] != null &&
        map['approvalDate'].toString().isNotEmpty) {
      if (map['approvalDate'] is String) {
        parsedApprovalDate = DateTime.tryParse(map['approvalDate']);
      } else if (map['approvalDate'] is int) {
        parsedApprovalDate = DateTime.fromMillisecondsSinceEpoch(
          map['approvalDate'],
        );
      }
    }

    return ApplicationModel(
      applicationId: id,
      studentId: map['studentId'] ?? '',
      studentName: map['studentName'] ?? '',
      studentMatricId: map['studentMatricId'] ?? '',
      type: map['type'] ?? 'subject',
      itemId: map['itemId'] ?? '',
      itemCode: map['itemCode'] ?? '',
      itemName: map['itemName'] ?? '',
      credits: map['credits'] is int
          ? map['credits']
          : int.tryParse(map['credits']?.toString() ?? '0') ?? 0,
      status: map['status'] ?? 'pending',
      applicationDate: parsedAppDate,
      approvalDate: parsedApprovalDate,
      approvalNotes: map['approvalNotes'],
      schedule: map['schedule'] ?? map['subjectSchedule'] ?? '',
      venue: map['venue'] ?? '',
      lecturer: map['lecturer'] ?? '',
    );
  }

  /// Convert to map for JSON serialization.
  Map<String, dynamic> toMap() {
    return {
      'studentId': studentId,
      'studentName': studentName,
      'studentMatricId': studentMatricId,
      'type': type,
      'itemId': itemId,
      'itemCode': itemCode,
      'itemName': itemName,
      'credits': credits,
      'status': status,
      'applicationDate': applicationDate.toIso8601String(),
      'approvalDate': approvalDate?.toIso8601String() ?? '',
      'approvalNotes': approvalNotes ?? '',
    };
  }
}
