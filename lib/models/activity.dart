class Activity {
  final int activityId;
  final String activityName;
  final String activityCategory;
  final String eligibilityStatus;
  final double creditValue;

  Activity({
    required this.activityId,
    required this.activityName,
    required this.activityCategory,
    required this.eligibilityStatus,
    required this.creditValue,
  });

  factory Activity.fromJson(Map<String, dynamic> json) {
    return Activity(
      activityId: json['activity_id'],
      activityName: json['activity_name'],
      activityCategory: json['activity_category'],
      eligibilityStatus: json['eligibility_status'],
      creditValue: double.parse(
        json['credit_value'].toString(),
      ),
    );
  }
}