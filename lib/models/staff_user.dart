/// Représente un membre du personnel (enseignant ou staff).
class StaffUser {
  final String id;
  final String fullName;
  final String department;

  StaffUser({
    required this.id,
    required this.fullName,
    required this.department,
  });

  /// Crée un utilisateur à partir d'une ligne JSON de Supabase.
  factory StaffUser.fromJson(Map<String, dynamic> json) {
    return StaffUser(
      id: json['id'].toString(),
      fullName: json['full_name'] ?? '',
      department: json['department'] ?? '',
    );
  }
}
