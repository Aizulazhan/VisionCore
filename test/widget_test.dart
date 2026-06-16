import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:firstproject/models/user_model.dart';
import 'package:firstproject/models/subject_model.dart';
import 'package:firstproject/models/registration_model.dart';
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
  group('VisionCore Unit Tests - Model Mappings & Validation', () {
    test('UserModel mapping correctly converts from map', () {
      final userMap = {
        'name': 'Ahmad Fauzi',
        'matricId': 'CB21045',
        'email': 'ahmadfauzi@student.umpsa.edu.my',
        'programme':
            'Bachelor of Computer Science (Software Engineering) with Honors',
        'role': 'student',
        'statusAdab': 'Cleared',
        'statusFee': 'Paid',
      };

      final user = UserModel.fromMap(userMap, 'mock_uid_123');

      expect(user.uid, 'mock_uid_123');
      expect(user.name, 'Ahmad Fauzi');
      expect(user.matricId, 'CB21045');
      expect(user.email, 'ahmadfauzi@student.umpsa.edu.my');
      expect(user.role, 'student');
      expect(user.statusAdab, 'Cleared');
      expect(user.statusFee, 'Paid');
    });

    test('SubjectModel mapping correctly parses int credit hours', () {
      final subjectMap = {
        'subjectCode': 'SE3103',
        'subjectName': 'Mobile Application Development',
        'creditHour': 3,
        'lecturer': 'Dr. Ahmad Rizal',
        'venue': 'Lab Web & Mobile, FK',
        'schedule': 'Monday 8:00 AM - 11:00 AM',
        'availableSlot': 45,
        'status': 'active',
      };

      final subject = SubjectModel.fromMap(subjectMap, 'mock_subject_123');

      expect(subject.subjectId, 'mock_subject_123');
      expect(subject.subjectCode, 'SE3103');
      expect(subject.creditHour, 3);
      expect(subject.availableSlot, 45);
      expect(subject.status, 'active');
    });

    test('RegistrationModel parses mapped dynamic entries', () {
      final regMap = {
        'studentId': 'mock_uid_123',
        'subjectId': 'mock_subject_123',
        'subjectCode': 'SE3103',
        'subjectName': 'Mobile Application Development',
        'creditHour': 3,
        'schedule': 'Monday 8:00 AM - 11:00 AM',
        'status': 'registered',
      };

      final reg = RegistrationModel.fromMap(regMap, 'mock_reg_123');

      expect(reg.registrationId, 'mock_reg_123');
      expect(reg.studentId, 'mock_uid_123');
      expect(reg.subjectId, 'mock_subject_123');
      expect(reg.creditHour, 3);
      expect(reg.status, 'registered');
    });
  });

  group('VisionCore Widget Tests', () {
    testWidgets('App displays Login screen elements within Fake contexts', (
      WidgetTester tester,
    ) async {
      final fakeAuth = FakeAuthService();
      final fakeSubject = FakeSubjectService();

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<AuthService>.value(value: fakeAuth),
            ChangeNotifierProvider<SubjectService>.value(value: fakeSubject),
          ],
          child: const MaterialApp(home: LoginScreen()),
        ),
      );

      expect(find.text('Sign In'), findsOneWidget);
      expect(find.text('Matric / Staff ID'), findsOneWidget);
      expect(find.text('Password'), findsOneWidget);
    });
  });
}
