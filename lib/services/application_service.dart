import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../models/application_model.dart';
import 'api_config.dart';

class ApplicationService extends ChangeNotifier {
  final String _baseUrl = ApiConfig.baseUrl;

  /// Get pending subject applications
  Future<List<ApplicationModel>> getPendingSubjectApplications() async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/subject_applications.php?action=get_pending'),
      );
      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);
        if (json['success']) {
          final applications = (json['data'] as List)
              .map(
                (item) => ApplicationModel.fromMap(
                  item as Map<String, dynamic>,
                  item['applicationId']?.toString() ?? '',
                ),
              )
              .toList();
          return applications
              .map(
                (a) => ApplicationModel(
                  applicationId: a.applicationId,
                  studentId: a.studentId,
                  studentName: a.studentName,
                  studentMatricId: a.studentMatricId,
                  type: 'subject',
                  itemId: a.itemId,
                  itemCode: a.itemCode,
                  itemName: a.itemName,
                  credits: a.credits,
                  status: a.status,
                  applicationDate: a.applicationDate,
                  approvalDate: a.approvalDate,
                  approvalNotes: a.approvalNotes,
                ),
              )
              .toList();
        }
      }
      throw Exception('Failed to fetch subject applications');
    } catch (e) {
      rethrow;
    }
  }

  /// Get pending curriculum applications
  Future<List<ApplicationModel>> getPendingCurriculumApplications() async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/curriculum_applications.php?action=get_pending'),
      );
      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);
        if (json['success']) {
          final applications = (json['data'] as List)
              .map(
                (item) => ApplicationModel.fromMap(
                  item as Map<String, dynamic>,
                  item['applicationId']?.toString() ?? '',
                ),
              )
              .toList();
          return applications
              .map(
                (a) => ApplicationModel(
                  applicationId: a.applicationId,
                  studentId: a.studentId,
                  studentName: a.studentName,
                  studentMatricId: a.studentMatricId,
                  type: 'curriculum',
                  itemId: a.itemId,
                  itemCode: a.itemCode,
                  itemName: a.itemName,
                  credits: a.credits,
                  status: a.status,
                  applicationDate: a.applicationDate,
                  approvalDate: a.approvalDate,
                  approvalNotes: a.approvalNotes,
                ),
              )
              .toList();
        }
      }
      throw Exception('Failed to fetch curriculum applications');
    } catch (e) {
      rethrow;
    }
  }

  Future<List<ApplicationModel>> getMyCurriculumApplications(
    String studentId,
  ) async {
    try {
      final response = await http.get(
        Uri.parse(
          '$_baseUrl/curriculum_applications.php?action=get_by_student&studentId=$studentId',
        ),
      );
      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);
        if (json['success']) {
          final applications = (json['data'] as List)
              .map(
                (item) => ApplicationModel.fromMap(
                  item as Map<String, dynamic>,
                  item['applicationId']?.toString() ?? '',
                ),
              )
              .toList();
          return applications
              .map(
                (a) => ApplicationModel(
                  applicationId: a.applicationId,
                  studentId: a.studentId,
                  studentName: a.studentName,
                  studentMatricId: a.studentMatricId,
                  type: 'curriculum',
                  itemId: a.itemId,
                  itemCode: a.itemCode,
                  itemName: a.itemName,
                  credits: a.credits,
                  status: a.status,
                  applicationDate: a.applicationDate,
                  approvalDate: a.approvalDate,
                  approvalNotes: a.approvalNotes,
                ),
              )
              .toList();
        }
      }
      throw Exception('Failed to fetch my curriculum applications');
    } catch (e) {
      rethrow;
    }
  }

  Future<String?> dropCurriculumApplication(String applicationId) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/curriculum_applications.php?action=drop'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'applicationId': applicationId}),
      );
      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);
        if (json['success']) return null;
        return json['error'] ?? 'Failed to drop curriculum application';
      }
      return 'HTTP ${response.statusCode}';
    } catch (e) {
      return e.toString();
    }
  }

  /// Get approved applications (recently approved)
  // For brevity, approved/rejected retrieval can be added similarly per table as needed.

  /// Get rejected applications (recently rejected)
  Future<List<ApplicationModel>> getRejectedApplications() async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/applications.php?action=get_rejected'),
      );

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);
        if (json['success']) {
          final applications = (json['data'] as List)
              .map(
                (item) => ApplicationModel.fromMap(
                  item,
                  item['applicationId']?.toString() ?? '',
                ),
              )
              .toList();
          return applications;
        } else {
          throw Exception(json['error'] ?? 'Failed to fetch applications');
        }
      } else {
        throw Exception('HTTP ${response.statusCode}');
      }
    } catch (e) {
      rethrow;
    }
  }

  /// Approve an application
  Future<String?> approveSubjectApplication(
    String applicationId, {
    String notes = '',
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/subject_applications.php?action=approve'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'applicationId': applicationId, 'notes': notes}),
      );
      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);
        if (json['success']) return null;
        return json['error'] ?? 'Failed to approve subject application';
      }
      return 'HTTP ${response.statusCode}';
    } catch (e) {
      return e.toString();
    }
  }

  Future<String?> approveCurriculumApplication(
    String applicationId, {
    String notes = '',
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/curriculum_applications.php?action=approve'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'applicationId': applicationId, 'notes': notes}),
      );
      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);
        if (json['success']) return null;
        return json['error'] ?? 'Failed to approve curriculum application';
      }
      return 'HTTP ${response.statusCode}';
    } catch (e) {
      return e.toString();
    }
  }

  /// Reject an application
  Future<String?> rejectSubjectApplication(
    String applicationId, {
    String notes = '',
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/subject_applications.php?action=reject'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'applicationId': applicationId, 'notes': notes}),
      );
      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);
        if (json['success']) return null;
        return json['error'] ?? 'Failed to reject subject application';
      }
      return 'HTTP ${response.statusCode}';
    } catch (e) {
      return e.toString();
    }
  }

  Future<String?> rejectCurriculumApplication(
    String applicationId, {
    String notes = '',
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/curriculum_applications.php?action=reject'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'applicationId': applicationId, 'notes': notes}),
      );
      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);
        if (json['success']) return null;
        return json['error'] ?? 'Failed to reject curriculum application';
      }
      return 'HTTP ${response.statusCode}';
    } catch (e) {
      return e.toString();
    }
  }

  /// Submit a new application (called by student when registering)
  Future<String?> submitSubjectApplication({
    required String studentId,
    required String studentName,
    required String studentMatricId,
    required String itemId,
    required String itemCode,
    required String itemName,
    required int credits,
  }) async {
    try {
      final response = await http.post(
        Uri.parse(
          '$_baseUrl/subject_applications.php?action=submit_application',
        ),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'studentId': studentId,
          'studentName': studentName,
          'studentMatricId': studentMatricId,
          'itemId': itemId,
          'itemCode': itemCode,
          'itemName': itemName,
          'credits': credits,
        }),
      );
      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);
        if (json['success']) return null;
        return json['error'] ?? 'Failed to submit subject application';
      }
      try {
        final json = jsonDecode(response.body);
        return json['error'] ?? 'HTTP ${response.statusCode}';
      } catch (_) {
        return 'HTTP ${response.statusCode}';
      }
    } catch (e) {
      return e.toString();
    }
  }

  Future<String?> submitCurriculumApplication({
    required String studentId,
    required String studentName,
    required String studentMatricId,
    required String itemId,
    required String itemCode,
    required String itemName,
    required int credits,
  }) async {
    try {
      final response = await http.post(
        Uri.parse(
          '$_baseUrl/curriculum_applications.php?action=submit_application',
        ),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'studentId': studentId,
          'studentName': studentName,
          'studentMatricId': studentMatricId,
          'itemId': itemId,
          'itemCode': itemCode,
          'itemName': itemName,
          'credits': credits,
        }),
      );
      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);
        if (json['success']) return null;
        return json['error'] ?? 'Failed to submit curriculum application';
      }
      try {
        final json = jsonDecode(response.body);
        return json['error'] ?? 'HTTP ${response.statusCode}';
      } catch (_) {
        return 'HTTP ${response.statusCode}';
      }
    } catch (e) {
      return e.toString();
    }
  }
}
