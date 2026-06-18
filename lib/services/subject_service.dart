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

  Future<String?> dropSubject(String registrationId, [String? subjectId]) async {
    try {
      final response = await http.post(
        Uri.parse('${ApiConfig.baseUrl}/drop_subject.php'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'registrationId': registrationId}), // ← tukar registration_id ke registrationId
      );
      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);
        if (json['status'] == 'success') return null; // ← tukar success==true ke status=='success'
        return json['message'] ?? 'Failed to drop subject';
      }
      return 'HTTP ${response.statusCode}';
    } catch (e) {
      return e.toString();
    }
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

  // ==================== Registration ====================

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
          'subjectId': subject.subjectId,  // pastikan ini String, bukan int
          'sectionId': sectionId,
          'labId': labId,
        }),
      );

      if (response.statusCode != 200) {
        setLoading(false);
        // ← ambil message dari PHP terus
        final Map<String, dynamic> data = json.decode(response.body);
        return data['message'] ?? 'Server returned error status ${response.statusCode}';
      }

      final Map<String, dynamic> data = json.decode(response.body);
      setLoading(false);

      if (data['status'] == 'success') {
        return null;
      }
      return data['message'] ?? 'Registration failed';
    } catch (e) {
      setLoading(false);
      return 'Connection error: $e';
    }
    return null;
  }

  Future<String?> toggleSubjectStatus(
    String subjectId,
    String currentStatus,
  ) {
    return _registrationService.toggleSubjectStatus(
      subjectId,
      currentStatus,
    );
  }
  Future<String?> updateStudentConduct(
    String uid,
    String status,
  ) {
    return _registrationService.updateStudentConduct(
      uid,
      status,
    );
  }

  Future<String?> updateStudentFees(
    String uid,
    String status,
  ) {
    return _registrationService.updateStudentFees(
      uid,
      status,
    );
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
      availableSlot: model.availableSlot,
      totalSlot: model.availableSlot,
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

  List<SubjectModel> _toSubjectModelList(
    List<Subject> subjects,
  ) {
    return subjects.map(_toSubjectModel).toList();
  }

  RegistrationModel _toRegistrationModel(
    Registration registration,
  ) {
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
    return registrations
        .map(_toRegistrationModel)
        .toList();
  }

  // Get registrations untuk student
  Future<List<dynamic>> getRegistrations(String studentId) async {
    try {
      final response = await http.get(
        Uri.parse(
          '${ApiConfig.baseUrl}/get_registrations.php'
          '?studentId=$studentId',
        ),
      );
      if (response.statusCode == 200) {
        final jsonData = jsonDecode(response.body);
        // PHP return "success" dan "data"
        if (jsonData['success'] == true) {
          return jsonData['data'] as List<dynamic>;
        }
        throw Exception('Failed to fetch registrations');
      }
      throw Exception('HTTP ${response.statusCode}');
    } catch (e) {
      debugPrint('Error fetching registrations: $e');
      rethrow;
    }
  }

  // Get sections untuk subject
  Future<List<dynamic>> getSections(String subjectId) async {
    try {
      final response = await http.get(
        Uri.parse(
          '${ApiConfig.baseUrl}/get_sections.php'
          '?subjectId=$subjectId',  // ← tukar subject_id ke subjectId
        ),
      );
      if (response.statusCode == 200) {
        final jsonData = jsonDecode(response.body);
        // PHP return "status" dan "sections"
        if (jsonData['status'] == 'success') {
          return jsonData['sections'] as List<dynamic>;
        }
        throw Exception(jsonData['message'] ?? 'Failed to fetch sections');
      }
      throw Exception('HTTP ${response.statusCode}');
    } catch (e) {
      debugPrint('Error fetching sections: $e');
      rethrow;
    }
  }

  // Get labs untuk section
  Future<List<dynamic>> getLabs(int sectionId) async {
    try {
      final response = await http.get(
        Uri.parse(
          '${ApiConfig.baseUrl}/get_labs.php'
          '?sectionId=$sectionId',  // ← tukar section_id ke sectionId
        ),
      );
      if (response.statusCode == 200) {
        final jsonData = jsonDecode(response.body);
        // PHP return "status" dan "labs"
        if (jsonData['status'] == 'success') {
          return jsonData['labs'] as List<dynamic>;
        }
        throw Exception(jsonData['message'] ?? 'Failed to fetch labs');
      }
      throw Exception('HTTP ${response.statusCode}');
    } catch (e) {
      debugPrint('Error fetching labs: $e');
      rethrow;
    }
  }
}