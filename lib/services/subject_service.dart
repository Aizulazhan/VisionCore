import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../models/subject_model.dart';
import '../models/registration_model.dart';
import '../models/user_model.dart';
import 'api_config.dart';

/// Service handling subjects and registrations via local PHP API / MySQL.
class SubjectService with ChangeNotifier {
  final bool isMockMode;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  // Stream controllers for UI reactivity
  final StreamController<List<SubjectModel>> _subjectsController =
      StreamController<List<SubjectModel>>.broadcast();
  final StreamController<List<SubjectModel>> _curriculumsController =
      StreamController<List<SubjectModel>>.broadcast();
  final StreamController<List<RegistrationModel>> _regsController =
      StreamController<List<RegistrationModel>>.broadcast();
  final StreamController<List<UserModel>> _studentsController =
      StreamController<List<UserModel>>.broadcast();

  // In-memory cache for registrations across students to serve streams properly
  final List<RegistrationModel> _cachedRegistrations = [];

  SubjectService({this.isMockMode = false}) {
    debugPrint('SubjectService initialized. Local Mock Mode: $isMockMode');
  }

  void setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  // ==================== Streams ====================

  /// Stream of all subjects.
  Stream<List<SubjectModel>> getAvailableSubjectsStream() {
    _fetchSubjects();
    return _subjectsController.stream;
  }

  /// Stream of all curriculum offerings (co-curriculum)
  Stream<List<SubjectModel>> getAvailableCurriculumsStream() {
    _fetchCurriculums();
    return _curriculumsController.stream;
  }

  /// Stream of registered subjects for a specific student.
  Stream<List<RegistrationModel>> getRegisteredSubjectsStream(
    String studentId,
  ) {
    _fetchRegistrations(studentId);
    return _regsController.stream.map((list) {
      return list
          .where((r) => r.studentId == studentId && r.status == 'registered')
          .toList();
    });
  }

  /// Stream of all students (for Pusat Adab and Treasury dashboards).
  Stream<List<UserModel>> getAllStudentsStream() {
    _fetchStudents();
    return _studentsController.stream;
  }

  // ==================== Async Fetch Handlers ====================

  Future<void> _fetchSubjects() async {
    try {
      final response = await http.get(
        Uri.parse('${ApiConfig.baseUrl}/get_subjects.php'),
      );
      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        if (data['status'] == 'success') {
          final List<dynamic> list = data['subjects'] ?? [];
          final subjects = list
              .map(
                (item) => SubjectModel.fromMap(
                  item as Map<String, dynamic>,
                  item['subjectId'],
                ),
              )
              .toList();
          _subjectsController.add(subjects);
        }
      } else {
        debugPrint(
          'Failed to fetch subjects. Server returned status: ${response.statusCode}',
        );
      }
    } catch (e) {
      debugPrint('Error fetching subjects: $e');
    }
  }

  Future<void> _fetchCurriculums() async {
    try {
      final response = await http.get(
        Uri.parse('${ApiConfig.baseUrl}/get_curriculums.php'),
      );
      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        if (data['status'] == 'success') {
          final List<dynamic> list = data['subjects'] ?? [];
          final subjects = list
              .map(
                (item) => SubjectModel.fromMap(
                  item as Map<String, dynamic>,
                  item['subjectId'],
                ),
              )
              .toList();
          _curriculumsController.add(subjects);
        }
      } else {
        debugPrint(
          'Failed to fetch curriculums. Server returned status: ${response.statusCode}',
        );
      }
    } catch (e) {
      debugPrint('Error fetching curriculums: $e');
    }
  }

  Future<void> _fetchRegistrations(String studentId) async {
    try {
      final response = await http.get(
        Uri.parse(
          '${ApiConfig.baseUrl}/get_registrations.php?studentId=$studentId',
        ),
      );
      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        if (data['status'] == 'success') {
          final List<dynamic> list = data['registrations'] ?? [];
          final regs = list
              .map(
                (item) => RegistrationModel.fromMap(
                  item as Map<String, dynamic>,
                  item['registrationId'],
                ),
              )
              .toList();

          _cachedRegistrations.removeWhere((r) => r.studentId == studentId);
          _cachedRegistrations.addAll(regs);
          _regsController.add(List.from(_cachedRegistrations));
        }
      } else {
        debugPrint(
          'Failed to fetch registrations. Server returned status: ${response.statusCode}',
        );
      }
    } catch (e) {
      debugPrint('Error fetching registrations: $e');
    }
  }

  Future<void> _fetchStudents() async {
    try {
      final response = await http.get(
        Uri.parse('${ApiConfig.baseUrl}/get_students.php'),
      );
      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        if (data['status'] == 'success') {
          final List<dynamic> list = data['students'] ?? [];
          final students = list
              .map(
                (item) => UserModel.fromMap(
                  item as Map<String, dynamic>,
                  item['uid'],
                ),
              )
              .toList();
          _studentsController.add(students);
        }
      } else {
        debugPrint(
          'Failed to fetch students. Server returned status: ${response.statusCode}',
        );
      }
    } catch (e) {
      debugPrint('Error fetching students: $e');
    }
  }

  Future<List<dynamic>> getSections(String subjectId) async {
    try {
      final response = await http.get(
        Uri.parse(
          '${ApiConfig.baseUrl}/get_sections.php?subjectId=$subjectId',
        ),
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
  }

  /// Drop a subject registration.
  Future<String?> dropSubject(String registrationId, String subjectId) async {
    setLoading(true);
    try {
      final response = await http.post(
        Uri.parse('${ApiConfig.baseUrl}/drop_subject.php'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'registrationId': registrationId,
          'subjectId': subjectId,
        }),
      );

      if (response.statusCode != 200) {
        setLoading(false);
        return 'Server returned error status ${response.statusCode} while dropping subject.';
      }

      final Map<String, dynamic> data = json.decode(response.body);
      setLoading(false);

      if (data['status'] == 'success') {
        final studentId = registrationId.split('_').first;
        await _fetchSubjects();
        await _fetchRegistrations(studentId);
        return null;
      } else {
        return data['message'] ?? 'Failed to drop subject.';
      }
    } catch (e) {
      setLoading(false);
      return 'Connection error: $e';
    }
  }

  // Seeding Compatibility Stub
  Future<void> seedInitialSubjects() async {}

  // ==================== Registrar Methods ====================

  Future<String?> addSubject(
    SubjectModel subject, {
    String type = 'subject',
  }) async {
    setLoading(true);
    try {
      final response = await http.post(
        Uri.parse('${ApiConfig.baseUrl}/add_subject.php'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'subjectCode': subject.subjectCode.trim().toUpperCase(),
          'subjectName': subject.subjectName.trim(),
          'creditHour': subject.creditHour,
          'lecturer': subject.lecturer.trim(),
          'venue': subject.venue.trim(),
          'schedule': subject.schedule.trim(),
          'availableSlot': subject.availableSlot,
          'type': type,
        }),
      );

      if (response.statusCode != 200) {
        setLoading(false);
        return 'Server returned error status ${response.statusCode} while adding subject.';
      }

      final Map<String, dynamic> data = json.decode(response.body);
      setLoading(false);

      if (data['status'] == 'success') {
        if (type == 'curriculum') {
          await _fetchCurriculums();
        } else {
          await _fetchSubjects();
        }
        return null;
      } else {
        return data['message'] ?? 'Failed to add subject.';
      }
    } catch (e) {
      setLoading(false);
      return 'Connection error: $e';
    }
  }

  Future<String?> deleteSubject(String subjectId) async {
    setLoading(true);
    try {
      final response = await http.post(
        Uri.parse('${ApiConfig.baseUrl}/delete_subject.php'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'subjectId': subjectId}),
      );

      if (response.statusCode != 200) {
        setLoading(false);
        return 'Server returned error status ${response.statusCode} while deleting subject.';
      }

      final Map<String, dynamic> data = json.decode(response.body);
      setLoading(false);

      if (data['status'] == 'success') {
        await _fetchSubjects();
        return null;
      } else {
        return data['message'] ?? 'Failed to delete subject.';
      }
    } catch (e) {
      setLoading(false);
      return 'Connection error: $e';
    }
  }

  Future<String?> toggleSubjectStatus(
    String subjectId,
    String currentStatus,
  ) async {
    setLoading(true);
    try {
      final response = await http.post(
        Uri.parse('${ApiConfig.baseUrl}/toggle_subject_status.php'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'subjectId': subjectId,
          'currentStatus': currentStatus,
        }),
      );

      if (response.statusCode != 200) {
        setLoading(false);
        return 'Server returned error status ${response.statusCode} while toggling subject status.';
      }

      final Map<String, dynamic> data = json.decode(response.body);
      setLoading(false);

      if (data['status'] == 'success') {
        await _fetchSubjects();
        return null;
      } else {
        return data['message'] ?? 'Failed to toggle subject status.';
      }
    } catch (e) {
      setLoading(false);
      return 'Connection error: $e';
    }
  }

  // ==================== Pusat Adab & Treasury ====================

  Future<String?> updateStudentConduct(String uid, String status) async {
    setLoading(true);
    try {
      final response = await http.post(
        Uri.parse('${ApiConfig.baseUrl}/update_conduct.php'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'uid': uid, 'status': status}),
      );

      if (response.statusCode != 200) {
        setLoading(false);
        return 'Server returned error status ${response.statusCode} while updating conduct status.';
      }

      final Map<String, dynamic> data = json.decode(response.body);
      setLoading(false);

      if (data['status'] == 'success') {
        await _fetchStudents();
        return null;
      } else {
        return data['message'] ?? 'Failed to update conduct status.';
      }
    } catch (e) {
      setLoading(false);
      return 'Connection error: $e';
    }
  }

  Future<String?> updateStudentFees(String uid, String status) async {
    setLoading(true);
    try {
      final response = await http.post(
        Uri.parse('${ApiConfig.baseUrl}/update_fees.php'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'uid': uid, 'status': status}),
      );

      if (response.statusCode != 200) {
        setLoading(false);
        return 'Server returned error status ${response.statusCode} while updating fee status.';
      }

      final Map<String, dynamic> data = json.decode(response.body);
      setLoading(false);

      if (data['status'] == 'success') {
        await _fetchStudents();
        return null;
      } else {
        return data['message'] ?? 'Failed to update payment status.';
      }
    } catch (e) {
      setLoading(false);
      return 'Connection error: $e';
    }
  }

  Future<List<dynamic>> getLabs(int sectionId) async {
    try {
      final response = await http.get(
        Uri.parse(
          '${ApiConfig.baseUrl}/get_labs.php?sectionId=$sectionId',
        ),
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
}
