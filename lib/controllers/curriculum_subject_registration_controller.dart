import 'registration_request.dart';
import '../services/registration_service.dart';

class CurriculumSubjectRegistrationController {
  final RegistrationService registrationService;

  CurriculumSubjectRegistrationController({required this.registrationService});

  Future<String?> submitRegistration(RegistrationRequest request) async {
    return await registrationService.registerForSubject(
      request.studentId,
      request.subject,
    );
  }
}
