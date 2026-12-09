/// Représente un équipement informatique du stock.
class Equipment {
  final String id;
  final String reference;
  final String name;
  final String category;
  final String condition;

  Equipment({
    required this.id,
    required this.reference,
    required this.name,
    required this.category,
    required this.condition,
  });

  /// Crée un équipement à partir d'une ligne JSON de Supabase.
  factory Equipment.fromJson(Map<String, dynamic> json) {
    return Equipment(
      id: json['id'].toString(),
      reference: json['reference'] ?? '',
      name: json['name'] ?? '',
      category: json['category'] ?? 'Ordinateur',
      condition: json['condition'] ?? 'Fonctionnel',
    );
  }

  /// Convertit l'équipement en Map pour l'envoyer à Supabase.
  Map<String, dynamic> toJson() {
    return {
      'reference': reference,
      'name': name,
      'category': category,
      'condition': condition,
    };
  }
}
