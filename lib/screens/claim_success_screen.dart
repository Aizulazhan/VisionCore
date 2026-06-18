import 'package:flutter/material.dart';
import 'credit_claiming_screen.dart';
class ClaimSuccessScreen extends StatelessWidget {
  final Map<String, dynamic> activity;

  const ClaimSuccessScreen({
    super.key,
    required this.activity,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Claim Successful'),
      ),
      body: Center(
        child: SizedBox(
          width: 650,
          child: Card(
            elevation: 5,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: Padding(
              padding: const EdgeInsets.all(30),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.check_circle,
                    color: Colors.green,
                    size: 100,
                  ),

                  const SizedBox(height: 20),

                  const Text(
                    'Credit Claim Submitted Successfully',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 20),

                  const Divider(),

                  ListTile(
                    leading: const Icon(Icons.event),
                    title: const Text('Activity'),
                    subtitle: Text(
                      activity['activity_name'] ?? '',
                    ),
                  ),

                  ListTile(
                    leading: const Icon(Icons.workspace_premium),
                    title: const Text('Credits'),
                    subtitle: Text(
                      '${activity['credit_value']}',
                    ),
                  ),

                  const ListTile(
                    leading: Icon(Icons.hourglass_top),
                    title: Text('Approval Status'),
                    subtitle: Text('Pending'),
                  ),

                  const SizedBox(height: 20),

                  Row(
                    mainAxisAlignment:
                        MainAxisAlignment.center,
                    children: [
                      ElevatedButton.icon(
                        icon: const Icon(Icons.dashboard),
                        label: const Text('Dashboard'),
                        onPressed: () {
                          Navigator.popUntil(
                            context,
                            (route) => route.isFirst,
                          );
                        },
                      ),

                      const SizedBox(width: 15),

                      ElevatedButton.icon(
  icon: const Icon(Icons.assignment),
  label: const Text(
    'Credit Claiming',
  ),
  onPressed: () {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (_) =>
            const CreditClaimingScreen(),
      ),
      (route) => false,
    );
  },
),
                    ],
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