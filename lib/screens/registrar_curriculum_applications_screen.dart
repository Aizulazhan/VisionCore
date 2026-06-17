import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../models/application_model.dart';
import '../services/application_service.dart';
import '../services/notification_service.dart';
import '../utils/credit_utils.dart';

class RegistrarCurriculumApplicationsScreen extends StatefulWidget {
  const RegistrarCurriculumApplicationsScreen({super.key});

  @override
  State<RegistrarCurriculumApplicationsScreen> createState() =>
      _RegistrarCurriculumApplicationsScreenState();
}

class _RegistrarCurriculumApplicationsScreenState
    extends State<RegistrarCurriculumApplicationsScreen> {
  late String _itemId;
  late String _itemCode;
  late Future<List<ApplicationModel>> _applicationsFuture;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args =
        ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    _itemId = args?['itemId']?.toString() ?? '';
    _itemCode = args?['itemCode']?.toString() ?? 'Curriculum';
    _applicationsFuture = _loadApplications();
  }

  Future<List<ApplicationModel>> _loadApplications() async {
    final appService = Provider.of<ApplicationService>(context, listen: false);
    final all = await appService.getPendingCurriculumApplications();
    return all
        .where((app) => app.type == 'curriculum' && app.itemId == _itemId)
        .toList();
  }

  Future<void> _refreshApplications() async {
    setState(() {
      _applicationsFuture = _loadApplications();
    });
  }

  Future<void> _processApplication(
    ApplicationModel application,
    bool approve,
    String notes,
  ) async {
    final appService = Provider.of<ApplicationService>(context, listen: false);
    final error = approve
        ? await appService.approveCurriculumApplication(
            application.applicationId,
            notes: notes,
          )
        : await appService.rejectCurriculumApplication(
            application.applicationId,
            notes: notes,
          );

    if (mounted) {
      if (error == null) {
        final notificationService = Provider.of<NotificationService>(
          context,
          listen: false,
        );
        notificationService.logNotification(
          approve ? 'Application approved' : 'Application rejected',
          approve
              ? '${application.studentName} (${application.studentMatricId}) has been approved for ${application.itemCode}.'
              : '${application.studentName} (${application.studentMatricId}) has been rejected for ${application.itemCode}.',
          type: approve ? 'info' : 'warning',
        );

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Application ${approve ? 'approved' : 'rejected'}.'),
            backgroundColor: approve ? Colors.green : Colors.orange,
          ),
        );
        await _refreshApplications();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed: $error'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _confirmAction(
    ApplicationModel application,
    bool approve,
  ) async {
    final notesController = TextEditingController();
    final decision = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Text(
            approve ? 'Approve Application' : 'Reject Application',
            style: GoogleFonts.outfit(
              fontWeight: FontWeight.bold,
              color: const Color(0xFF003D7C),
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${application.studentName} (${application.studentMatricId})',
                style: GoogleFonts.inter(fontSize: 13),
              ),
              const SizedBox(height: 8),
              Text(
                '${application.itemCode} - ${application.itemName}',
                style: GoogleFonts.outfit(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: notesController,
                decoration: InputDecoration(
                  labelText: approve ? 'Notes (optional)' : 'Rejection reason',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  contentPadding: const EdgeInsets.all(12),
                ),
                maxLines: 3,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              style: ElevatedButton.styleFrom(
                backgroundColor: approve ? const Color(0xFF00ACB8) : Colors.red,
              ),
              child: Text(approve ? 'Approve' : 'Reject'),
            ),
          ],
        );
      },
    );

    if (decision == true) {
      await _processApplication(application, approve, notesController.text);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: Text(
          'Applications for $_itemCode',
          style: GoogleFonts.outfit(fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFF003D7C),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        child: FutureBuilder<List<ApplicationModel>>(
          future: _applicationsFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              return Center(
                child: Text(
                  'Error loading applications: ${snapshot.error}',
                  style: GoogleFonts.inter(color: Colors.red),
                ),
              );
            }

            final applications = snapshot.data ?? [];
            if (applications.isEmpty) {
              return Center(
                child: Text(
                  'No student applications for this curriculum offering.',
                  style: GoogleFonts.inter(color: Colors.grey[600]),
                ),
              );
            }

            return RefreshIndicator(
              onRefresh: _refreshApplications,
              child: ListView.builder(
                itemCount: applications.length,
                itemBuilder: (context, index) {
                  final app = applications[index];
                  return Container(
                    margin: const EdgeInsets.only(bottom: 14),
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: const Color.fromRGBO(0, 0, 0, 0.04),
                          blurRadius: 18,
                          offset: const Offset(0, 10),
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
                              app.studentName,
                              style: GoogleFonts.outfit(
                                fontWeight: FontWeight.w700,
                                color: const Color(0xFF1A2B4A),
                              ),
                            ),
                            Text(
                              app.studentMatricId,
                              style: GoogleFonts.inter(
                                fontSize: 12,
                                color: Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(
                          '${formatCATS(app.credits)} CATS · Applied ${app.applicationDate.toString().split(' ')[0]}',
                          style: GoogleFonts.inter(
                            fontSize: 12,
                            color: Colors.grey[700],
                          ),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: ElevatedButton(
                                onPressed: () => _confirmAction(app, false),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.red[600],
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                ),
                                child: Text(
                                  'Reject',
                                  style: GoogleFonts.outfit(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: ElevatedButton(
                                onPressed: () => _confirmAction(app, true),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF00ACB8),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                ),
                                child: Text(
                                  'Approve',
                                  style: GoogleFonts.outfit(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                },
              ),
            );
          },
        ),
      ),
    );
  }
}
