import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class CreditClaimingScreen extends StatefulWidget {
  const CreditClaimingScreen({super.key});

  @override
  State<CreditClaimingScreen> createState() => _CreditClaimingScreenState();
}

class _CreditClaimingScreenState extends State<CreditClaimingScreen> {
  final _formKey = GlobalKey<FormState>();
  final _codeController = TextEditingController();
  final _nameController = TextEditingController();
  final _creditsController = TextEditingController();
  final _gradeController = TextEditingController();
  final _institutionController = TextEditingController();

  String _selectedCategory = 'Credit Transfer';
  final List<String> _categories = [
    'Credit Transfer',
    'Credit Exemption',
    'APEL (Prior Learning)',
  ];

  // Static list to maintain submitted claims during runtime session
  static final List<Map<String, dynamic>> _mockClaims = [
    {
      'code': 'SE1103',
      'name': 'Discrete Mathematics',
      'credits': 3,
      'category': 'Credit Transfer',
      'grade': 'A',
      'institution': 'Polytechnic Sultan Haji Ahmad Shah',
      'status': 'Approved',
    },
    {
      'code': 'SE1203',
      'name': 'Structured Programming',
      'credits': 3,
      'category': 'Credit Exemption',
      'grade': 'B+',
      'institution': 'Universiti Teknologi Malaysia',
      'status': 'Pending',
    },
  ];

  @override
  void dispose() {
    _codeController.dispose();
    _nameController.dispose();
    _creditsController.dispose();
    _gradeController.dispose();
    _institutionController.dispose();
    super.dispose();
  }

  void _submitClaim() {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _mockClaims.add({
        'code': _codeController.text.trim().toUpperCase(),
        'name': _nameController.text.trim(),
        'credits': int.parse(_creditsController.text.trim()),
        'category': _selectedCategory,
        'grade': _gradeController.text.trim().toUpperCase(),
        'institution': _institutionController.text.trim(),
        'status': 'Pending',
      });
    });

    _codeController.clear();
    _nameController.clear();
    _creditsController.clear();
    _gradeController.clear();
    _institutionController.clear();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Credit claim request submitted for verification.'),
        backgroundColor: Color(0xFF00ACB8),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: Text(
          'Credit Claiming (Transfer)',
          style: GoogleFonts.outfit(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        backgroundColor: const Color(0xFF003D7C),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Instruction Card
            Card(
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(
                  color: const Color(0xFF003D7C).withValues(alpha: 0.08),
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(18.0),
                child: Row(
                  children: [
                    const Icon(
                      Icons.info_outline,
                      color: Color(0xFF00ACB8),
                      size: 28,
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Text(
                        'Submit equivalent courses completed at previous institutions to claim credit hour transfer or exemptions.',
                        style: GoogleFonts.inter(
                          fontSize: 13,
                          color: Colors.grey[700],
                          height: 1.3,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Submission Form
            Text(
              'Submit New Credit Claim',
              style: GoogleFonts.outfit(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF003D7C),
              ),
            ),
            const SizedBox(height: 10),
            Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Course Code
                      TextFormField(
                        controller: _codeController,
                        decoration: const InputDecoration(
                          labelText: 'Claim Subject Code (e.g. SE2113)',
                        ),
                        validator: (val) => val == null || val.trim().isEmpty
                            ? 'Required'
                            : null,
                      ),
                      const SizedBox(height: 12),

                      // Course Name
                      TextFormField(
                        controller: _nameController,
                        decoration: const InputDecoration(
                          labelText: 'Subject Name',
                        ),
                        validator: (val) => val == null || val.trim().isEmpty
                            ? 'Required'
                            : null,
                      ),
                      const SizedBox(height: 12),

                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _creditsController,
                              decoration: const InputDecoration(
                                labelText: 'Credit Hours',
                              ),
                              keyboardType: TextInputType.number,
                              validator: (val) {
                                if (val == null || val.isEmpty) {
                                  return 'Required';
                                }
                                if (int.tryParse(val) == null) {
                                  return 'Must be a number';
                                }
                                return null;
                              },
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: TextFormField(
                              controller: _gradeController,
                              decoration: const InputDecoration(
                                labelText: 'Obtained Grade (e.g. A-)',
                              ),
                              validator: (val) =>
                                  val == null || val.trim().isEmpty
                                  ? 'Required'
                                  : null,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      // Origin Institution
                      TextFormField(
                        controller: _institutionController,
                        decoration: const InputDecoration(
                          labelText: 'Previous Institution name',
                        ),
                        validator: (val) => val == null || val.trim().isEmpty
                            ? 'Required'
                            : null,
                      ),
                      const SizedBox(height: 16),

                      // Category Dropdown
                      DropdownButtonFormField<String>(
                        initialValue: _selectedCategory,
                        decoration: const InputDecoration(
                          labelText: 'Claim Category',
                        ),
                        items: _categories.map((cat) {
                          return DropdownMenuItem(value: cat, child: Text(cat));
                        }).toList(),
                        onChanged: (val) => setState(
                          () => _selectedCategory = val ?? _categories.first,
                        ),
                      ),
                      const SizedBox(height: 24),

                      ElevatedButton(
                        onPressed: _submitClaim,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF003D7C),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: Text(
                          'SUBMIT CLAIM',
                          style: GoogleFonts.outfit(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 28),

            // Historic Claim List
            Text(
              'Credit Claim History',
              style: GoogleFonts.outfit(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF003D7C),
              ),
            ),
            const SizedBox(height: 10),
            ..._mockClaims.map((claim) {
              final isApproved = claim['status'] == 'Approved';
              final badgeColor = isApproved ? Colors.green : Colors.orange;

              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 8,
                  ),
                  title: Text(
                    '${claim['code']} - ${claim['name']}',
                    style: GoogleFonts.outfit(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                      color: const Color(0xFF003D7C),
                    ),
                  ),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 4.0),
                    child: Text(
                      'Credits: ${claim['credits']} Cr • Grade: ${claim['grade']}\n'
                      'Category: ${claim['category']}\n'
                      'Institution: ${claim['institution']}',
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        height: 1.4,
                        color: Colors.grey[600],
                      ),
                    ),
                  ),
                  trailing: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: badgeColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: badgeColor.withValues(alpha: 0.3),
                      ),
                    ),
                    child: Text(
                      claim['status'],
                      style: GoogleFonts.inter(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: badgeColor[800],
                      ),
                    ),
                  ),
                ),
              );
            }),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }
}
