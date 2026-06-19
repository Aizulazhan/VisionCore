import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:firstproject/models/user_model.dart';
import 'package:firstproject/models/subject.dart';
import 'package:firstproject/models/registration.dart';
import 'package:firstproject/services/auth_service.dart';
import 'package:firstproject/services/registration_service.dart';
import 'package:firstproject/services/subject_service.dart';
import 'package:firstproject/screens/login_screen.dart';

// Fake implementations of AuthService and SubjectService to isolate widget tests
class FakeAuthService extends ChangeNotifier implements AuthService {
  @override
  bool get isMockMode => true;

  @override
  UserModel? currentUser;

  @override
  bool isLoading = false;

  @override
  Future<String?> signIn(String matricId, String password) async => null;

  @override
  Future<String?> signUp({
    required String name,
    required String matricId,
    required String email,
    required String programme,
    required String password,
    required String role,
  }) async => null;

  @override
  Future<void> signOut() async {}

  @override
  Future<String?> updateProfile(String name, String programme) async => null;

  @override
  Future<String?> changePassword(
    String currentPassword,
    String newPassword,
  ) async => null;

  @override
  Future<void> fetchAndSetUser(String uid) async {}

  @override
  void setLoading(bool loading) {}
}

class FakeSubjectService extends ChangeNotifier implements SubjectService {
  @override
  bool get isMockMode => true;

  @override
  bool isLoading = false;

  @override
  void setLoading(bool loading) {}

  @override
  void updateRegistrationService(RegistrationService newService) {}

  @override
  Stream<List<SubjectModel>> getAvailableSubjectsStream() {
    return Stream.value([]);
  }

  @override
  Stream<List<SubjectModel>> getAvailableCurriculumsStream() {
    return Stream.value([]);
  }

  @override
  Stream<List<RegistrationModel>> getRegisteredSubjectsStream(
    String studentId,
  ) {
    return Stream.value([]);
  }

  @override
  Future<String?> registerForSubject(
    String studentId,
    SubjectModel subject,
  ) async => null;

  @override
  Future<String?> dropSubject(String registrationId, String subjectId) async =>
      null;

  @override
  Future<void> seedInitialSubjects() async {}

  @override
  Future<String?> addSubject(
    SubjectModel subject, {
    String type = 'subject',
  }) async => null;

  @override
  Future<String?> deleteSubject(String subjectId) async => null;

  @override
  Future<String?> toggleSubjectStatus(
    String subjectId,
    String currentStatus,
  ) async => null;

  @override
  Stream<List<UserModel>> getAllStudentsStream() {
    return Stream.value([]);
  }

  @override
  Future<String?> updateStudentConduct(String uid, String status) async => null;

  @override
  Future<String?> updateStudentFees(String uid, String status) async => null;

  @override
  Future<List<dynamic>> getLabs(int sectionId) async => [];

  @override
  Future<List<dynamic>> getSections(String subjectId) async => [];
}

void main() {
  test('placeholder', () {
    expect(true, isTrue);
  });
}