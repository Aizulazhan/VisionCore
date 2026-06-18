class ValidationService {
  // Check credit hour limit
  static bool checkCreditHourLimit(
    int currentHours,
    int addHours,
    int maxHours,
  ) {
    return (currentHours + addHours) <= maxHours;
  }

  // Check schedule clash
  static bool checkScheduleClash(
    List<String> existingSchedules,
    String newSchedule,
  ) {
    return existingSchedules.contains(newSchedule);
  }

  // Check fee status
  static bool checkFeeStatus(String paymentStatus) {
    return paymentStatus == 'Paid';
  }

  // Check conduct status
  static bool checkConductStatus(String conductStatus) {
    return conductStatus == 'Cleared';
  }

  // Check if within registration period
  static bool checkRegistrationPeriod(DateTime start, DateTime end) {
    final now = DateTime.now();
    return now.isAfter(start) && now.isBefore(end);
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