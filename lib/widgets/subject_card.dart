import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/subject.dart';

class SubjectCard extends StatelessWidget {
  final Subject subject;
  final VoidCallback onTap;

  const SubjectCard({super.key, required this.subject, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final slotColor = subject.availableSlot <= 0
        ? Colors.red[700]
        : subject.availableSlot <= 5
        ? Colors.orange[700]
        : Colors.green[700];

    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    subject.subjectCode,
                    style: GoogleFonts.inter(
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF00838F),
                    ),
                  ),
                  Text(
                    '${subject.availableSlot} slots',
                    style: GoogleFonts.inter(color: slotColor),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                subject.subjectName,
                style: GoogleFonts.outfit(
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF003D7C),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '${subject.creditHours} credits',
                style: GoogleFonts.inter(color: Colors.grey[600]),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
