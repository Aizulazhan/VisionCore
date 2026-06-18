import 'dart:convert';
import 'package:http/http.dart' as http;

class CreditClaimService {

  Future<Map<String, dynamic>> submitClaim({
    required int studentId,
    required int activityId,
    required double creditValue,
  }) async {

    final response = await http.post(
      Uri.parse(
        'http://localhost/visioncore/backend/credit_claims.php?action=submit_claim',
      ),
      headers: {
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'studentId': studentId,
        'activityId': activityId,
        'creditValue': creditValue,
      }),
    );

print('Status Code: ${response.statusCode}');
print('Response: ${response.body}');

    return jsonDecode(response.body);
  }

  Future<List<dynamic>> getClaims() async {

    final response = await http.get(
      Uri.parse(
        'http://localhost/visioncore/backend/credit_claims.php?action=get_claims',
      ),
    );

    final result = jsonDecode(response.body);

    return result['data'];
  }
}