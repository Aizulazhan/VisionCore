import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../utils/credit_utils.dart';

class RegSuccessScreen extends StatelessWidget {
  const RegSuccessScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Arguments can be either a Subject/SubjectModel instance, or a Map {
    //   'subject': <instance>, 'isCurriculum': true|false
    // }
    final args = ModalRoute.of(context)!.settings.arguments;
    final bool isCurriculum = args is Map && args['isCurriculum'] == true;
    final dynamic subject = args is Map ? args['subject'] : args;

    // Helper to safely read fields from either model or map

    String code = '';
    String name = '';
    String lecturer = '';
    String venue = '';
    String schedule = '';
    String credits = '';
    try {
      code = subject is Map
          ? (subject['subjectCode'] ?? '')
          : (subject.subjectCode ?? '');
    } catch (_) {}
    try {
      name = subject is Map
          ? (subject['subjectName'] ?? '')
          : (subject.subjectName ?? '');
    } catch (_) {}
    try {
      lecturer = subject is Map
          ? (subject['lecturer'] ?? '')
          : (subject.lecturer ?? '');
    } catch (_) {}
    try {
      venue = subject is Map ? (subject['venue'] ?? '') : (subject.venue ?? '');
    } catch (_) {}
    try {
      schedule = subject is Map
          ? (subject['schedule'] ?? '')
          : (subject.schedule ?? '');
    } catch (_) {}
    try {
      credits = formatCATS(
        subject is Map ? subject['creditHour'] : subject.creditHour,
      );
    } catch (_) {}

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(28.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Success Badge Animation Holder
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: const Color(0xFF00ACB8).withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.check_circle,
                    size: 90,
                    color: Color(0xFF00ACB8),
                  ),
                ),
                const SizedBox(height: 24),

                // Success Message Header
                Text(
                  isCurriculum
                      ? 'Application Submitted'
                      : 'Registration Successful!',
                  style: GoogleFonts.outfit(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: isCurriculum
                        ? const Color(0xFF00695C)
                        : const Color(0xFF003D7C),
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  isCurriculum
                      ? 'Your application has been submitted to the registrar.'
                      : 'Your course registration has been recorded.',
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    color: Colors.grey[600],
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 32),

                // Details Card
                Container(
                  padding: const EdgeInsets.all(24.0),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withValues(alpha: 0.06),
                        blurRadius: 10,
                        spreadRadius: 2,
                        offset: const Offset(0, 5),
                      ),
                    ],
                    border: Border.all(
                      color: Colors.grey.withValues(alpha: 0.08),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            code,
                            style: GoogleFonts.inter(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: const Color(0xFF00ACB8),
                            ),
                          ),
                          Text(
                            credits.isNotEmpty ? '$credits CATS' : '',
                            style: GoogleFonts.outfit(
                              fontWeight: FontWeight.bold,
                              color: const Color(0xFF003D7C),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        name,
                        style: GoogleFonts.outfit(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF003D7C),
                        ),
                      ),
                      const Divider(height: 24),
                      _buildDetailRow(
                        Icons.person_outline,
                        'Lecturer',
                        lecturer,
                      ),
                      const SizedBox(height: 12),
                      _buildDetailRow(Icons.place_outlined, 'Venue', venue),
                      const SizedBox(height: 12),
                      _buildDetailRow(
                        Icons.schedule_outlined,
                        'Schedule',
                        schedule,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 36),

                // Back Button
                ElevatedButton(
                  onPressed: () {
                    Navigator.of(
                      context,
                    ).pushNamedAndRemoveUntil('/dashboard', (route) => false);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF003D7C),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 2,
                  ),
                  child: Text(
                    'BACK TO DASHBOARD',
                    style: GoogleFonts.outfit(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.1,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: Colors.grey[500]),
        const SizedBox(width: 8),
        Expanded(
          child: RichText(
            text: TextSpan(
              style: GoogleFonts.inter(fontSize: 13, color: Colors.grey[700]),
              children: [
                TextSpan(
                  text: '$label: ',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                TextSpan(text: value),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
