/// Model representing a user in the VisionCore system, supporting multiple roles
/// (Student, Registrar, Pusat Adab, Treasury) and status indicators.
class UserModel {
  final String uid;
  final String name;
  final String matricId; // Serves as Staff ID for staff roles
  final String email;
  final String programme; // Defaults to "N/A" for staff roles
  final String role; // 'student', 'registrar', 'pusat_adab', 'treasury'
  final String statusAdab; // 'Cleared', 'Flagged' (students only)
  final String statusFee; // 'Paid', 'Outstanding' (students only)
  final DateTime createdAt;

  UserModel({
    required this.uid,
    required this.name,
    required this.matricId,
    required this.email,
    required this.programme,
    required this.role,
    this.statusAdab = 'Cleared',
    this.statusFee = 'Paid',
    required this.createdAt,
  });

  /// Factory to construct a UserModel from a map.
  factory UserModel.fromMap(Map<String, dynamic> map, String id) {
    DateTime parsedDate;
    if (map['createdAt'] is String) {
      parsedDate = DateTime.tryParse(map['createdAt']) ?? DateTime.now();
    } else if (map['createdAt'] is int) {
      parsedDate = DateTime.fromMillisecondsSinceEpoch(map['createdAt']);
    } else {
      parsedDate = DateTime.now();
    }

    return UserModel(
      uid: id,
      name: map['name'] ?? '',
      matricId: map['matricId'] ?? '',
      email: map['email'] ?? '',
      programme: map['programme'] ?? '',
      role: map['role'] ?? 'student',
      statusAdab: map['statusAdab'] ?? 'Cleared',
      statusFee: map['statusFee'] ?? 'Paid',
      createdAt: parsedDate,
    );
  }

  /// Converts a UserModel to a Map.
  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'name': name,
      'matricId': matricId,
      'email': email,
      'programme': programme,
      'role': role,
      'statusAdab': statusAdab,
      'statusFee': statusFee,
      'createdAt': createdAt.toIso8601String(),
    };
  }
}
