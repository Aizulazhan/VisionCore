class Student {
  final int studentId;
  final String studentName;
  final String studentEmail;

  Student({
    required this.studentId,
    required this.studentName,
    required this.studentEmail,
  });

  factory Student.fromJson(
    Map<String, dynamic> json,
  ) {
    return Student(
      studentId: json['student_id'],
      studentName: json['student_name'],
      studentEmail: json['student_email'],
    );
  }
}