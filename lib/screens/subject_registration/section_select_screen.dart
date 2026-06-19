import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../models/subject_model.dart';
import '../../services/subject_service.dart';
import '../../services/validation_service.dart';
import 'confirm_reg_screen.dart';

class SectionSelectScreen extends StatefulWidget {
  final SubjectModel subject;
  final String studentId;

  const SectionSelectScreen({
    super.key,
    required this.subject,
    required this.studentId,
  });

  @override
  State<SectionSelectScreen> createState() => _SectionSelectScreenState();
}

class _SectionSelectScreenState extends State<SectionSelectScreen> {
  List<dynamic> _sections = [];
  List<dynamic> _labs = [];
  Map<String, dynamic>? _selectedSection;
  Map<String, dynamic>? _selectedLab;
  bool _isLoading = true;
  String? _validationError;

  @override
  void initState() {
    super.initState();
    _loadSections();
  }

  Future<void> _loadSections() async {
    final subService = Provider.of<SubjectService>(context, listen: false);
    final sections = await subService.getSections(widget.subject.subjectId);
    setState(() {
      _sections = sections;
      _isLoading = false;
    });
  }

  Future<void> _loadLabs(int sectionId) async {
    final subService = Provider.of<SubjectService>(context, listen: false);
    final labs = await subService.getLabs(sectionId);
    setState(() {
      _labs = labs;
      _selectedLab = null;
    });
  }

  void _validate() {
    final error = ValidationService.validateSectionSelection(
      _selectedSection,
      _selectedLab,
    );
    setState(() => _validationError = error);

    if (error == null) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ConfirmRegScreen(
            subject: widget.subject,
            studentId: widget.studentId,
            selectedSection: _selectedSection!,
            selectedLab: _selectedLab!,
          ),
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
          'Select Section',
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
                  // Subject Info
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(widget.subject.subjectCode,
                              style: GoogleFonts.inter(
                                  fontWeight: FontWeight.bold,
                                  color: const Color(0xFF00838F))),
                          Text(widget.subject.subjectName,
                              style: GoogleFonts.outfit(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: const Color(0xFF003D7C))),
                          Text('${widget.subject.creditHour} Credit Hours',
                              style: GoogleFonts.inter(color: Colors.grey)),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Validation Alert
                  if (_validationError != null)
                    Container(
                      padding: const EdgeInsets.all(12),
                      margin: const EdgeInsets.only(bottom: 16),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFEBEE),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.red),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.error_outline, color: Colors.red),
                          const SizedBox(width: 8),
                          Text(_validationError!,
                              style: const TextStyle(color: Colors.red)),
                        ],
                      ),
                    ),

                  // Lecture Section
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
                                  child: Text(s['section_name'] ?? ''),
                                ))
                        .toList(),
                    onChanged: (val) async {
                      setState(() {
                        _selectedSection = val;
                        _labs = [];
                        _selectedLab = null;
                        _validationError = null;
                      });
                      if (val != null) await _loadLabs(val['section_id']);
                    },
                    decoration: InputDecoration(
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12)),
                      filled: true,
                      fillColor: Colors.white,
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Lab Section
                  Text('Lab Section',
                      style: GoogleFonts.outfit(
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF003D7C))),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<Map<String, dynamic>>(
                    hint: Text('Select Lab Section', style: GoogleFonts.inter()),
                    value: _selectedLab,
                    items: _labs
                        .map<DropdownMenuItem<Map<String, dynamic>>>(
                            (lab) => DropdownMenuItem(
                                  value: lab as Map<String, dynamic>,
                                  child: Text(lab['lab_name'] ?? ''),
                                ))
                        .toList(),
                    onChanged: (val) => setState(() {
                      _selectedLab = val;
                      _validationError = null;
                    }),
                    decoration: InputDecoration(
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12)),
                      filled: true,
                      fillColor: Colors.white,
                    ),
                  ),

                  // Schedule Preview
                  if (_selectedSection != null && _selectedLab != null) ...[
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
                          Text('Schedule',
                              style: GoogleFonts.outfit(
                                  fontWeight: FontWeight.bold,
                                  color: const Color(0xFF003D7C))),
                          const SizedBox(height: 8),
                          Text(
                            'Lecture: ${_selectedSection!['lecture_schedule'] ?? '-'}',
                            style: GoogleFonts.inter(fontSize: 13),
                          ),
                          Text(
                            'Lab: ${_selectedLab!['lab_schedule'] ?? '-'}',
                            style: GoogleFonts.inter(fontSize: 13),
                          ),
                          Text(
                            'Venue: ${_selectedLab!['venue'] ?? '-'}',
                            style: GoogleFonts.inter(fontSize: 13),
                          ),
                        ],
                      ),
                    ),
                  ],

                  const SizedBox(height: 24),

                  // Buttons
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton(
                          onPressed: _validate,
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
}