import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../services/subject_service.dart';

class DropConfirmScreen extends StatelessWidget {
  final String subjectName;
  final String subjectCode;
  final String registrationId;
  final String creditHour;
  final String sectionId;

  const DropConfirmScreen({
    super.key,
    required this.subjectName,
    required this.subjectCode,
    required this.registrationId,
    required this.creditHour,
    required this.sectionId,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: Text('Drop Subject',
            style: GoogleFonts.outfit(
                fontWeight: FontWeight.bold, color: Colors.white)),
        backgroundColor: const Color(0xFF003D7C),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 20),

            // Warning Icon
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.red.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.warning_amber_rounded,
                  color: Colors.red, size: 60),
            ),

            const SizedBox(height: 16),

            Text('Drop Subject?',
                style: GoogleFonts.outfit(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF003D7C))),

            const SizedBox(height: 6),

            Text(
              'Are you sure you want to drop this subject?\nThis action cannot be undone.',
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(color: Colors.grey[600], height: 1.5),
            ),

            const SizedBox(height: 20),

            // Subject Info Card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    _infoRow('Subject Code', subjectCode),
                    const Divider(),
                    _infoRow('Subject Name', subjectName),
                    const Divider(),
                    _infoRow('Credit Hours', '$creditHour Credits'),
                    const Divider(),
                    _infoRow('Section', 'Section $sectionId'),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Buttons
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => _executeDrop(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.black,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                    child: Text('DROP SUBJECT',
                        style: GoogleFonts.outfit(fontWeight: FontWeight.bold)),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context, false),
                    style: OutlinedButton.styleFrom(
                      backgroundColor: Colors.red,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                    child: Text('CANCEL',
                        style: GoogleFonts.outfit(fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: GoogleFonts.inter(color: Colors.grey[600], fontSize: 13)),
          Text(value,
              style: GoogleFonts.inter(
                  fontWeight: FontWeight.w600, fontSize: 13)),
        ],
      ),
    );
  }

  Future<void> _executeDrop(BuildContext context) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(
          child: CircularProgressIndicator(color: Color(0xFF003D7C))),
    );

    final subService = Provider.of<SubjectService>(context, listen: false);
    final error = await subService.dropSubject(registrationId);

    if (context.mounted) {
      Navigator.pop(context); // tutup loading dialog je
      if (error == null) {
        Navigator.pop(context); // ← balik ke registered subjects
        // Jangan showSnackBar sini - buat dalam registered_subject.dart
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to drop: $error'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}