import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../models/subject_model.dart';
import '../../services/subject_service.dart';
import 'reg_success_screen.dart';
import 'reg_failed_screen.dart';

class ConfirmRegScreen extends StatelessWidget {
  final SubjectModel subject;
  final String studentId;
  final Map<String, dynamic> selectedSection;
  final Map<String, dynamic> selectedLab;

  const ConfirmRegScreen({
    super.key,
    required this.subject,
    required this.studentId,
    required this.selectedSection,
    required this.selectedLab,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: Text('Confirm Registration',
            style: GoogleFonts.outfit(
                fontWeight: FontWeight.bold, color: Colors.white)),
        backgroundColor: const Color(0xFF003D7C),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Please confirm your registration details:',
                style: GoogleFonts.inter(color: Colors.grey[600])),
            const SizedBox(height: 20),

            // Subject Info Card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Subject',
                        style: GoogleFonts.inter(
                            fontSize: 12,
                            color: Colors.grey,
                            letterSpacing: 1)),
                    const SizedBox(height: 8),
                    Text(subject.subjectName,
                        style: GoogleFonts.outfit(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFF003D7C))),
                    Text(subject.subjectCode,
                        style: GoogleFonts.inter(
                            color: const Color(0xFF00838F),
                            fontWeight: FontWeight.bold)),
                    const SizedBox(height: 16),
                    const Divider(),
                    const SizedBox(height: 16),
                    _infoRow('Credits',
                        '${subject.creditHour} Credit Hours'),
                    const SizedBox(height: 8),
                    _infoRow('Lecture Section',
                        selectedSection['section_name'] ?? '-'),
                    const SizedBox(height: 8),
                    _infoRow(
                        'Lab Section', selectedLab['lab_name'] ?? '-'),
                    const SizedBox(height: 8),
                    _infoRow('Lecture Schedule',
                        selectedSection['lecture_schedule'] ??
                            subject.schedule),
                    const SizedBox(height: 8),
                    _infoRow('Lab Schedule',
                        selectedLab['lab_schedule'] ?? '-'),
                    const SizedBox(height: 8),
                    _infoRow('Venue', selectedLab['venue'] ?? '-'),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 32),

            // Confirm Button
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => _executeRegistration(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF003D7C),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                    child: Text('CONFIRM',
                        style: GoogleFonts.outfit(
                            fontWeight: FontWeight.bold, fontSize: 16)),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                    child: Text('CANCEL',
                        style: GoogleFonts.outfit(
                            fontWeight: FontWeight.bold, fontSize: 16)),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 140,
          child: Text(label,
              style: GoogleFonts.inter(
                  color: Colors.grey[600], fontSize: 13)),
        ),
        Expanded(
          child: Text(value,
              style: GoogleFonts.inter(
                  fontWeight: FontWeight.w600, fontSize: 13)),
        ),
      ],
    );
  }

  Future<void> _executeRegistration(BuildContext context) async {
    // Show loading
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(
          child:
              CircularProgressIndicator(color: Color(0xFF003D7C))),
    );

    final subService =
        Provider.of<SubjectService>(context, listen: false);
    final error = await subService.registerForSubject(
      studentId,
      subject,
      selectedSection['section_id'],
      selectedLab['lab_id'],
    );

    if (context.mounted) {
      Navigator.pop(context); // tutup loading
      if (error == null) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => RegSuccessScreen(
              subject: subject,
              sectionName: selectedSection['section_name'] ?? '',
              labName: selectedLab['lab_name'] ?? '',
              schedule: selectedSection['lecture_schedule'] ??
                  subject.schedule,
            ),
          ),
        );
      } else {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => RegFailedScreen(reason: error),
          ),
        );
      }
    }
  }
}