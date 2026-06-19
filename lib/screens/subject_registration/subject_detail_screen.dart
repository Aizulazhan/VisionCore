import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../models/subject_model.dart';
import '../../services/subject_service.dart';
import 'confirm_reg_screen.dart';
import 'section_select_screen.dart';

class SubjectDetailScreen extends StatefulWidget {
  final SubjectModel subject;
  final String studentId;

  const SubjectDetailScreen({
    super.key,
    required this.subject,
    required this.studentId,
  });

  @override
  State<SubjectDetailScreen> createState() => _SubjectDetailScreenState();
}

class _SubjectDetailScreenState extends State<SubjectDetailScreen> {
  List<dynamic> _sections = [];
  List<dynamic> _labs = [];
  Map<String, dynamic>? _selectedSection;
  Map<String, dynamic>? _selectedLab;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadSections();
  }

  Future<void> _loadSections() async {
    final subService =
        Provider.of<SubjectService>(context, listen: false);
    final sections =
        await subService.getSections(widget.subject.subjectId);
    setState(() {
      _sections = sections;
      _isLoading = false;
    });
  }

  Future<void> _loadLabs(int sectionId) async {
    final subService =
        Provider.of<SubjectService>(context, listen: false);
    final labs = await subService.getLabs(sectionId);
    setState(() {
      _labs = labs;
      _selectedLab = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final subject = widget.subject;

    Color slotColor = Colors.green[700]!;
    if (subject.availableSlot <= 0) slotColor = Colors.red[700]!;
    else if (subject.availableSlot <= 5) slotColor = Colors.orange[700]!;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: Text(
          '${subject.subjectCode} Details',
          style: GoogleFonts.outfit(
              fontWeight: FontWeight.bold, color: Colors.white),
        ),
        backgroundColor: const Color(0xFF003D7C),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: Color(0xFF003D7C)))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Subject Info Card
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment:
                                MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                subject.subjectCode,
                                style: GoogleFonts.inter(
                                  fontWeight: FontWeight.bold,
                                  color: const Color(0xFF00838F),
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: slotColor.withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  '${subject.availableSlot} Slots Left',
                                  style: GoogleFonts.inter(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: slotColor,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            subject.subjectName,
                            style: GoogleFonts.outfit(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: const Color(0xFF003D7C),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${subject.creditHour} Credit Hours',
                            style: GoogleFonts.inter(
                                color: Colors.grey[600]),
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              Icon(Icons.schedule,
                                  size: 14, color: Colors.grey[500]),
                              const SizedBox(width: 6),
                              Text(
                                subject.schedule,
                                style: GoogleFonts.inter(
                                    fontSize: 13,
                                    color: Colors.grey[600]),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Section Dropdown
                  Text('Lecture Section',
                      style: GoogleFonts.outfit(
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF003D7C))),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<Map<String, dynamic>>(
                    hint: Text('Select Lecture Section',
                        style: GoogleFonts.inter()),
                    value: _selectedSection,
                    items: _sections
                        .map<DropdownMenuItem<Map<String, dynamic>>>(
                            (s) => DropdownMenuItem(
                                  value: s as Map<String, dynamic>,
                                  child: Text(s['section_name'] ?? '',
                                      style: GoogleFonts.inter()),
                                ))
                        .toList(),
                    onChanged: (val) async {
                      setState(() {
                        _selectedSection = val;
                        _labs = [];
                        _selectedLab = null;
                      });
                      if (val != null) {
                        await _loadLabs(val['section_id']);
                      }
                    },
                    decoration: InputDecoration(
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12)),
                      filled: true,
                      fillColor: Colors.white,
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Lab Dropdown
                  Text('Lab Section',
                      style: GoogleFonts.outfit(
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF003D7C))),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<Map<String, dynamic>>(
                    hint: Text('Select Lab Section',
                        style: GoogleFonts.inter()),
                    value: _selectedLab,
                    items: _labs
                        .map<DropdownMenuItem<Map<String, dynamic>>>(
                            (lab) => DropdownMenuItem(
                                  value: lab as Map<String, dynamic>,
                                  child: Text(lab['lab_name'] ?? '',
                                      style: GoogleFonts.inter()),
                                ))
                        .toList(),
                    onChanged: (val) =>
                        setState(() => _selectedLab = val),
                    decoration: InputDecoration(
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12)),
                      filled: true,
                      fillColor: Colors.white,
                    ),
                  ),

                  // Schedule Preview
                  if (_selectedSection != null &&
                      _selectedLab != null) ...[
                    const SizedBox(height: 20),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE3F2FD),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Schedule Preview',
                              style: GoogleFonts.outfit(
                                  fontWeight: FontWeight.bold,
                                  color: const Color(0xFF003D7C))),
                          const SizedBox(height: 12),
                          Row(children: [
                            const Icon(Icons.class_,
                                size: 16, color: Colors.grey),
                            const SizedBox(width: 8),
                            Text(
                              'Lecture: ${_selectedSection!['lecture_schedule'] ?? subject.schedule}',
                              style: GoogleFonts.inter(fontSize: 13),
                            ),
                          ]),
                          const SizedBox(height: 8),
                          Row(children: [
                            const Icon(Icons.science,
                                size: 16, color: Colors.grey),
                            const SizedBox(width: 8),
                            Text(
                              'Lab: ${_selectedLab!['lab_schedule'] ?? '-'}',
                              style: GoogleFonts.inter(fontSize: 13),
                            ),
                          ]),
                          const SizedBox(height: 8),
                          Row(children: [
                            const Icon(Icons.location_on,
                                size: 16, color: Colors.grey),
                            const SizedBox(width: 8),
                            Text(
                              'Venue: ${_selectedLab!['venue'] ?? '-'}',
                              style: GoogleFonts.inter(fontSize: 13),
                            ),
                          ]),
                        ],
                      ),
                    ),
                  ],

                  const SizedBox(height: 24),

                  // Confirm & Cancel Buttons
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton(
                          onPressed: subject.availableSlot <= 0 ||
                                  _selectedSection == null ||
                                  _selectedLab == null
                              ? null
                              : () => Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => ConfirmRegScreen(
                                        subject: widget.subject,
                                        studentId: widget.studentId,
                                        selectedSection:
                                            _selectedSection!,
                                        selectedLab: _selectedLab!,
                                      ),
                                    ),
                                  ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF003D7C),
                            foregroundColor: Colors.white,
                            disabledBackgroundColor: Colors.grey[300],
                            padding: const EdgeInsets.symmetric(
                                vertical: 16),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12)),
                          ),
                          child: Text(
                            subject.availableSlot <= 0
                                ? 'FULLY REGISTERED'
                                : 'CONFIRM',
                            style: GoogleFonts.outfit(
                                fontWeight: FontWeight.bold,
                                fontSize: 16),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: OutlinedButton(
                          // Dalam subject_detail_screen.dart, tukar onPressed Confirm button:
                          onPressed: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => SectionSelectScreen(
                                subject: widget.subject,
                                studentId: widget.studentId,
                              ),
                            ),
                          ),
                          child: Text('CANCEL',
                              style: GoogleFonts.outfit(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16)),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
    );
  }
}