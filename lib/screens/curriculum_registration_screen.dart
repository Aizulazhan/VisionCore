import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../services/subject_service.dart';
import '../services/application_service.dart';
import '../services/auth_service.dart';
import '../models/application_model.dart';
import '../models/subject_model.dart';
import '../utils/credit_utils.dart';

class CurriculumRegistrationScreen extends StatefulWidget {
  const CurriculumRegistrationScreen({super.key});

  @override
  State<CurriculumRegistrationScreen> createState() =>
      _CurriculumRegistrationScreenState();
}

class _CurriculumRegistrationScreenState
    extends State<CurriculumRegistrationScreen> {
  static const int maxCurriculumCATS = 2;

  bool _isLoadingApplications = true;
  String? _applicationsError;
  List<ApplicationModel> _myCurriculumApplications = [];
  final Map<String, ApplicationModel> _applicationByItemId = {};
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _loadMyCurriculumApplications();
    _searchController.addListener(() {
      setState(() {
        _searchQuery = _searchController.text.trim();
      });
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Widget _buildSearchField() {
    return TextField(
      controller: _searchController,
      textInputAction: TextInputAction.search,
      decoration: InputDecoration(
        hintText: 'Search classes by code, name, or lecturer',
        prefixIcon: const Icon(Icons.search, color: Color(0xFF003D7C)),
        suffixIcon: _searchQuery.isNotEmpty
            ? IconButton(
                icon: const Icon(Icons.clear, color: Color(0xFF003D7C)),
                onPressed: () {
                  _searchController.clear();
                },
              )
            : null,
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
      ),
      onSubmitted: (_) {
        setState(() {
          _searchQuery = _searchController.text.trim();
        });
      },
    );
  }

  Future<void> _loadMyCurriculumApplications() async {
    final auth = Provider.of<AuthService>(context, listen: false);
    final appService = Provider.of<ApplicationService>(context, listen: false);
    final user = auth.currentUser;
    if (user == null) return;

    setState(() {
      _isLoadingApplications = true;
      _applicationsError = null;
    });

    try {
      final applications = await appService.getMyCurriculumApplications(
        user.uid,
      );
      setState(() {
        _myCurriculumApplications = applications;
        _applicationByItemId.clear();
        for (final app in applications) {
          _applicationByItemId[app.itemId] = app;
        }
      });
    } catch (e) {
      setState(() {
        _applicationsError = e.toString();
      });
    } finally {
      setState(() {
        _isLoadingApplications = false;
      });
    }
  }

  Future<void> _registerCoCurriculum(SubjectModel subject) async {
    final localContext = context;
    final auth = Provider.of<AuthService>(localContext, listen: false);
    final appService = Provider.of<ApplicationService>(
      localContext,
      listen: false,
    );
    final user = auth.currentUser;

    if (user == null) return;

    if (subject.creditHour > maxCurriculumCATS) {
      if (!mounted) return;
      ScaffoldMessenger.of(localContext).showSnackBar(
        SnackBar(
          content: Text(
            'Cannot register ${subject.subjectCode}: max $maxCurriculumCATS CATS.',
          ),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (subject.availableSlot <= 0) {
      if (!mounted) return;
      ScaffoldMessenger.of(localContext).showSnackBar(
        const SnackBar(
          content: Text('Failed: Subject is fully registered.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final confirm = await showDialog<bool>(
      context: localContext,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Confirm Registration'),
        content: Text(
          'Do you want to apply for ${subject.subjectCode} - ${subject.subjectName}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Apply'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    final error = await appService.submitCurriculumApplication(
      studentId: user.uid,
      studentName: user.name,
      studentMatricId: user.matricId,
      itemId: subject.subjectId,
      itemCode: subject.subjectCode,
      itemName: subject.subjectName,
      credits: subject.creditHour,
    );

    if (!mounted) return;

    if (error == null) {
      await _loadMyCurriculumApplications();
      if (!localContext.mounted) return;
      // Navigate to success screen (reuse same full-screen design)
      Navigator.of(localContext).pushReplacementNamed(
        '/registration-success',
        arguments: {'subject': subject, 'isCurriculum': true},
      );
    } else {
      if (!localContext.mounted) return;
      // Navigate to failed screen with reason
      Navigator.of(localContext).pushReplacementNamed(
        '/registration-failed',
        arguments: {'subject': subject, 'reason': error},
      );
    }
  }

  Future<void> _dropApprovedCurriculumApplication(ApplicationModel app) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Drop Co-Curriculum'),
        content: Text('Are you sure you want to drop ${app.itemCode}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Drop'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;
    if (!mounted) return;

    final appService = Provider.of<ApplicationService>(context, listen: false);
    final error = await appService.dropCurriculumApplication(app.applicationId);
    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);

    if (error == null) {
      await _loadMyCurriculumApplications();
      if (!mounted) return;
      messenger.showSnackBar(
        SnackBar(
          content: Text('Dropped ${app.itemCode} successfully.'),
          backgroundColor: Colors.orange[700],
        ),
      );
    } else {
      messenger.showSnackBar(
        SnackBar(
          content: Text('Failed to drop: $error'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _showCurriculumDetailsDialog(ApplicationModel app) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          '${app.itemCode} Details',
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
              app.itemName,
              style: GoogleFonts.outfit(
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'Class Code: ${app.itemCode}',
              style: GoogleFonts.inter(fontSize: 13, color: Colors.grey[700]),
            ),
            const SizedBox(height: 6),
            Text(
              'CATS: ${app.credits}',
              style: GoogleFonts.inter(fontSize: 13, color: Colors.grey[700]),
            ),
            const SizedBox(height: 6),
            Text(
              'Status: ${app.status[0].toUpperCase()}${app.status.substring(1)}',
              style: GoogleFonts.inter(fontSize: 13, color: Colors.grey[700]),
            ),
            const SizedBox(height: 6),
            Text(
              'Applied: ${app.applicationDate.toString().split(' ')[0]}',
              style: GoogleFonts.inter(fontSize: 13, color: Colors.grey[700]),
            ),
            if ((app.lecturer?.isNotEmpty ?? false) ||
                (app.venue?.isNotEmpty ?? false) ||
                (app.schedule?.isNotEmpty ?? false)) ...[
              const SizedBox(height: 10),
              if (app.lecturer?.isNotEmpty ?? false)
                Text(
                  'Lecturer: ${app.lecturer}',
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    color: Colors.grey[700],
                  ),
                ),
              if (app.venue?.isNotEmpty ?? false)
                Text(
                  'Venue: ${app.venue}',
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    color: Colors.grey[700],
                  ),
                ),
              if (app.schedule?.isNotEmpty ?? false)
                Text(
                  'Schedule: ${app.schedule}',
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    color: Colors.grey[700],
                  ),
                ),
            ],
            if (app.approvalDate != null) ...[
              const SizedBox(height: 6),
              Text(
                'Approved: ${app.approvalDate!.toString().split(' ')[0]}',
                style: GoogleFonts.inter(fontSize: 13, color: Colors.grey[700]),
              ),
            ],
            if (app.approvalNotes != null && app.approvalNotes!.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 8.0),
                child: Text(
                  'Notes: ${app.approvalNotes}',
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    color: Colors.grey[700],
                  ),
                ),
              ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: const Color(0xFFF5F7FA),
        appBar: AppBar(
          title: Text(
            'Co-Curriculum registration',
            style: GoogleFonts.outfit(
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          backgroundColor: const Color(0xFF003D7C),
          iconTheme: const IconThemeData(color: Colors.white),
          bottom: TabBar(
            indicatorColor: const Color(0xFF00ACB8),
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white60,
            labelStyle: GoogleFonts.outfit(fontWeight: FontWeight.bold),
            tabs: const [
              Tab(
                text: 'Available Classes',
                icon: Icon(Icons.add_circle_outline),
              ),
              Tab(
                text: 'My Registrations',
                icon: Icon(Icons.check_circle_outline),
              ),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            // Available tab - curriculums stream
            Consumer<SubjectService>(
              builder: (context, subService, _) => StreamBuilder<List<SubjectModel>>(
                stream: subService.getAvailableCurriculumsStream(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(
                      child: CircularProgressIndicator(
                        color: Color(0xFF003D7C),
                      ),
                    );
                  }

                  final curriculums = snapshot.data ?? [];

                  if (curriculums.isEmpty) {
                    return Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(16),
                          child: _buildSearchField(),
                        ),
                        Expanded(
                          child: Center(
                            child: Text(
                              'No co-curricular classes available.',
                              style: GoogleFonts.inter(color: Colors.grey[600]),
                            ),
                          ),
                        ),
                      ],
                    );
                  }

                  final filteredCurriculums = curriculums.where((subject) {
                    if (_searchQuery.isEmpty) return true;
                    final query = _searchQuery.toLowerCase();
                    return subject.subjectCode.toLowerCase().contains(query) ||
                        subject.subjectName.toLowerCase().contains(query) ||
                        subject.lecturer.toLowerCase().contains(query);
                  }).toList();

                  return Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: _buildSearchField(),
                      ),
                      if (filteredCurriculums.isEmpty)
                        Expanded(
                          child: Center(
                            child: Text(
                              'No classes match your search.',
                              style: GoogleFonts.inter(color: Colors.grey[600]),
                            ),
                          ),
                        )
                      else
                        Expanded(
                          child: ListView.builder(
                            padding: const EdgeInsets.all(16),
                            itemCount: filteredCurriculums.length,
                            itemBuilder: (context, index) {
                              final subject = filteredCurriculums[index];
                              final application =
                                  _applicationByItemId[subject.subjectId];
                              final hasSlots = subject.availableSlot > 0;
                              final isApproved =
                                  application?.status == 'approved';
                              final isPending =
                                  application?.status == 'pending';
                              final isRejected =
                                  application?.status == 'rejected';
                              final canApply =
                                  !isApproved &&
                                  !isPending &&
                                  hasSlots &&
                                  !_isLoadingApplications;

                              return Card(
                                margin: const EdgeInsets.only(bottom: 12),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.all(16.0),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 10,
                                              vertical: 4,
                                            ),
                                            decoration: BoxDecoration(
                                              color: const Color(
                                                0xFF00ACB8,
                                              ).withValues(alpha: 0.12),
                                              borderRadius:
                                                  BorderRadius.circular(8),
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
                                          Text(
                                            isApproved
                                                ? 'Approved'
                                                : isPending
                                                ? 'Pending'
                                                : isRejected
                                                ? 'Rejected'
                                                : (hasSlots
                                                      ? '${subject.availableSlot} slots left'
                                                      : 'Fully Registered'),
                                            style: GoogleFonts.inter(
                                              fontSize: 12,
                                              fontWeight: FontWeight.bold,
                                              color: isApproved
                                                  ? Colors.green[700]
                                                  : isPending
                                                  ? Colors.orange[700]
                                                  : isRejected
                                                  ? Colors.red[700]
                                                  : (hasSlots
                                                        ? Colors.orange[700]
                                                        : Colors.red[700]),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 10),
                                      Text(
                                        subject.subjectName,
                                        style: GoogleFonts.outfit(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                          color: const Color(0xFF003D7C),
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        'Lecturer: ${subject.lecturer}\nVenue: ${subject.venue}\nSchedule: ${subject.schedule}',
                                        style: GoogleFonts.inter(
                                          fontSize: 12.5,
                                          color: Colors.grey[600],
                                          height: 1.4,
                                        ),
                                      ),
                                      const Divider(height: 20),
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        crossAxisAlignment:
                                            CrossAxisAlignment.center,
                                        children: [
                                          Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                '${formatCATS(subject.creditHour)} CATS',
                                                style: GoogleFonts.outfit(
                                                  fontWeight: FontWeight.bold,
                                                  color: Colors.grey[700],
                                                ),
                                              ),
                                              const SizedBox(height: 4),
                                              Text(
                                                'Max $maxCurriculumCATS CATS per subject',
                                                style: GoogleFonts.inter(
                                                  fontSize: 11,
                                                  color:
                                                      subject.creditHour >
                                                          maxCurriculumCATS
                                                      ? Colors.red
                                                      : Colors.grey[600],
                                                ),
                                              ),
                                            ],
                                          ),
                                          ElevatedButton(
                                            onPressed: canApply
                                                ? () => _registerCoCurriculum(
                                                    subject,
                                                  )
                                                : null,
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor: const Color(
                                                0xFF003D7C,
                                              ),
                                              foregroundColor: Colors.white,
                                              disabledBackgroundColor:
                                                  Colors.grey[300],
                                              shape: RoundedRectangleBorder(
                                                borderRadius:
                                                    BorderRadius.circular(8),
                                              ),
                                            ),
                                            child: Text(
                                              isApproved
                                                  ? 'REGISTERED'
                                                  : isPending
                                                  ? 'PENDING'
                                                  : isRejected
                                                  ? 'REAPPLY'
                                                  : 'APPLY',
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                    ],
                  );
                },
              ),
            ),

            // Registered tab - show student curriculum applications
            Builder(
              builder: (context) {
                if (_isLoadingApplications) {
                  return const Center(
                    child: CircularProgressIndicator(color: Color(0xFF003D7C)),
                  );
                }

                if (_applicationsError != null) {
                  return Center(
                    child: Text(
                      'Failed to load registrations: $_applicationsError',
                      style: GoogleFonts.inter(color: Colors.red),
                    ),
                  );
                }

                if (_myCurriculumApplications.isEmpty) {
                  return Center(
                    child: Text(
                      'No curriculum applications yet.',
                      style: GoogleFonts.inter(color: Colors.grey[600]),
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _myCurriculumApplications.length,
                  itemBuilder: (context, index) {
                    final app = _myCurriculumApplications[index];
                    final isApproved = app.status == 'approved';
                    final isPending = app.status == 'pending';

                    final statusColor = isApproved
                        ? Colors.green.shade700
                        : isPending
                        ? Colors.orange.shade700
                        : Colors.red.shade700;

                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  '${app.itemCode} - ${app.itemName}',
                                  style: GoogleFonts.outfit(
                                    fontWeight: FontWeight.bold,
                                    color: const Color(0xFF003D7C),
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: statusColor.withValues(alpha: 0.14),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    isApproved
                                        ? 'Approved'
                                        : isPending
                                        ? 'Pending'
                                        : 'Rejected',
                                    style: GoogleFonts.inter(
                                      color: statusColor,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Applied ${app.applicationDate.toString().split(' ')[0]}',
                              style: GoogleFonts.inter(
                                fontSize: 12,
                                color: Colors.grey[600],
                              ),
                            ),
                            if (app.approvalNotes != null &&
                                app.approvalNotes!.isNotEmpty)
                              Padding(
                                padding: const EdgeInsets.only(top: 8.0),
                                child: Text(
                                  'Notes: ${app.approvalNotes}',
                                  style: GoogleFonts.inter(
                                    fontSize: 12,
                                    color: Colors.grey[700],
                                  ),
                                ),
                              ),
                            const SizedBox(height: 16),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                TextButton.icon(
                                  onPressed: () =>
                                      _showCurriculumDetailsDialog(app),
                                  icon: const Icon(
                                    Icons.info_outline,
                                    color: Color(0xFF003D7C),
                                    size: 16,
                                  ),
                                  label: const Text(
                                    'View details',
                                    style: TextStyle(color: Color(0xFF003D7C)),
                                  ),
                                  style: TextButton.styleFrom(
                                    backgroundColor: const Color(0xFFE7F2FB),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                  ),
                                ),
                                if (isApproved) ...[
                                  const SizedBox(width: 12),
                                  TextButton.icon(
                                    onPressed: () =>
                                        _dropApprovedCurriculumApplication(app),
                                    icon: const Icon(
                                      Icons.delete_outline,
                                      color: Colors.red,
                                      size: 16,
                                    ),
                                    label: const Text(
                                      'Drop Class',
                                      style: TextStyle(color: Colors.red),
                                    ),
                                    style: TextButton.styleFrom(
                                      backgroundColor: Colors.red[50],
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
