class ValidationService {
  bool validateActivitySelection(int? activityId) {
    return activityId != null;
  }

  bool validateEligibility(String eligibilityStatus) {
    return eligibilityStatus == 'Eligible';
  }

  bool validateAttendance(String attendanceStatus) {
    return attendanceStatus == 'Verified';
  }

  bool isWithinRegistrationPeriod(RegistrationPeriod period) {
    final now = DateTime.now();
    return now.isAfter(period.startDate) &&
        now.isBefore(period.endDate);
  }

  // Check fee status
  static bool checkFeeStatus(String paymentStatus) {
    return paymentStatus == 'Paid';
  }

  bool isWithinCreditLimit(
    Student student,
    int requestedCredits,
  ) {
    return student.totalCreditRegistered +
            requestedCredits <=
        student.maxCreditLimit;
  }

  // Validate section selected
  static String? validateSectionSelection(
    Map<String, dynamic>? section,
    Map<String, dynamic>? lab,
  ) {
    if (section == null) return 'Please select a lecture section';
    if (lab == null) return 'Please select a lab section';
    return null;
  }
}