class CreditClaim {
  final int claimId;
  final int studentId;
  final int activityId;
  final String claimStatus;
  final double creditValue;

  CreditClaim({
    required this.claimId,
    required this.studentId,
    required this.activityId,
    required this.claimStatus,
    required this.creditValue,
  });

  factory CreditClaim.fromJson(
    Map<String, dynamic> json,
  ) {
    return CreditClaim(
      claimId: json['claim_id'],
      studentId: json['student_id'],
      activityId: json['activity_id'],
      claimStatus: json['claim_status'],
      creditValue: double.parse(
        json['credit_value'].toString(),
      ),
    );
  }
}