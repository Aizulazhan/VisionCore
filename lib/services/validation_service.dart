class ValidationService {

  bool validateActivitySelection(
      int? activityId) {
    return activityId != null;
  }

  bool validateEligibility(
      String eligibilityStatus) {
    return eligibilityStatus == 'Eligible';
  }

  bool validateAttendance(
      String attendanceStatus) {
    return attendanceStatus == 'Verified';
  }
}