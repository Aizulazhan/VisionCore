import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../services/auth_service.dart';
import '../services/subject_service.dart';

class TuitionFeeScreen extends StatefulWidget {
  const TuitionFeeScreen({super.key});

  @override
  State<TuitionFeeScreen> createState() => _TuitionFeeScreenState();
}

class _TuitionFeeScreenState extends State<TuitionFeeScreen> {
  void _processPayment(BuildContext context, String uid) async {
    // Show loading spinner
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator()),
    );

    final currentContext = context;
    final subService = Provider.of<SubjectService>(
      currentContext,
      listen: false,
    );
    final authService = Provider.of<AuthService>(currentContext, listen: false);

    // Set payment status to Paid
    final error = await subService.updateStudentFees(uid, 'Paid');
    if (!currentContext.mounted) return;

    Navigator.pop(currentContext); // close spinner
    if (error == null) {
      // Refresh local user state so it reflects immediately
      await authService.fetchAndSetUser(uid);
      if (!currentContext.mounted) return;

      showDialog(
        context: currentContext,
        builder: (context) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Row(
            children: const [
              Icon(Icons.check_circle, color: Color(0xFF00ACB8)),
              SizedBox(width: 8),
              Text('Payment Successful'),
            ],
          ),
          content: const Text(
            'Your tuition fees have been paid. Treasury status is now Cleared.',
          ),
          actions: [
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF003D7C),
                foregroundColor: Colors.white,
              ),
              child: const Text('OK'),
            ),
          ],
        ),
      );
    } else {
      final messenger = ScaffoldMessenger.of(currentContext);
      messenger.showSnackBar(
        SnackBar(content: Text(error), backgroundColor: Colors.red[700]),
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

    final bool isPaid = user.statusFee == 'Paid';

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: Text(
          'Tuition Fee Statement',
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
            // Status Card
            Card(
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
                side: BorderSide(
                  color: isPaid
                      ? Colors.green.withValues(alpha: 0.2)
                      : Colors.red.withValues(alpha: 0.2),
                ),
              ),
              color: isPaid
                  ? Colors.green[50]?.withValues(alpha: 0.4)
                  : Colors.red[50]?.withValues(alpha: 0.4),
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  children: [
                    Icon(
                      isPaid
                          ? Icons.check_circle_outline_rounded
                          : Icons.warning_amber_rounded,
                      size: 64,
                      color: isPaid ? Colors.green[700] : Colors.red[700],
                    ),
                    const SizedBox(height: 14),
                    Text(
                      isPaid
                          ? 'ALL FEES SETTLED'
                          : 'OUTSTANDING BALANCE DETECTED',
                      style: GoogleFonts.outfit(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: isPaid ? Colors.green[900] : Colors.red[900],
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      isPaid ? 'RM 0.00 Due' : 'RM 2,465.00 Due',
                      style: GoogleFonts.outfit(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: isPaid ? Colors.green[800] : Colors.red[800],
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Semester I, Session 2026/2027',
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        color: Colors.grey[600],
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Itemized Bill Section
            Text(
              'Billing Details',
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
                padding: const EdgeInsets.all(18.0),
                child: Column(
                  children: [
                    _buildBillItem(
                      'Tuition Fees (Academic)',
                      isPaid ? 'RM 0.00' : 'RM 1,850.00',
                    ),
                    const Divider(height: 24),
                    _buildBillItem(
                      'Accommodation/Hostel Fees',
                      isPaid ? 'RM 0.00' : 'RM 600.00',
                    ),
                    const Divider(height: 24),
                    _buildBillItem(
                      'Library Penalty/Late Fees',
                      isPaid ? 'RM 0.00' : 'RM 15.00',
                    ),
                    const Divider(height: 32),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Total Charges',
                          style: GoogleFonts.outfit(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: const Color(0xFF003D7C),
                          ),
                        ),
                        Text(
                          isPaid ? 'RM 0.00' : 'RM 2,465.00',
                          style: GoogleFonts.outfit(
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                            color: const Color(0xFF00ACB8),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 30),

            // Pay Button
            if (!isPaid)
              ElevatedButton.icon(
                onPressed: () => _processPayment(context, user.uid),
                icon: const Icon(Icons.payment, color: Colors.white),
                label: Text(
                  'PAY SEMESTER FEES (ONLINE BANKING)',
                  style: GoogleFonts.outfit(
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.5,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF003D7C),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildBillItem(String label, String amount) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: GoogleFonts.inter(fontSize: 14, color: Colors.grey[750]),
        ),
        Text(
          amount,
          style: GoogleFonts.inter(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: Colors.grey[850],
          ),
        ),
      ],
    );
  }
}
