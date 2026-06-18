import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../services/auth_service.dart';
import '../../services/subject_service.dart';

class RegisteredSubjectScreen extends StatefulWidget {
  const RegisteredSubjectScreen({super.key});

  @override
  State<RegisteredSubjectScreen> createState() =>
      _RegisteredSubjectScreenState();
}

class _RegisteredSubjectScreenState extends State<RegisteredSubjectScreen> {
  List<dynamic> _registrations = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadRegistrations();
  }

  Future<void> _loadRegistrations() async {
    final user = Provider.of<AuthService>(context, listen: false).currentUser;
    if (user == null) {
      debugPrint('USER IS NULL'); // ← tambah
      return;
    }

    debugPrint('Loading registrations for: ${user.uid}'); // ← tambah

    final subService = Provider.of<SubjectService>(context, listen: false);

    try {
      final data = await subService.getRegistrations(user.uid);
      debugPrint('Got ${data.length} registrations'); // ← tambah
      setState(() {
        _registrations = data;
        _isLoading = false;
      });
    } catch (e) {
      debugPrint('Error: $e'); // ← tambah
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  void _confirmDrop(BuildContext context, Map<String, dynamic> reg) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20)),
        title: Text(
          'Drop Subject?',
          style: GoogleFonts.outfit(fontWeight: FontWeight.bold),
        ),
        content: Text(
          'Are you sure you want to drop '
          '${reg['subjectName'] ?? 'this subject'}? '
          'This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel',
                style: GoogleFonts.outfit(color: Colors.grey)),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              await _executeDrop(
                context,
                // gunakan registration_id dari API
                reg['registrationId'].toString(),
                reg['subject_name'] ?? '',
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
            child: Text('Drop',
                style: GoogleFonts.outfit(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Future<void> _executeDrop(
    BuildContext context,
    String registrationId,
    String subjectName,
  ) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(
          child: CircularProgressIndicator(color: Color(0xFF003D7C))),
    );

    final subService = Provider.of<SubjectService>(context, listen: false);
    final error = await subService.dropSubject(registrationId);

    if (!mounted) return;
    Navigator.pop(context);
    if (error == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('$subjectName has been dropped.'),
          backgroundColor: Colors.green,
        ),
      );
      _loadRegistrations();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to drop: $error'),
          backgroundColor: Colors.red,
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
          'My Subjects',
          style: GoogleFonts.outfit(
              fontWeight: FontWeight.bold, color: Colors.white),
        ),
        backgroundColor: const Color(0xFF003D7C),
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: _isLoading
          ? const Center(
              child:
                  CircularProgressIndicator(color: Color(0xFF003D7C)))
          : _error != null
              ? Center(child: Text('Error: $_error'))
              : _registrations.isEmpty
                  ? Center(
                      child: Text(
                        'No registered subjects yet.',
                        style: GoogleFonts.inter(color: Colors.grey),
                      ),
                    )
                  : Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(
                              16, 16, 16, 4),
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              'REGISTERED SUBJECTS',
                              style: GoogleFonts.inter(
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                                color: Colors.grey,
                                letterSpacing: 1.2,
                              ),
                            ),
                          ),
                        ),
                        Expanded(
                          child: ListView.builder(
                            padding: const EdgeInsets.all(16),
                            itemCount: _registrations.length,
                            itemBuilder: (context, index) {
                              final reg = _registrations[index]
                                  as Map<String, dynamic>;
                              return _buildRegCard(context, reg);
                            },
                          ),
                        ),
                      ],
                    ),
    );
  }

  Widget _buildRegCard(
      BuildContext context, Map<String, dynamic> reg) {
    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Colors.grey.withValues(alpha: 0.15)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    reg['subjectCode'] ?? '',
                    style: GoogleFonts.inter(
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF00838F),
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    reg['subjectName'] ?? '',
                    style: GoogleFonts.outfit(
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF003D7C),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${reg['creditHour'] ?? '-'} Credit Hours'
                    ' - Section ${reg['sectionId']?.toString() ?? '-'}',
                    style: GoogleFonts.inter(
                        fontSize: 12, color: Colors.grey[600]),
                  ),
                ],
              ),
            ),
            ElevatedButton(
              onPressed: () => _confirmDrop(context, reg),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
              ),
              child: Text('Drop',
                  style: GoogleFonts.outfit(
                      fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }
}