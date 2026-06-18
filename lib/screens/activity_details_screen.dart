import 'package:flutter/material.dart';
import '../widgets/credit_alert.dart';
import 'claim_confirmation_screen.dart';
import 'not_eligible_screen.dart';
import '../services/validation_service.dart';

class ActivityDetailsScreen extends StatelessWidget {
  final Map<String, dynamic> activity;

  final ValidationService validationService =
      ValidationService();

  ActivityDetailsScreen({
    super.key,
    required this.activity,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Activity Details"),
      ),
      body: Center(
        child: SizedBox(
          width: 650,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Card(
              elevation: 5,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      activity['activity_name'],
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 20),
                    const Divider(),
                    const SizedBox(height: 10),

                    ListTile(
                      leading: const Icon(
                        Icons.workspace_premium,
                      ),
                      title: const Text("Credits"),
                      subtitle: Text(
                        "${activity['credit_value']}",
                      ),
                    ),

                    ListTile(
                      leading: const Icon(
                        Icons.verified_user,
                      ),
                      title: const Text("Attendance"),
                      subtitle: Text(
                        activity['attendance_status'] ??
                            'Verified',
                      ),
                    ),

                    ListTile(
                      leading: const Icon(
                        Icons.description,
                      ),
                      title: const Text("Description"),
                      subtitle: Text(
                        activity['activity_description'] ??
                            'No description available',
                      ),
                    ),

                    ListTile(
                      leading: const Icon(
                        Icons.check_circle,
                      ),
                      title: const Text("Eligibility"),
                      subtitle: Text(
                        activity['eligibility_status'],
                      ),
                    ),

                    ListTile(
                      leading: const Icon(
                        Icons.calendar_today,
                      ),
                      title: const Text("Schedule"),
                      subtitle: Text(
                        activity['activity_date'],
                      ),
                    ),

                    const SizedBox(height: 20),

                    ElevatedButton(
                      onPressed: () async {
                        if (!validationService
                            .validateEligibility(
                          activity['eligibility_status'],
                        )) {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  const NotEligibleScreen(),
                            ),
                          );
                          return;
                        }

                        if (!validationService
                            .validateAttendance(
                          activity['attendance_status'] ??
                              'Verified',
                        )) {
                          CreditAlert.show(
                            context,
                            'Attendance verification failed',
                          );
                          return;
                        }

                        final result =
                            await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                ClaimConfirmationScreen(
                              activity: activity,
                            ),
                          ),
                        );

                        if (result == true &&
                            context.mounted) {
                          CreditAlert.show(
                            context,
                            'Claim confirmed',
                          );
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        padding:
                            const EdgeInsets.symmetric(
                          horizontal: 30,
                          vertical: 15,
                        ),
                      ),
                      child: const Text(
                        'CLAIM CREDITS',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),

                    const SizedBox(height: 10),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}