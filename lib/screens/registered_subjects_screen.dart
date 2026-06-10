import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/registration_model.dart';
import '../services/auth_service.dart';
import '../services/subject_service.dart';

class RegisteredSubjectsScreen extends StatefulWidget {
  const RegisteredSubjectsScreen({super.key});

  @override
  State<RegisteredSubjectsScreen> createState() =>
      _RegisteredSubjectsScreenState();
}

class _RegisteredSubjectsScreenState extends State<RegisteredSubjectsScreen> {
  void _confirmDrop(BuildContext context, RegistrationModel reg) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          'Drop Subject',
          style: GoogleFonts.outfit(
            fontWeight: FontWeight.bold,
            color: Colors.red[900],
          ),
        ),
        content: RichText(
          text: TextSpan(
            style: GoogleFonts.inter(color: Colors.black87, fontSize: 14),
            children: [
              const TextSpan(text: 'Are you sure you want to drop '),
              TextSpan(
                text: '${reg.subjectName} (${reg.subjectCode})',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              const TextSpan(
                text:
                    '?\n\nThis will remove the course from your schedule and free up a registration slot.',
              ),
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
              _executeDrop(context, reg);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red[700],
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: Text(
              'Drop Course',
              style: GoogleFonts.outfit(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  void _executeDrop(BuildContext context, RegistrationModel reg) async {
    // Show spinner
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) =>
          const Center(child: CircularProgressIndicator(color: Colors.red)),
    );

    final subService = Provider.of<SubjectService>(context, listen: false);
    final error = await subService.dropSubject(
      reg.registrationId,
      reg.subjectId,
    );

    if (mounted) {
      Navigator.pop(context); // Dismiss spinner
      if (error == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.check_circle_outline, color: Colors.white),
                const SizedBox(width: 8),
                Expanded(
                  child: Text('Dropped ${reg.subjectCode} successfully.'),
                ),
              ],
            ),
            backgroundColor: Colors.green[700],
            behavior: SnackBarBehavior.floating,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(error),
            backgroundColor: Colors.red[700],
            behavior: SnackBarBehavior.floating,
          ),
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
          'Registered Subjects',
          style: GoogleFonts.outfit(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        backgroundColor: const Color(0xFF003D7C),
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: StreamBuilder<List<RegistrationModel>>(
        stream: subService.getRegisteredSubjectsStream(user.uid),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: Color(0xFF003D7C)),
            );
          }

          int totalCredits = 0;
          List<RegistrationModel> registeredList = [];

          if (snapshot.hasData && snapshot.data != null) {
            registeredList = snapshot.data!;
            for (var r in registeredList) {
              totalCredits += r.creditHour;
            }
          }

          if (registeredList.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(28.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.menu_book, size: 70, color: Colors.grey[400]),
                    const SizedBox(height: 16),
                    Text(
                      'No subjects registered yet.',
                      style: GoogleFonts.outfit(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey[700],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Navigate to "Subject Registration" from the dashboard to enroll in classes.',
                      style: GoogleFonts.inter(
                        fontSize: 13,
                        color: Colors.grey[500],
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            );
          }

          return Column(
            children: [
              // Credits progress indicator banner
              Container(
                padding: const EdgeInsets.all(20.0),
                decoration: BoxDecoration(
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withValues(alpha: 0.04),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Total Registered Credits',
                          style: GoogleFonts.outfit(
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                            color: const Color(0xFF003D7C),
                          ),
                        ),
                        Text(
                          '$totalCredits / 20 Credits',
                          style: GoogleFonts.outfit(
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                            color: const Color(0xFF00ACB8),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: LinearProgressIndicator(
                        value: totalCredits / 20.0,
                        backgroundColor: Colors.grey[200],
                        valueColor: AlwaysStoppedAnimation<Color>(
                          totalCredits >= 18
                              ? const Color(0xFFFFA000)
                              : const Color(0xFF00ACB8),
                        ),
                        minHeight: 8,
                      ),
                    ),
                  ],
                ),
              ),

              // Registered Subjects List
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(16.0),
                  itemCount: registeredList.length,
                  itemBuilder: (context, index) {
                    final reg = registeredList[index];
                    return _buildRegisteredCard(context, reg);
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildRegisteredCard(BuildContext context, RegistrationModel reg) {
    // format date nicely
    final formattedDate = DateFormat(
      'dd MMM yyyy, hh:mm a',
    ).format(reg.registrationDate);

    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 14),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Colors.grey.withValues(alpha: 0.08)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Subject Code Badge
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF003D7C).withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    reg.subjectCode,
                    style: GoogleFonts.inter(
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF003D7C),
                      fontSize: 12,
                    ),
                  ),
                ),
                Text(
                  '${reg.creditHour} Credits',
                  style: GoogleFonts.outfit(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey[700],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Course Name
            Text(
              reg.subjectName,
              style: GoogleFonts.outfit(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF003D7C),
              ),
            ),
            const SizedBox(height: 12),

            // Class Schedule
            Row(
              children: [
                Icon(Icons.calendar_month, size: 14, color: Colors.grey[500]),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'Schedule: ${reg.schedule}',
                    style: GoogleFonts.inter(
                      fontSize: 12.5,
                      color: Colors.grey[600],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),

            // Registration Date
            Row(
              children: [
                Icon(
                  Icons.check_circle_outline,
                  size: 14,
                  color: Colors.grey[500],
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'Enrolled: $formattedDate',
                    style: GoogleFonts.inter(
                      fontSize: 12.5,
                      color: Colors.grey[600],
                    ),
                  ),
                ),
              ],
            ),
            const Divider(height: 24),

            // Drop Button
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: () => _confirmDrop(context, reg),
                icon: const Icon(
                  Icons.delete_outline,
                  size: 18,
                  color: Colors.red,
                ),
                label: Text(
                  'DROP SUBJECT',
                  style: GoogleFonts.outfit(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                    color: Colors.red[700],
                  ),
                ),
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  backgroundColor: Colors.red[50],
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
