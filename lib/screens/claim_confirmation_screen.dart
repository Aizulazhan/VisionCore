import 'package:flutter/material.dart';
import 'claim_success_screen.dart';
import '../services/credit_claim_service.dart';

class ClaimConfirmationScreen extends StatelessWidget {
  final Map<String, dynamic> activity;

  const ClaimConfirmationScreen({
    super.key,
    required this.activity,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Confirm Claim'),
      ),
      body: Center(
        child: SizedBox(
          width: 600,
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const Text(
                    'Are you sure you want to claim credits for:',
                    style: TextStyle(fontSize: 18),
                    textAlign: TextAlign.center,
                  ),

                  const SizedBox(height: 20),

                  Text(
                    activity['activity_name'],
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),

                  const SizedBox(height: 30),

                  ElevatedButton(
  onPressed: () async {
    final service = CreditClaimService();

    final result = await service.submitClaim(
      studentId: 1,
      activityId: activity['activity_id'],
      creditValue: double.parse(
        activity['credit_value'].toString(),
      ),
    );

    if (result['success'] == true) {
      if (context.mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => ClaimSuccessScreen(
              activity: activity,
            ),
          ),
        );
      }
    } else {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              result['error'] ?? 'Claim failed',
            ),
          ),
        );
      }
    }
  },
  child: const Text('Confirm'),
),
                  const SizedBox(height: 10),

                  ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context, false);
                    },
                    child: const Text('Cancel'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}