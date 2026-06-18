import '../components/credit_alert.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'activity_details_screen.dart';
import 'retrieval_error_screen.dart';
import 'system_error_screen.dart';

class CreditClaimingScreen extends StatefulWidget {
  const CreditClaimingScreen({super.key});

  @override
  State<CreditClaimingScreen> createState() => _CreditClaimingScreenState();
}

class _CreditClaimingScreenState extends State<CreditClaimingScreen> {
final _formKey = GlobalKey<FormState>();
List<Map<String, dynamic>> _activities = [];
List<Map<String, dynamic>> _claims = [];
 int? _selectedActivityId;
 
  @override
void initState() {
  super.initState();
  _loadActivities();
  _loadClaims();
}
  @override
void dispose() {
  
  super.dispose();
}

Future<void> _submitClaim() async {
  try {
    if (_selectedActivityId == null) {
     CreditAlert.show(
  context,
  'Please select an activity',
);
      return;
    }

    final response = await http.post(
      Uri.parse(
        'http://localhost/visioncore/backend/credit_claims.php?action=submit_claim',
      ),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'studentId': 1,
        'activityId': _selectedActivityId,
        'creditValue': 5,
      }),
    );

    final result = jsonDecode(response.body);

    if (result['success'] == true) {
      await _loadClaims();

      CreditAlert.show(
  context,
  'Credit claim submitted successfully',
);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result['error'] ?? 'Submission failed'),
        ),
      );
    }
  } catch (e) {
  if (!mounted) return;

  Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const SystemErrorScreen(),
      ),
    );
  }
}
Future<void> _loadActivities() async {
  try {
    final response = await http.get(
      Uri.parse(
        'http://localhost/visioncore/backend/get_activities.php',
      ),
    );

    final result = jsonDecode(response.body);

    if (result['success'] == true) {
      setState(() {
        _activities = List<Map<String, dynamic>>.from(
          result['data'],
        );
      });
    }
  } catch (e) {
  if (!mounted) return;

  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => const RetrievalErrorScreen(),
    ),
  );
}
}

Future<void> _loadClaims() async {
  try {
    final response = await http.get(
      Uri.parse(
        'http://localhost/visioncore/backend/credit_claims.php?action=get_claims',
      ),
    );

    final result = jsonDecode(response.body);

    if (result['success'] == true) {
      setState(() {
        _claims = List<Map<String, dynamic>>.from(
          result['data'],
        );
      });
    }
  } catch (e) {
  if (!mounted) return;

  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => const SystemErrorScreen(),
    ),
  );
}
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: Text(
            'Curriculum Credit Claiming',
          style: GoogleFonts.outfit(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        backgroundColor: const Color(0xFF003D7C),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Instruction Card
            Card(
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(
                  color: const Color(0xFF003D7C).withValues(alpha: 0.08),
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(18.0),
                child: Row(
                  children: [
                    const Icon(
                      Icons.info_outline,
                      color: Color(0xFF00ACB8),
                      size: 28,
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Text(
                        
                        'Submit claims for eligible co-curricular activities and track your curriculum credit status.',
                        style: GoogleFonts.inter(
                          fontSize: 13,
                          color: Colors.grey[700],
                          height: 1.3,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Submission Form
            Text(
               'Available Activities',
              style: GoogleFonts.outfit(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF003D7C),
              ),
            ),
            const SizedBox(height: 10),
            Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Course Code
                    

                   if (_activities.isEmpty)
  const Center(
    child: Text('No activities available'),
  )
else
  Column(
    children: _activities.map((activity) {
      return Card(
        margin: const EdgeInsets.only(bottom: 12),
        child: RadioListTile<int>(
  value: activity['activity_id'],
  groupValue: _selectedActivityId,
  onChanged: (value) {
  setState(() {
    _selectedActivityId = value;
  });

  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => ActivityDetailsScreen(
        activity: activity,
      ),
    ),
  );
},
  title: Text(activity['activity_name']),
  subtitle: Text(
    '${activity['activity_category']} • '
    '${activity['credit_value']} Credits\n'
    '${activity['eligibility_status']}',
  ),
),
      );
    }).toList(),
  ),

const SizedBox(height: 16),

                    
                      ElevatedButton(
                        onPressed: _submitClaim,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF003D7C),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: Text(
                          'SUBMIT CLAIM',
                          style: GoogleFonts.outfit(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 28),

            // Historic Claim List
            Text(
              'Credit Claim History',
              style: GoogleFonts.outfit(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF003D7C),
              ),
            ),
            const SizedBox(height: 10),
            if (_claims.isEmpty)
  const Card(
    child: Padding(
      padding: EdgeInsets.all(16),
      child: Text('No claims submitted yet'),
    ),
  )
else
  ..._claims.map((claim) {
final activity = _activities.firstWhere(
  (a) => a['activity_id'] == claim['activity_id'],
  orElse: () => {},
);
    final bool isApproved =
        claim['claim_status'] == 'Approved';

    final Color badgeColor =
        isApproved ? Colors.green : Colors.orange;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
       title: Text(
  activity['activity_name'] ?? 'Unknown Activity',
),
subtitle: Text(
  'Claim ID: ${claim['claim_id']}\n'
  '${activity['activity_category'] ?? ''}\n'
  'Credits: ${claim['credit_value']}\n'
  'Student ID: ${claim['student_id']}\n'
  'Date: ${claim['claim_date']}',
),
        trailing: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 10,
            vertical: 4,
          ),
          decoration: BoxDecoration(
            color: badgeColor.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            claim['claim_status'],
          ),
        ),
      ),
    );
  }),

const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }
}
