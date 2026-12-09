/// Représente une affectation d'un équipement à un utilisateur.
class Assignment {
  final String id;
  final String equipmentId;
  final String userId;
  final DateTime startDate;
  final DateTime? endDate;

  Assignment({
    required this.id,
    required this.equipmentId,
    required this.userId,
    required this.startDate,
    this.endDate,
  });

  /// Indique si l'affectation est toujours en cours (pas encore restituée).
  bool get isActive => endDate == null;

  /// Crée une affectation à partir d'une ligne JSON de Supabase.
  factory Assignment.fromJson(Map<String, dynamic> json) {
    return Assignment(
      id: json['id'].toString(),
      equipmentId: json['equipment_id'].toString(),
      userId: json['user_id'].toString(),
      startDate: json['start_date'] != null
          ? DateTime.parse(json['start_date'].toString()).toLocal()
          : DateTime.now(),
      endDate: json['end_date'] != null
          ? DateTime.parse(json['end_date'].toString()).toLocal()
          : null,
    );
  }
}
