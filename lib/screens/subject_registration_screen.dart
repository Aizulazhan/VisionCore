import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../models/subject_model.dart';
import '../services/auth_service.dart';
import '../services/subject_service.dart';

class SubjectRegistrationScreen extends StatefulWidget {
  const SubjectRegistrationScreen({super.key});

  @override
  State<SubjectRegistrationScreen> createState() =>
      _SubjectRegistrationScreenState();
}

class _SubjectRegistrationScreenState extends State<SubjectRegistrationScreen> {
  final _searchController = TextEditingController();
  String _searchQuery = '';

  List<dynamic> _sections = [];
  int? _selectedSectionId;
  Map<String, dynamic>? _selectedSection;

  List<dynamic> _labs = [];
  int? _selectedLabId;
  Map<String, dynamic>? _selectedLab;

  bool _isLoadingSections = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadSections(
    BuildContext context,
    String subjectId,
  ) async {

    setState(() {
      _isLoadingSections = true;
    });

    final subService =
        Provider.of<SubjectService>(
          context,
          listen: false,
        );

    final sections = await subService.getSectionsForSubject(subjectId);

    setState(() {
      _sections = sections;
      _isLoadingSections = false;
    });
  }
  void _showSubjectDetails(
    BuildContext context,
    SubjectModel subject,
    String studentId,
  ) {

    _selectedSectionId = null;
    _selectedSection = null;

    _selectedLabId = null;
    _selectedLab = null;

    _sections = [];
    _labs = [];

    _loadSections(
      context,
      subject.subjectId,
    );

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        // Color-coded slot alert
        Color slotColor = Colors.green[700]!;
        if (subject.availableSlot <= 0) {
          slotColor = Colors.red[700]!;
        } else if (subject.availableSlot <= 5) {
          slotColor = Colors.orange[700]!;
        }

        return DraggableScrollableSheet(
          initialChildSize: 0.6,
          maxChildSize: 0.85,
          minChildSize: 0.45,
          expand: false,
          builder: (context, scrollController) {
            return SingleChildScrollView(
              controller: scrollController,
              padding: const EdgeInsets.all(28.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: 50,
                      height: 5,
                      decoration: BoxDecoration(
                        color: Colors.grey[300],
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Title and Code
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              subject.subjectName,
                              style: GoogleFonts.outfit(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: const Color(0xFF003D7C),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              subject.subjectCode,
                              style: GoogleFonts.inter(
                                fontSize: 15,
                                color: const Color(0xFF00ACB8),
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF003D7C).withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '${subject.creditHour} Credits',
                          style: GoogleFonts.outfit(
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFF003D7C),
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  const Divider(),
                  const SizedBox(height: 16),

                  // Detail rows
                  DropdownButtonFormField<int>(
                    initialValue: _selectedSectionId,
                    decoration: const InputDecoration(
                      labelText: 'Select Section',
                      border: OutlineInputBorder(),
                    ),
                    items: _sections.map<DropdownMenuItem<int>>((section) {
                      return DropdownMenuItem<int>(
                        value: section['section_id'],
                        child: Text(section['section_name']),
                      );
                    }).toList(),
                    onChanged: (value) async {

                      if (value == null) return;

                      final selected = _sections.firstWhere(
                        (s) => s['section_id'] == value,
                      );

                      setState(() {
                        _selectedSectionId = value;
                        _selectedSection = selected;

                        _selectedLabId = null;
                        _selectedLab = null;
                        _labs = [];
                      });

                      await _loadLabs(context, value);
                    },
                  ),
                  const SizedBox(height: 20),

                  DropdownButtonFormField<int>(
                    initialValue: _selectedLabId,
                    decoration: const InputDecoration(
                      labelText: 'Select Lab',
                      border: OutlineInputBorder(),
                    ),
                    items: _labs.map<DropdownMenuItem<int>>((lab) {
                      return DropdownMenuItem<int>(
                        value: lab['lab_id'],
                        child: Text(lab['lab_name']),
                      );
                    }).toList(),
                    onChanged: (value) {

                      if (value == null) return;

                      final selectedLab = _labs.firstWhere(
                        (lab) => lab['lab_id'] == value,
                      );

                      setState(() {
                        _selectedLabId = value;
                        _selectedLab = selectedLab;
                      });
                    },
                  ),
                  const SizedBox(height: 20),

                  // Slots Row
                  Row(
                    children: [
                      const Icon(Icons.people_outline, color: Colors.grey),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Available Seats',
                          style: GoogleFonts.inter(
                            fontSize: 14,
                            color: Colors.grey[600],
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: slotColor.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          '${subject.availableSlot} Slots left',
                          style: GoogleFonts.inter(
                            fontWeight: FontWeight.bold,
                            color: slotColor,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ],
                  ),

                  if (_selectedSection != null && _selectedLab != null) ...[
                    const SizedBox(height: 20),

                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Lecture Session',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            _selectedLab?['venue'] ??
                            _selectedSection?['lab_venue'] ??
                            '-',
                          ),

                          const SizedBox(height: 16),

                          const Text(
                            'Lab Session',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(_selectedLab?['lab_schedule'] ?? '-'),

                          const SizedBox(height: 16),

                          const Text(
                            'Venue',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(_selectedLab?['venue']),
                        ],
                      ),
                    ),
                  ],

                  const SizedBox(height: 24),
                  // Register Button
                  ElevatedButton(
                    onPressed: subject.availableSlot <= 0
                        ? null
                        : () {
                            Navigator.pop(context);

                            if (_selectedSection == null) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Please select a section first',
                                  ),
                                ),
                              );
                              return;
                            }

                            if (_selectedLab == null) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Please select a lab'),
                                ),
                              );
                              return;
                            }
                            _confirmRegistration(
                              context,
                              subject,
                              studentId,
                              _selectedSection?['section_id'],
                            );
                          },

                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF003D7C),
                      foregroundColor: Colors.white,
                      disabledBackgroundColor: Colors.grey[300],
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      elevation: 2,
                    ),

                    child: Text(
                      subject.availableSlot <= 0
                          ? 'FULLY REGISTERED'
                          : 'ENROLL IN SUBJECT',
                      style: GoogleFonts.outfit(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildDetailRow(IconData icon, String title, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: Colors.grey[500]),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: GoogleFonts.inter(fontSize: 12, color: Colors.grey[500]),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: GoogleFonts.inter(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  color: Colors.grey[800],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _confirmRegistration(
    BuildContext context,
    SubjectModel subject,
    String studentId,
    int sectionId,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          'Confirm Subject Registration',
          style: GoogleFonts.outfit(fontWeight: FontWeight.bold),
        ),
        content: RichText(
          text: TextSpan(
            style: GoogleFonts.inter(color: Colors.black87, fontSize: 14),
            children: [
              const TextSpan(text: 'Are you sure you want to register for '),
              TextSpan(
                text: '${subject.subjectName} (${subject.subjectCode})',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF003D7C),
                ),
              ),
              const TextSpan(text: '?\n\nThis will consume '),
              TextSpan(
                text: '${subject.creditHour} credits',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              const TextSpan(text: ' of your total limit.'),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Cancel',
              style: GoogleFonts.outfit(color: Colors.grey[600]),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context); // close dialog
              _executeRegistration(
                context,
                subject,
                studentId,
                sectionId,
                _selectedLab?['lab_id'],
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF003D7C),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: Text(
              'Register',
              style: GoogleFonts.outfit(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _loadLabs(
    BuildContext context,
    int sectionId,
  ) async {

    final subService =
        Provider.of<SubjectService>(
          context,
          listen: false,
        );

    print("SECTION ID = $sectionId");

    final labs = await subService.getLabs(sectionId);

    print("LABS = $labs");

    setState(() {
      _labs = labs;

      _selectedLabId = null;
      _selectedLab = null;
    });
  }

  void _executeRegistration(
    BuildContext context,
    SubjectModel subject,
    String studentId,
    int sectionId,
    int labId,
  ) async {
    // Show loading indicator
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(
        child: CircularProgressIndicator(color: Color(0xFF003D7C)),
      ),
    );

    final subService = Provider.of<SubjectService>(context, listen: false);
    final error = await subService.registerForSubject(studentId, subject,sectionId,labId,);

    if (mounted) {
      Navigator.pop(context); // Dismiss loading spinner
      if (error == null) {
        // Success
        Navigator.pushReplacementNamed(
          context,
          '/registration-success',
          arguments: subject,
        );
      } else {
        // Failed
        Navigator.pushReplacementNamed(
          context,
          '/registration-failed',
          arguments: {'subject': subject, 'reason': error},
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = Provider.of<AuthService>(context).currentUser;
    final subService = Provider.of<SubjectService>(context);

    if (user == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: Text(
          'Register Subjects',
          style: GoogleFonts.outfit(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        backgroundColor: const Color(0xFF003D7C),
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Column(
        children: [
          // Search Banner Container
          Container(
            padding: const EdgeInsets.all(16.0),
            color: const Color(0xFF003D7C),
            child: TextField(
              controller: _searchController,
              onChanged: (val) {
                setState(() {
                  _searchQuery = val.trim().toLowerCase();
                });
              },
              style: GoogleFonts.inter(color: Colors.black),
              decoration: InputDecoration(
                filled: true,
                fillColor: Colors.white,
                hintText: 'Search by Code or Subject Name...',
                hintStyle: GoogleFonts.inter(color: Colors.grey[500]),
                prefixIcon: const Icon(Icons.search, color: Color(0xFF003D7C)),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear, color: Colors.grey),
                        onPressed: () {
                          _searchController.clear();
                          setState(() {
                            _searchQuery = '';
                          });
                        },
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(vertical: 0),
              ),
            ),
          ),

          // Subjects Stream list
          Expanded(
            child: StreamBuilder<List<SubjectModel>>(
              stream: subService.getAvailableSubjectsStream(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(color: Color(0xFF003D7C)),
                  );
                }
                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return Center(
                    child: Text(
                      'No subjects available at the moment.',
                      style: GoogleFonts.inter(color: Colors.grey[600]),
                    ),
                  );
                }

                // Filter items and exclude co-curriculum codes (UQU...)
                final list = snapshot.data!.where((s) {
                  final codeUp = s.subjectCode.toUpperCase();
                  // Exclude curriculum offerings identified by code prefix 'UQU'
                  if (codeUp.startsWith('UQU')) return false;
                  return s.subjectCode.toLowerCase().contains(_searchQuery) ||
                      s.subjectName.toLowerCase().contains(_searchQuery);
                }).toList();

                if (list.isEmpty) {
                  return Center(
                    child: Text(
                      'No matching subjects found.',
                      style: GoogleFonts.inter(color: Colors.grey[600]),
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(16.0),
                  itemCount: list.length,
                  itemBuilder: (context, index) {
                    final sub = list[index];
                    return _buildSubjectCard(context, sub, user.uid);
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSubjectCard(
    BuildContext context,
    SubjectModel subject,
    String studentId,
  ) {
    Color slotColor = Colors.green[700]!;
    if (subject.availableSlot <= 0) {
      slotColor = Colors.red[700]!;
    } else if (subject.availableSlot <= 5) {
      slotColor = Colors.orange[700]!;
    }

    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 14),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Colors.grey.withValues(alpha: 0.08)),
      ),
      child: InkWell(
        onTap: () => _showSubjectDetails(context, subject, studentId),
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Code & Slots tag
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF00ACB8).withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      subject.subjectCode,
                      style: GoogleFonts.inter(
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF00838F),
                        fontSize: 12,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: slotColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      subject.availableSlot <= 0
                          ? 'No Slots Left'
                          : '${subject.availableSlot} Slots Left',
                      style: GoogleFonts.inter(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: slotColor,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Title
              Text(
                subject.subjectName,
                style: GoogleFonts.outfit(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF003D7C),
                ),
              ),
              const SizedBox(height: 8),

              // Details snippet
              Row(
                children: [
                  Icon(Icons.schedule, size: 14, color: Colors.grey[500]),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      subject.schedule,
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        color: Colors.grey[600],
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    '${subject.creditHour} Credits',
                    style: GoogleFonts.outfit(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey[700],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
