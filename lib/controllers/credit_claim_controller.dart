import '../services/credit_claim_service.dart';
import '../services/validation_service.dart';

class CreditClaimController {
  final CreditClaimService _claimService =
      CreditClaimService();

  final ValidationService _validationService =
      ValidationService();

Future<Map<String, dynamic>> submitClaim({
  required int studentId,
  required int activityId,
  required double creditValue,
  required String eligibilityStatus,
  required String attendanceStatus,
}) async {

    if (!_validationService
        .validateActivitySelection(activityId)) {
      return {
        'success': false,
        'error': 'No activity selected',
      };
    }
if (!_validationService
    .validateAttendance(attendanceStatus)) {
  return {
    'success': false,
    'error': 'Attendance not verified',
  };
}
    if (!_validationService
        .validateEligibility(eligibilityStatus)) {
      return {
        'success': false,
        'error': 'Activity not eligible',
      };
    }

    return await _claimService.submitClaim(
      studentId: studentId,
      activityId: activityId,
      creditValue: creditValue,
    );
  }
}