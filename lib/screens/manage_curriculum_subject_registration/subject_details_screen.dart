import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../../models/subject.dart';
import '../../services/api_config.dart';

class SubjectDetailsScreen extends StatefulWidget {
  const SubjectDetailsScreen({super.key});

  @override
  State<SubjectDetailsScreen> createState() => _SubjectDetailsScreenState();
}

class _SubjectDetailsScreenState extends State<SubjectDetailsScreen> {
  Subject? _subject;
  bool _loadingDetails = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args = ModalRoute.of(context)?.settings.arguments;
    final subject = args is Subject ? args : null;
    if (_subject == null && subject != null) {
      _subject = subject;
      // debug print basic id
      // ignore: avoid_print
      debugPrint('Opening SubjectDetails for: ${_subject!.subjectId}');

      // If any key detail field is missing, attempt to fetch full details.
      if (_subject!.venue.isEmpty ||
          _subject!.schedule.isEmpty ||
          _subject!.lecturer.isEmpty ||
          _subject!.subjectDescription.isEmpty) {
        _fetchFullSubjectDetails();
      }
    }
  }

  Future<void> _fetchFullSubjectDetails() async {
    if (_subject == null) return;
    setState(() => _loadingDetails = true);
    try {
      final uri = Uri.parse(
        '${ApiConfig.baseUrl}/get_subject_detail.php?subjectId=${_subject!.subjectId}',
      );
      final resp = await http.get(uri).timeout(const Duration(seconds: 10));
      if (resp.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(resp.body);
        if (data['status'] == 'success' && data['subject'] != null) {
          final Map<String, dynamic> m =
              data['subject'] as Map<String, dynamic>;
          setState(() {
            _subject = Subject.fromMap(
              m,
              id: m['subjectId']?.toString() ?? _subject!.subjectId,
            );
          });
        } else {
          debugPrint(
            'Subject detail API returned non-success or missing subject',
          );
        }
      } else {
        debugPrint('Failed to fetch subject detail: ${resp.statusCode}');
      }
    } catch (e) {
      debugPrint('Error fetching subject detail: $e');
    } finally {
      if (mounted) setState(() => _loadingDetails = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final subject = _subject;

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
                  if (_loadingDetails) ...[
                    LinearProgressIndicator(
                      color: const Color(0xFF003D7C),
                      backgroundColor: Colors.grey[200],
                    ),
                    const SizedBox(height: 8),
                  ],

                  // Informational banner when many fields are missing
                  if ((subject.venue.isEmpty &&
                      subject.schedule.isEmpty &&
                      subject.lecturer.isEmpty))
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      margin: const EdgeInsets.only(bottom: 12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF4E5),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: const Color(0xFFFFE0B2)),
                      ),
                      child: Text(
                        'Note: This curriculum entry contains limited details. Attempting to fetch full information...',
                        style: GoogleFonts.inter(color: Colors.orange[900]),
                      ),
                    ),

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
