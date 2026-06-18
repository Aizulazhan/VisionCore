import 'package:flutter/material.dart';
import '../../services/registration_service.dart';

class DropConfirmScreen extends StatelessWidget {
  final String subjectName;
  final int registrationId;

  const DropConfirmScreen({
    Key? key,
    required this.subjectName,
    required this.registrationId,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Drop Subject'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      body: Center(
        child: AlertDialog(
          title: const Text('Drop Subject?'),
          content: Text(
            'Are you sure you want to drop $subjectName? This action cannot be undone.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                final result =
                    await RegistrationService.dropSubject(registrationId);
                if (context.mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(result['message'] ?? 'Subject dropped'),
                    ),
                  );
                }
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              child: const Text('Drop', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }
}