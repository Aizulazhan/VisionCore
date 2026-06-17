import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../models/subject.dart';

class SubjectDetailsScreen extends StatelessWidget {
  const SubjectDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)?.settings.arguments;
    final subject = args is Subject ? args : null;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          subject != null
              ? '${subject.subjectCode} Details'
              : 'Subject Details',
          style: GoogleFonts.outfit(fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFF003D7C),
      ),
      body: subject == null
          ? Center(
              child: Text(
                'Unable to locate subject details.',
                style: GoogleFonts.inter(color: Colors.grey[700]),
              ),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.04),
                          blurRadius: 18,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          subject.subjectName,
                          style: GoogleFonts.outfit(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFF003D7C),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          subject.subjectCode,
                          style: GoogleFonts.inter(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFF00ACB8),
                          ),
                        ),
                        const SizedBox(height: 20),
                        _buildInfoRow('Credits', '${subject.creditHour}'),
                        _buildInfoRow('Status', subject.status.toUpperCase()),
                        _buildInfoRow('Total Slots', '${subject.totalSlot}'),
                        _buildInfoRow(
                          'Available Slots',
                          '${subject.availableSlot}',
                        ),
                        _buildInfoRow(
                          'Schedule',
                          subject.schedule.isEmpty ? '-' : subject.schedule,
                        ),
                        _buildInfoRow(
                          'Venue',
                          subject.venue.isEmpty ? '-' : subject.venue,
                        ),
                        _buildInfoRow(
                          'Lecturer',
                          subject.lecturer.isEmpty ? '-' : subject.lecturer,
                        ),
                        _buildInfoRow(
                          'Prerequisites',
                          subject.prerequisite.isEmpty
                              ? 'None'
                              : subject.prerequisite,
                        ),
                        if (subject.subjectDescription.isNotEmpty) ...[
                          const SizedBox(height: 20),
                          Text(
                            'Description',
                            style: GoogleFonts.outfit(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: const Color(0xFF003D7C),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            subject.subjectDescription,
                            style: GoogleFonts.inter(
                              fontSize: 14,
                              color: Colors.grey[700],
                              height: 1.5,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              '$label:',
              style: GoogleFonts.inter(
                fontWeight: FontWeight.bold,
                color: const Color(0xFF003D7C),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              value,
              style: GoogleFonts.inter(
                fontSize: 14,
                color: Colors.grey[700],
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
