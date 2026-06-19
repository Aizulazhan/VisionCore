class Attendance {
  final int attendanceId;
  final int studentId;
  final int activityId;
  final String attendanceStatus;

  Attendance({
    required this.attendanceId,
    required this.studentId,
    required this.activityId,
    required this.attendanceStatus,
  });

  factory Attendance.fromJson(
    Map<String, dynamic> json,
  ) {
    return Attendance(
      attendanceId: json['attendance_id'],
      studentId: json['student_id'],
      activityId: json['activity_id'],
      attendanceStatus:
          json['attendance_status'],
    );
  }
}