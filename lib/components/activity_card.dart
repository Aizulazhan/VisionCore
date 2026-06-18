import 'package:flutter/material.dart';

class ActivityCard extends StatelessWidget {
  final String activityName;
  final String category;
  final double creditValue;
  final String eligibilityStatus;

  const ActivityCard({
    super.key,
    required this.activityName,
    required this.category,
    required this.creditValue,
    required this.eligibilityStatus,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        title: Text(activityName),
        subtitle: Text(
          '$category • $creditValue Credits\n$eligibilityStatus',
        ),
      ),
    );
  }
}