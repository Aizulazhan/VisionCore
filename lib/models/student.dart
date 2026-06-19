class Student {
  final String studentId;
  final String studentName;
  final String studentEmail;
  final String programme;
  final String semester;
  final int totalCreditRegistered;
  final int maxCreditLimit;
  final String feeStatus;
  final String accountStatus;

  Student({
    required this.studentId,
    required this.studentName,
    required this.studentEmail,
    this.programme = '',
    this.semester = '',
    this.totalCreditRegistered = 0,
    this.maxCreditLimit = 20,
    this.feeStatus = 'Paid',
    this.accountStatus = 'Cleared',
  });

  factory Student.fromMap(Map<String, dynamic> map, {String? id}) {
    return Student(
      studentId: id ?? map['uid']?.toString() ?? '',
      studentName: map['name'] ?? '',
      studentEmail: map['email'] ?? '',
      programme: map['programme'] ?? '',
      semester: map['semester'] ?? '',
      totalCreditRegistered: map['totalCreditRegistered'] is int
          ? map['totalCreditRegistered']
          : int.tryParse(map['totalCreditRegistered']?.toString() ?? '0') ?? 0,
      maxCreditLimit: map['maxCreditLimit'] is int
          ? map['maxCreditLimit']
          : int.tryParse(map['maxCreditLimit']?.toString() ?? '20') ?? 20,
      feeStatus: map['feeStatus'] ?? map['statusFee'] ?? 'Paid',
      accountStatus: map['accountStatus'] ?? map['statusAdab'] ?? 'Cleared',
    );
  }
factory Student.fromJson(
  Map<String, dynamic> json,
) {
  return Student(
    studentId: json['student_id']?.toString() ?? '',
    studentName: json['student_name'] ?? '',
    studentEmail: json['student_email'] ?? '',
  );
}
  Map<String, dynamic> toMap() {
    return {
      'studentId': studentId,
      'studentName': studentName,
      'studentEmail': studentEmail,
      'programme': programme,
      'semester': semester,
      'totalCreditRegistered': totalCreditRegistered,
      'maxCreditLimit': maxCreditLimit,
      'feeStatus': feeStatus,
      'accountStatus': accountStatus,
    };
  }
}
