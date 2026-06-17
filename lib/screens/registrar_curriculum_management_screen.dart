import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/application_model.dart';
import '../models/subject_model.dart';
import '../services/application_service.dart';
import '../services/auth_service.dart';
import '../services/subject_service.dart';
import '../utils/credit_utils.dart';

class RegistrarCurriculumManagementScreen extends StatefulWidget {
  const RegistrarCurriculumManagementScreen({super.key});

  @override
  State<RegistrarCurriculumManagementScreen> createState() =>
      _RegistrarCurriculumManagementScreenState();
}

class _RegistrarCurriculumManagementScreenState
    extends State<RegistrarCurriculumManagementScreen> {
  final _formKey = GlobalKey<FormState>();
  final _codeController = TextEditingController();
  final _nameController = TextEditingController();
  final _lecturerController = TextEditingController();
  final _venueController = TextEditingController();
  final _scheduleController = TextEditingController();
  final _creditsController = TextEditingController(text: '2');
  final _slotsController = TextEditingController(text: '10');
  final ScrollController _scrollController = ScrollController();
  late Future<List<ApplicationModel>> _pendingApplicationsFuture;

  @override
  void initState() {
    super.initState();
    _pendingApplicationsFuture = Future.value([]);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      setState(() {
        _pendingApplicationsFuture = Provider.of<ApplicationService>(
          context,
          listen: false,
        ).getPendingCurriculumApplications();
      });
    });
  }

  @override
  void dispose() {
    _codeController.dispose();
    _nameController.dispose();
    _lecturerController.dispose();
    _venueController.dispose();
    _scheduleController.dispose();
    _creditsController.dispose();
    _slotsController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _addCurriculumOffering() async {
    if (!_formKey.currentState!.validate()) return;

    final subjectService = Provider.of<SubjectService>(context, listen: false);

    final subject = SubjectModel(
      subjectId: '',
      subjectCode: _codeController.text.trim().toUpperCase(),
      subjectName: _nameController.text.trim(),
      creditHour: int.tryParse(_creditsController.text.trim()) ?? 2,
      lecturer: _lecturerController.text.trim(),
      venue: _venueController.text.trim(),
      schedule: _scheduleController.text.trim(),
      availableSlot: int.tryParse(_slotsController.text.trim()) ?? 10,
      status: 'active',
    );

    final error = await subjectService.addSubject(subject, type: 'curriculum');

    if (!mounted) return;

    if (error == null) {
      _codeController.clear();
      _nameController.clear();
      _lecturerController.clear();
      _venueController.clear();
      _scheduleController.clear();
      _creditsController.text = '2';
      _slotsController.text = '10';

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Curriculum offering saved to database.'),
          backgroundColor: const Color(0xFF00ACB8),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to save: $error'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final authService = Provider.of<AuthService>(context);
    final user = authService.currentUser;

    if (user == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: Text(
          'Curriculum Management',
          style: GoogleFonts.outfit(fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFF003D7C),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.white),
            onPressed: () {
              authService.signOut();
              Navigator.pushReplacementNamed(context, '/login');
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        controller: _scrollController,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Create a new co-curriculum class',
              style: GoogleFonts.outfit(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF1A2B4A),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Add venue, schedule, lecturer, CATS and seats for new curriculum offerings.',
              style: GoogleFonts.inter(
                fontSize: 13,
                color: const Color(0xFF65748B),
                height: 1.5,
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: const Color.fromRGBO(0, 0, 0, 0.05),
                    blurRadius: 18,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: _buildInputField(
                            controller: _codeController,
                            label: 'Code',
                            hint: 'UQU1052',
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildInputField(
                            controller: _nameController,
                            label: 'Class Name',
                            hint: 'Debate Club',
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _buildInputField(
                            controller: _lecturerController,
                            label: 'Lecturer',
                            hint: 'Mr. Azlan Shah',
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildInputField(
                            controller: _venueController,
                            label: 'Venue',
                            hint: 'Sports Hall',
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: GestureDetector(
                            onTap: () async {
                              if (!mounted) return;
                              final localContext = context;

                              // Pick date
                              final date = await showDatePicker(
                                context: localContext,
                                firstDate: DateTime.now().subtract(
                                  const Duration(days: 365),
                                ),
                                lastDate: DateTime.now().add(
                                  const Duration(days: 365 * 2),
                                ),
                                initialDate: DateTime.now(),
                              );
                              if (date == null) return;
                              if (!localContext.mounted) return;

                              // Pick start time
                              if (!localContext.mounted) return;
                              final start = await showTimePicker(
                                context: localContext,
                                initialTime: const TimeOfDay(
                                  hour: 9,
                                  minute: 0,
                                ),
                              );
                              if (start == null) return;
                              if (!localContext.mounted) return;

                              // Pick end time
                              final end = await showTimePicker(
                                context: localContext,
                                initialTime: TimeOfDay(
                                  hour: (start.hour + 1) % 24,
                                  minute: start.minute,
                                ),
                              );
                              if (end == null) return;
                              if (!localContext.mounted) return;

                              final startDt = DateTime(
                                date.year,
                                date.month,
                                date.day,
                                start.hour,
                                start.minute,
                              );
                              final endDt = DateTime(
                                date.year,
                                date.month,
                                date.day,
                                end.hour,
                                end.minute,
                              );
                              final formatted =
                                  '${DateFormat('EEE, d MMM yyyy').format(date)} ${DateFormat.jm().format(startDt)} - ${DateFormat.jm().format(endDt)}';
                              setState(() {
                                _scheduleController.text = formatted;
                              });
                            },
                            child: AbsorbPointer(
                              child: _buildInputField(
                                controller: _scheduleController,
                                label: 'Schedule',
                                hint: 'Tap to pick date & time',
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Row(
                            children: [
                              Expanded(
                                child: _buildInputField(
                                  controller: _creditsController,
                                  label: 'CATS',
                                  hint: '0.5',
                                  keyboardType: TextInputType.number,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _buildInputField(
                                  controller: _slotsController,
                                  label: 'Slots',
                                  hint: '20',
                                  keyboardType: TextInputType.number,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _addCurriculumOffering,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF003D7C),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                        child: Text(
                          'Create',
                          style: GoogleFonts.outfit(
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Current Curriculum Offerings',
              style: GoogleFonts.outfit(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF1A2B4A),
              ),
            ),
            const SizedBox(height: 12),
            FutureBuilder<List<ApplicationModel>>(
              future: _pendingApplicationsFuture,
              builder: (context, pendingSnapshot) {
                if (pendingSnapshot.connectionState ==
                    ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (pendingSnapshot.hasError) {
                  return Text(
                    'Error loading application totals: ${pendingSnapshot.error}',
                    style: GoogleFonts.inter(color: Colors.red),
                  );
                }

                final pendingApplications = pendingSnapshot.data ?? [];
                final Map<String, List<ApplicationModel>>
                applicationsByOffering = {};
                for (final app in pendingApplications) {
                  if (app.type != 'curriculum') continue;
                  applicationsByOffering
                      .putIfAbsent(app.itemId, () => [])
                      .add(app);
                }

                return StreamBuilder<List<SubjectModel>>(
                  stream: Provider.of<SubjectService>(
                    context,
                  ).getAvailableCurriculumsStream(),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    if (snapshot.hasError) {
                      return Text(
                        'Error loading curriculum offerings: ${snapshot.error}',
                        style: GoogleFonts.inter(color: Colors.red),
                      );
                    }
                    final offerings = snapshot.data ?? [];
                    if (offerings.isEmpty) {
                      return Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: const Color.fromRGBO(0, 0, 0, 0.04),
                              blurRadius: 20,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: Text(
                          'No curriculum offerings found in the database.',
                          style: GoogleFonts.inter(color: Colors.grey[700]),
                        ),
                      );
                    }
                    return Column(
                      children: offerings
                          .map(
                            (offering) => _buildOfferingCard(
                              offering,
                              applicationsByOffering[offering.subjectId] ?? [],
                              () => _openApplicationsPage(
                                offering.subjectId,
                                offering.subjectCode,
                              ),
                            ),
                          )
                          .toList(),
                    );
                  },
                );
              },
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildInputField({
    required TextEditingController controller,
    required String label,
    required String hint,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return 'Enter $label';
        }
        if ((label == 'Credits' || label == 'Slots') &&
            int.tryParse(value.trim()) == null) {
          return 'Enter a valid number';
        }
        return null;
      },
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        filled: true,
        fillColor: const Color(0xFFF8FAFC),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  Widget _buildOfferingCard(
    SubjectModel offering,
    List<ApplicationModel> applications,
    VoidCallback onViewApplications,
  ) {
    return Container(
      width: double.infinity,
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
                offering.subjectCode,
                style: GoogleFonts.outfit(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                  color: const Color(0xFF003D7C),
                ),
              ),
              Text(
                '${offering.availableSlot} slots',
                style: GoogleFonts.inter(
                  fontSize: 12,
                  color: offering.availableSlot > 0
                      ? Colors.green[700]
                      : Colors.red[700],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            offering.subjectName,
            style: GoogleFonts.outfit(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Lecturer: ${offering.lecturer}\nVenue: ${offering.venue}\nSchedule: ${offering.schedule}\nCATS: ${formatCATS(offering.creditHour)}',
            style: GoogleFonts.inter(
              fontSize: 13,
              color: Colors.grey[700],
              height: 1.5,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                applications.isNotEmpty
                    ? '${applications.length} pending application${applications.length > 1 ? 's' : ''}'
                    : 'No pending applications',
                style: GoogleFonts.inter(
                  fontSize: 12,
                  color: applications.isNotEmpty
                      ? const Color(0xFF003D7C)
                      : Colors.grey[600],
                  fontWeight: FontWeight.w600,
                ),
              ),
              TextButton(
                onPressed: applications.isNotEmpty ? onViewApplications : null,
                style: TextButton.styleFrom(
                  foregroundColor: const Color(0xFF003D7C),
                ),
                child: const Text('View applications'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _openApplicationsPage(String itemId, String itemCode) {
    Navigator.pushNamed(
      context,
      '/registrar-curriculum-applications',
      arguments: {'itemId': itemId, 'itemCode': itemCode},
    );
  }
}
