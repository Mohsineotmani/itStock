import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/assignment.dart';
import '../models/equipment.dart';
import '../models/staff_user.dart';

/// Gère toutes les données du stock (équipements, utilisateurs, affectations) avec Supabase.
class StockProvider extends ChangeNotifier {
  final _supabase = Supabase.instance.client;

  List<Equipment> equipments = [];
  List<StaffUser> staffUsers = [];
  List<Assignment> assignments = [];

  bool isLoading = false;
  String? errorMessage;

  /// Charge les équipements, les utilisateurs et les affectations depuis Supabase.
  Future<void> loadAll() async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      final eqData = await _supabase
          .from('equipments')
          .select()
          .order('reference');
      final usersData = await _supabase
          .from('staff_users')
          .select()
          .order('full_name');
      final assignData = await _supabase
          .from('assignments')
          .select()
          .order('start_date', ascending: false);

      equipments = (eqData as List)
          .map((e) => Equipment.fromJson(e as Map<String, dynamic>))
          .toList();
      staffUsers = (usersData as List)
          .map((u) => StaffUser.fromJson(u as Map<String, dynamic>))
          .toList();
      assignments = (assignData as List)
          .map((a) => Assignment.fromJson(a as Map<String, dynamic>))
          .toList();
    } catch (e) {
      errorMessage = 'Erreur de chargement : $e';
    }

    isLoading = false;
    notifyListeners();
  }

  /// Retourne l'affectation en cours d'un équipement (ou null s'il n'est pas affecté).
  Assignment? getActiveAssignment(String equipmentId) {
    for (final a in assignments) {
      if (a.equipmentId == equipmentId && a.isActive) {
        return a;
      }
    }
    return null;
  }

  /// Cherche un équipement par son identifiant.
  Equipment? findEquipmentById(String id) {
    for (final e in equipments) {
      if (e.id == id) return e;
    }
    return null;
  }

  /// Cherche un utilisateur par son identifiant.
  StaffUser? findUserById(String id) {
    for (final u in staffUsers) {
      if (u.id == id) return u;
    }
    return null;
  }

  /// Vérifie si un équipement est fonctionnel et non affecté.
  bool isAvailable(Equipment eq) {
    return eq.condition == 'Fonctionnel' && getActiveAssignment(eq.id) == null;
  }

  /// Retourne le statut affiché de l'équipement (Affecté, Disponible, En maintenance ou En panne).
  String getStatus(Equipment eq) {
    if (getActiveAssignment(eq.id) != null) {
      return 'Affecté';
    }
    if (eq.condition == 'Fonctionnel') {
      return 'Disponible';
    }
    return eq.condition;
  }

  /// Ajoute un nouvel équipement dans Supabase après vérification de la référence.
  Future<String?> addEquipment(
    String reference,
    String name,
    String category,
    String condition,
  ) async {
    final cleanRef = reference.trim();
    final exists = equipments.any(
      (e) => e.reference.toLowerCase() == cleanRef.toLowerCase(),
    );
    if (exists) {
      return 'Cette référence existe déjà.';
    }

    try {
      await _supabase.from('equipments').insert({
        'reference': cleanRef,
        'name': name.trim(),
        'category': category,
        'condition': condition,
      });
      await loadAll();
      return null;
    } catch (e) {
      return 'Erreur lors de l\'ajout : $e';
    }
  }

  /// Met à jour un équipement existant dans Supabase.
  Future<String?> updateEquipment(Equipment eq) async {
    final cleanRef = eq.reference.trim();
    final exists = equipments.any(
      (e) => e.id != eq.id && e.reference.toLowerCase() == cleanRef.toLowerCase(),
    );
    if (exists) {
      return 'Cette référence existe déjà.';
    }

    try {
      await _supabase
          .from('equipments')
          .update({
            'reference': cleanRef,
            'name': eq.name.trim(),
            'category': eq.category,
            'condition': eq.condition,
          })
          .eq('id', eq.id);
      await loadAll();
      return null;
    } catch (e) {
      return 'Erreur lors de la modification : $e';
    }
  }

  /// Supprime un équipement s'il n'est pas actuellement affecté.
  Future<String?> deleteEquipment(Equipment eq) async {
    if (getActiveAssignment(eq.id) != null) {
      return 'Impossible de supprimer un équipement actuellement affecté.';
    }

    try {
      await _supabase.from('equipments').delete().eq('id', eq.id);
      await loadAll();
      return null;
    } catch (e) {
      return 'Erreur lors de la suppression : $e';
    }
  }

  /// Crée une nouvelle affectation pour un équipement disponible.
  Future<String?> assignEquipment(String equipmentId, String userId) async {
    final eq = findEquipmentById(equipmentId);
    if (eq == null || !isAvailable(eq)) {
      return 'Cet équipement n\'est pas disponible pour une affectation.';
    }

    try {
      await _supabase.from('assignments').insert({
        'equipment_id': equipmentId,
        'user_id': userId,
      });
      await loadAll();
      return null;
    } catch (e) {
      return 'Erreur lors de l\'affectation : $e';
    }
  }

  /// Enregistre la restitution d'un équipement en mettant la date de fin.
  Future<String?> returnEquipment(String assignmentId) async {
    try {
      await _supabase
          .from('assignments')
          .update({'end_date': DateTime.now().toUtc().toIso8601String()})
          .eq('id', assignmentId);
      await loadAll();
      return null;
    } catch (e) {
      return 'Erreur lors de la restitution : $e';
    }
  }
}
