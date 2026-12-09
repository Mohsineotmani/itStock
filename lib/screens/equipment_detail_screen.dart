import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/equipment.dart';
import '../providers/stock_provider.dart';
import '../widgets/status_badge.dart';
import 'equipment_form_screen.dart';

/// Écran affichant les détails d'un équipement et son affectation en cours.
class EquipmentDetailScreen extends StatelessWidget {
  final String equipmentId;

  const EquipmentDetailScreen({super.key, required this.equipmentId});

  /// Formate une date au format jj/mm/aaaa.
  String _formatDate(DateTime date) {
    final d = date.day.toString().padLeft(2, '0');
    final m = date.month.toString().padLeft(2, '0');
    final y = date.year.toString();
    return '$d/$m/$y';
  }

  /// Affiche l'image de la catégorie ou un avatar coloré avec icône en secours.
  Widget _buildCategoryAvatar(String category) {
    String imagePath = 'assets/images/accessoire.png';
    IconData icon = Icons.devices_other;
    Color color = Colors.teal;

    if (category == 'Ordinateur') {
      imagePath = 'assets/images/ordinateur.png';
      icon = Icons.laptop;
      color = const Color(0xFF2563EB);
    } else if (category == 'Écran') {
      imagePath = 'assets/images/ecran.png';
      icon = Icons.monitor;
      color = Colors.indigo;
    } else if (category == 'Réseau') {
      imagePath = 'assets/images/reseau.png';
      icon = Icons.router;
      color = Colors.orange;
    } else if (category == 'Imprimante') {
      imagePath = 'assets/images/imprimante.png';
      icon = Icons.print;
      color = Colors.purple;
    }

    return ClipOval(
      child: Image.asset(
        imagePath,
        width: 72,
        height: 72,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return CircleAvatar(
            radius: 36,
            backgroundColor: color,
            child: Icon(icon, color: Colors.white, size: 36),
          );
        },
      ),
    );
  }

  /// Demande confirmation puis supprime l'équipement s'il n'est pas affecté.
  Future<void> _deleteEquipment(
    BuildContext context,
    StockProvider provider,
    Equipment eq,
  ) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Supprimer l\'équipement ?'),
        content: Text('Voulez-vous supprimer ${eq.reference} (${eq.name}) ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Supprimer', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    final error = await provider.deleteEquipment(eq);
    if (!context.mounted) return;

    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error), backgroundColor: Colors.red),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Équipement supprimé.')),
      );
      Navigator.pop(context);
    }
  }

  /// Enregistre la restitution de l'équipement actuellement affecté.
  Future<void> _returnEquipment(
    BuildContext context,
    StockProvider provider,
    String assignmentId,
  ) async {
    final error = await provider.returnEquipment(assignmentId);
    if (!context.mounted) return;

    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error), backgroundColor: Colors.red),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Matériel restitué avec succès.'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<StockProvider>();
    final eq = provider.findEquipmentById(equipmentId);

    if (eq == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Détail équipement')),
        body: const Center(child: Text('Équipement introuvable.')),
      );
    }

    final status = provider.getStatus(eq);
    final activeAssignment = provider.getActiveAssignment(eq.id);
    final assignedUser = activeAssignment != null
        ? provider.findUserById(activeAssignment.userId)
        : null;

    return Scaffold(
      appBar: AppBar(
        title: Text(eq.reference),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => EquipmentFormScreen(equipment: eq),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: () => _deleteEquipment(context, provider, eq),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Center(child: _buildCategoryAvatar(eq.category)),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          eq.name,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      StatusBadge(status: status),
                    ],
                  ),
                  const Divider(height: 24),
                  _InfoRow(label: 'Référence', value: eq.reference),
                  const SizedBox(height: 8),
                  _InfoRow(label: 'Catégorie', value: eq.category),
                  const SizedBox(height: 8),
                  _InfoRow(label: 'État matériel', value: eq.condition),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Affectation actuelle',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  if (activeAssignment == null)
                    const Text('Aucune affectation en cours.')
                  else ...[
                    _InfoRow(
                      label: 'Utilisateur',
                      value: assignedUser?.fullName ?? activeAssignment.userId,
                    ),
                    if (assignedUser != null &&
                        assignedUser.department.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      _InfoRow(
                        label: 'Département',
                        value: assignedUser.department,
                      ),
                    ],
                    const SizedBox(height: 8),
                    _InfoRow(
                      label: 'Date de début',
                      value: _formatDate(activeAssignment.startDate),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () => _returnEquipment(
                          context,
                          provider,
                          activeAssignment.id,
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF2563EB),
                          foregroundColor: Colors.white,
                        ),
                        icon: const Icon(Icons.assignment_return),
                        label: const Text('Restituer'),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Ligne simple affichant un libellé à gauche et sa valeur à droite.
class _InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _InfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(color: Colors.grey)),
        Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
      ],
    );
  }
}
