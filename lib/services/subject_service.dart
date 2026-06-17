import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../models/subject.dart';
import '../models/subject_model.dart';
import '../models/registration.dart';
import '../models/registration_model.dart';
import '../models/user_model.dart';
import 'registration_service.dart';
import 'api_config.dart';

/// Compatibility wrapper that exposes the legacy SubjectService API while
/// delegating actual backend operations to RegistrationService.
class SubjectService extends ChangeNotifier {
  RegistrationService _registrationService;

  SubjectService(this._registrationService) {
    _registrationService.addListener(_onRegistrationServiceChanged);
  }

  void updateRegistrationService(RegistrationService newService) {
    if (_registrationService == newService) return;
    _registrationService.removeListener(_onRegistrationServiceChanged);
    _registrationService = newService;
    _registrationService.addListener(_onRegistrationServiceChanged);
    notifyListeners();
  }

  void _onRegistrationServiceChanged() {
    notifyListeners();
  }

  @override
  void dispose() {
    _registrationService.removeListener(_onRegistrationServiceChanged);
    super.dispose();
  }

  bool get isMockMode => _registrationService.isMockMode;
  bool get isLoading => _registrationService.isLoading;

  void setLoading(bool loading) => _registrationService.setLoading(loading);

  Stream<List<SubjectModel>> getAvailableSubjectsStream() {
    return _registrationService.getAvailableSubjectsStream().map(
      _toSubjectModelList,
    );
  }

  Stream<List<SubjectModel>> getAvailableCurriculumsStream() {
    return _registrationService.getAvailableCurriculumsStream().map(
      _toSubjectModelList,
    );
  }

  Stream<List<RegistrationModel>> getRegisteredSubjectsStream(
    String studentId,
  ) {
    return _registrationService
        .getRegisteredSubjectsStream(studentId)
        .map(_toRegistrationModelList);
  }

  Stream<List<UserModel>> getAllStudentsStream() {
    return _registrationService.getAllStudentsStream();
  }

  Future<String?> registerForSubject(String studentId, SubjectModel subject) {
    return _registrationService.registerForSubject(
      studentId,
      _toSubject(subject),
    );
  }

  Future<String?> dropSubject(String registrationId, String subjectId) {
    return _registrationService.dropSubject(registrationId, subjectId);
  }

  Future<void> seedInitialSubjects() async {
    await _registrationService.seedInitialSubjects();
  }

  Future<String?> addSubject(SubjectModel subject, {String type = 'subject'}) {
    return _registrationService.addSubject(_toSubject(subject), type: type);
  }

  Future<String?> deleteSubject(String subjectId) {
    return _registrationService.deleteSubject(subjectId);
  }

<<<<<<< HEAD
  // ==================== Registration ====================

  /// Register student for a subject.
  Future<String?> registerForSubject(
  String studentId,
  SubjectModel subject,
  int sectionId,
  int labId,
) async {
    setLoading(true);
    try {
      final response = await http.post(
        Uri.parse('${ApiConfig.baseUrl}/register_subject.php'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'studentId': studentId,
          'subjectId': subject.subjectId,
          'sectionId': sectionId,
          'labId': labId,
        }),
      );

      if (response.statusCode != 200) {
        setLoading(false);
        return 'Server returned error status ${response.statusCode} while registering subject.';
      }

      final Map<String, dynamic> data = json.decode(response.body);
      setLoading(false);

      if (data['status'] == 'success') {
        await _fetchSubjects();
        await _fetchRegistrations(studentId);
        return null;
      } else {
        return data['message'] ?? 'Failed to register for subject.';
      }
    } catch (e) {
      setLoading(false);
      return 'Connection error: $e';
    }
=======
  Future<String?> toggleSubjectStatus(String subjectId, String currentStatus) {
    return _registrationService.toggleSubjectStatus(subjectId, currentStatus);
>>>>>>> 56e080852e745ae8004b808672bd42654703fae1
  }

  Future<String?> updateStudentConduct(String uid, String status) {
    return _registrationService.updateStudentConduct(uid, status);
  }

  Future<String?> updateStudentFees(String uid, String status) {
    return _registrationService.updateStudentFees(uid, status);
  }

  Subject _toSubject(SubjectModel model) {
    return Subject(
      subjectId: model.subjectId,
      subjectCode: model.subjectCode,
      subjectName: model.subjectName,
      creditHour: model.creditHour,
      lecturer: model.lecturer,
      venue: model.venue,
      schedule: model.schedule,
      totalSlot: model.availableSlot,
      availableSlot: model.availableSlot,
      subjectStatus: model.status,
    );
  }

  SubjectModel _toSubjectModel(Subject subject) {
    return SubjectModel(
      subjectId: subject.subjectId,
      subjectCode: subject.subjectCode,
      subjectName: subject.subjectName,
      creditHour: subject.creditHour,
      lecturer: subject.lecturer,
      venue: subject.venue,
      schedule: subject.schedule,
      availableSlot: subject.availableSlot,
      status: subject.status,
    );
  }

  List<SubjectModel> _toSubjectModelList(List<Subject> subjects) {
    return subjects.map(_toSubjectModel).toList();
  }

  RegistrationModel _toRegistrationModel(Registration registration) {
    return RegistrationModel(
      registrationId: registration.registrationId,
      studentId: registration.studentId,
      subjectId: registration.subjectId,
      subjectCode: registration.subjectCode,
      subjectName: registration.subjectName,
      creditHour: registration.creditHours,
      schedule: registration.schedule,
      registrationDate: registration.registrationDate,
      status: registration.registrationStatus,
    );
  }

  List<RegistrationModel> _toRegistrationModelList(
    List<Registration> registrations,
  ) {
    return registrations.map(_toRegistrationModel).toList();
  }

  Future<List<dynamic>> getLabs(int sectionId) async {
    try {
      final response = await http.get(
        Uri.parse('${ApiConfig.baseUrl}/get_labs.php?sectionId=$sectionId'),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        if (data['status'] == 'success') {
          return data['labs'] ?? [];
        }
      }

      return [];
    } catch (e) {
      debugPrint('Error loading labs: $e');
      return [];
    }
  }

  Future<List<dynamic>> getSections(String subjectId) async {
    try {
      final response = await http.get(
        Uri.parse('${ApiConfig.baseUrl}/get_sections.php?subjectId=$subjectId'),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        if (data['status'] == 'success') {
          return data['sections'] ?? [];
        }
      }

      return [];
    } catch (e) {
      debugPrint('Error loading sections: $e');
      return [];
    }
  }
}
