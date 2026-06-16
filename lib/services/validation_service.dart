import '../models/registration_period.dart';
import '../models/student.dart';
import '../models/subject.dart';

class ValidationService {
  bool isWithinRegistrationPeriod(RegistrationPeriod period) {
    final now = DateTime.now();
    return now.isAfter(period.startDate) && now.isBefore(period.endDate);
  }

  bool hasAvailableSlot(Subject subject) {
    return subject.availableSlot > 0;
  }

  bool isWithinCreditLimit(Student student, int requestedCredits) {
    return student.totalCreditRegistered + requestedCredits <=
        student.maxCreditLimit;
  }

  bool hasPaidFees(Student student) {
    return student.feeStatus.toLowerCase() == 'paid';
  }
}
