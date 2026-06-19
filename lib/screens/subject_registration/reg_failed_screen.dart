import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class RegFailedScreen extends StatelessWidget {
  final String reason;

  const RegFailedScreen({super.key, required this.reason});

  // Categorize reason untuk papar icon & color yang sesuai
  _FailType _getFailType() {
    final r = reason.toLowerCase();
    if (r.contains('already registered') || r.contains('duplicate')) {
      return _FailType.duplicate;
    } else if (r.contains('credit hour') || r.contains('limit')) {
      return _FailType.creditLimit;
    } else if (r.contains('full') || r.contains('no slots') || r.contains('slot')) {
      return _FailType.classFull;
    } else if (r.contains('fee') || r.contains('outstanding')) {
      return _FailType.unpaidFee;
    } else if (r.contains('conduct') || r.contains('adab') || r.contains('flagged')) {
      return _FailType.conduct;
    } else if (r.contains('schedule') || r.contains('clash')) {
      return _FailType.scheduleClash;
    }
    return _FailType.general;
  }

  @override
  Widget build(BuildContext context) {
    final failType = _getFailType();

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: Text(
          'Registration Result',
          style: GoogleFonts.outfit(
              fontWeight: FontWeight.bold, color: Colors.white),
        ),
        backgroundColor: const Color(0xFF003D7C),
        automaticallyImplyLeading: false,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Icon
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.red.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.cancel, color: Colors.red, size: 80),
              ),

              const SizedBox(height: 20),

              Text(
                'Registration Failed',
                style: GoogleFonts.outfit(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.red,
                ),
              ),

              const SizedBox(height: 8),

              Text(
                'You have failed to register for this subject.',
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(color: Colors.grey[600]),
              ),

              const SizedBox(height: 24),

              // Reason Card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFEBEE),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.red.withValues(alpha: 0.3)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(failType.icon, color: Colors.red, size: 20),
                        const SizedBox(width: 8),
                        Text(
                          failType.title,
                          style: GoogleFonts.outfit(
                            fontWeight: FontWeight.bold,
                            color: Colors.red,
                            fontSize: 15,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      reason,
                      style: GoogleFonts.inter(
                        color: Colors.red[700],
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Suggestion Card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF8E1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                      color: Colors.orange.withValues(alpha: 0.3)),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.lightbulb_outline,
                        color: Colors.orange, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        failType.suggestion,
                        style: GoogleFonts.inter(
                          color: Colors.orange[800],
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 32),

              // Buttons
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pushNamedAndRemoveUntil(
                        context,
                        '/dashboard',
                        (route) => false,
                      ),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                      child: Text('DASHBOARD',
                          style: GoogleFonts.outfit(
                              fontWeight: FontWeight.bold)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(context),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF003D7C),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                      child: Text('TRY AGAIN',
                          style: GoogleFonts.outfit(
                              fontWeight: FontWeight.bold)),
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

// ─── Fail Type Enum ───────────────────────────────────────
enum _FailType {
  duplicate,
  creditLimit,
  classFull,
  unpaidFee,
  conduct,
  scheduleClash,
  general,
}

extension _FailTypeExtension on _FailType {
  IconData get icon {
    switch (this) {
      case _FailType.duplicate:
        return Icons.content_copy;
      case _FailType.creditLimit:
        return Icons.credit_score;
      case _FailType.classFull:
        return Icons.people;
      case _FailType.unpaidFee:
        return Icons.account_balance_wallet;
      case _FailType.conduct:
        return Icons.gavel;
      case _FailType.scheduleClash:
        return Icons.schedule;
      case _FailType.general:
        return Icons.error_outline;
    }
  }

  String get title {
    switch (this) {
      case _FailType.duplicate:
        return 'Already Registered';
      case _FailType.creditLimit:
        return 'Credit Hour Limit Exceeded';
      case _FailType.classFull:
        return 'Class Is Full';
      case _FailType.unpaidFee:
        return 'Unpaid Fees';
      case _FailType.conduct:
        return 'Conduct Status Flagged';
      case _FailType.scheduleClash:
        return 'Schedule Clash';
      case _FailType.general:
        return 'Registration Failed';
    }
  }

  String get suggestion {
    switch (this) {
      case _FailType.duplicate:
        return 'You have already registered for this subject. Check My Subjects to view your registration.';
      case _FailType.creditLimit:
        return 'You have reached the maximum 20 credit hours. Please drop a subject before registering a new one.';
      case _FailType.classFull:
        return 'This section is full. Please select a different section or try another subject.';
      case _FailType.unpaidFee:
        return 'You have outstanding fees. Please settle your payment with the Treasury before registering.';
      case _FailType.conduct:
        return 'Your conduct status is flagged. Please clear your status with Pusat Adab before registering.';
      case _FailType.scheduleClash:
        return 'This subject clashes with your existing schedule. Please choose a different section or time.';
      case _FailType.general:
        return 'Please try again or contact the Registrar for assistance.';
    }
  }
}