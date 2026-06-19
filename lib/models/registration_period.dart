class RegistrationPeriod {
  final DateTime startDate;
  final DateTime endDate;

  RegistrationPeriod({required this.startDate, required this.endDate});

  factory RegistrationPeriod.fromMap(Map<String, dynamic> map) {
    return RegistrationPeriod(
      startDate: DateTime.parse(map['startDate'] as String),
      endDate: DateTime.parse(map['endDate'] as String),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'startDate': startDate.toIso8601String(),
      'endDate': endDate.toIso8601String(),
    };
  }
}
