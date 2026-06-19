import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../models/subject_model.dart';

class RegSuccessScreen extends StatelessWidget {
  final SubjectModel subject;
  final String sectionName;
  final String labName;
  final String schedule;

  const RegSuccessScreen({
    super.key,
    required this.subject,
    required this.sectionName,
    required this.labName,
    required this.schedule,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: Text('Registration Result',
            style: GoogleFonts.outfit(
                fontWeight: FontWeight.bold, color: Colors.white)),
        backgroundColor: const Color(0xFF003D7C),
        automaticallyImplyLeading: false,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.check_circle,
                  color: Colors.green, size: 90),
              const SizedBox(height: 16),
              Text('Registration Successful!',
                  style: GoogleFonts.outfit(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.green)),
              const SizedBox(height: 8),
              Text(
                'You have successfully registered for this subject.',
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(color: Colors.grey[600]),
              ),
              const SizedBox(height: 24),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(subject.subjectCode,
                          style: GoogleFonts.inter(
                              fontWeight: FontWeight.bold,
                              color: const Color(0xFF00838F))),
                      Text(subject.subjectName,
                          style: GoogleFonts.outfit(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: const Color(0xFF003D7C))),
                      const SizedBox(height: 12),
                      Text('Section: $sectionName',
                          style: GoogleFonts.inter(fontSize: 13)),
                      Text('Lab: $labName',
                          style: GoogleFonts.inter(fontSize: 13)),
                      Text('Schedule: $schedule',
                          style: GoogleFonts.inter(fontSize: 13)),
                      Text('Credits: ${subject.creditHour}',
                          style: GoogleFonts.inter(fontSize: 13)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.pushNamedAndRemoveUntil(
                    context,
                    '/dashboard',
                    (route) => false,
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF003D7C),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  child: Text('BACK TO DASHBOARD',
                      style: GoogleFonts.outfit(
                          fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}