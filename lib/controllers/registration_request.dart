import '../models/subject.dart';

class RegistrationRequest {
  final String studentId;
  final Subject subject;
  final String sectionId;

  RegistrationRequest({
    required this.studentId,
    required this.subject,
    this.sectionId = '',
  });
}
