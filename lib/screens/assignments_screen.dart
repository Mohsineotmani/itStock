import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/stock_provider.dart';

/// Écran pour affecter un équipement disponible et consulter l'historique des affectations.
class AssignmentsScreen extends StatefulWidget {
  const AssignmentsScreen({super.key});

  @override
  State<AssignmentsScreen> createState() => _AssignmentsScreenState();
}

class _AssignmentsScreenState extends State<AssignmentsScreen> {
  String? _selectedEquipmentId;
  String? _selectedUserId;
  bool _isSubmitting = false;

  /// Formate une date au format jj/mm/aaaa.
  String _formatDate(DateTime date) {
    final d = date.day.toString().padLeft(2, '0');
    final m = date.month.toString().padLeft(2, '0');
    final y = date.year.toString();
    return '$d/$m/$y';
  }

  /// Affecte l'équipement sélectionné à l'utilisateur sélectionné.
  Future<void> _assign(StockProvider provider) async {
    if (_selectedEquipmentId == null || _selectedUserId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Sélectionnez un équipement et un utilisateur.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => _isSubmitting = true);
    final error = await provider.assignEquipment(
      _selectedEquipmentId!,
      _selectedUserId!,
    );
    if (!mounted) return;
    setState(() => _isSubmitting = false);

    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error), backgroundColor: Colors.red),
      );
    } else {
      setState(() {
        _selectedEquipmentId = null;
        _selectedUserId = null;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Équipement affecté avec succès.'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  /// Enregistre la restitution d'une affectation en cours.
  Future<void> _returnEquipment(
    StockProvider provider,
    String assignmentId,
  ) async {
    final error = await provider.returnEquipment(assignmentId);
    if (!mounted) return;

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
    final availableEquipments =
        provider.equipments.where((e) => provider.isAvailable(e)).toList();
    final staffUsers = provider.staffUsers;

    final validEqValue = availableEquipments.any(
      (e) => e.id == _selectedEquipmentId,
    )
        ? _selectedEquipmentId
        : null;
    final validUserValue = staffUsers.any((u) => u.id == _selectedUserId)
        ? _selectedUserId
        : null;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Nouvelle affectation',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: validEqValue,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: 'Équipement disponible',
                      border: OutlineInputBorder(),
                    ),
                    items: availableEquipments
                        .map(
                          (eq) => DropdownMenuItem(
                            value: eq.id,
                            child: Text('${eq.reference} - ${eq.name}'),
                          ),
                        )
                        .toList(),
                    onChanged: (value) {
                      setState(() => _selectedEquipmentId = value);
                    },
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: validUserValue,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: 'Utilisateur',
                      border: OutlineInputBorder(),
                    ),
                    items: staffUsers
                        .map(
                          (u) => DropdownMenuItem(
                            value: u.id,
                            child: Text(
                              u.department.isNotEmpty
                                  ? '${u.fullName} (${u.department})'
                                  : u.fullName,
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (value) {
                      setState(() => _selectedUserId = value);
                    },
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    height: 46,
                    child: ElevatedButton(
                      onPressed: _isSubmitting ? null : () => _assign(provider),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF2563EB),
                        foregroundColor: Colors.white,
                      ),
                      child: _isSubmitting
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Text('Affecter'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 16),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Historique des affectations',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: provider.assignments.isEmpty
              ? const Center(child: Text('Aucune affectation enregistrée.'))
              : ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  children: [
                    for (final a in provider.assignments)
                      Builder(
                        builder: (context) {
                          final eq = provider.findEquipmentById(a.equipmentId);
                          final user = provider.findUserById(a.userId);
                          return Card(
                            child: ListTile(
                              title: Text(
                                eq != null
                                    ? '${eq.reference} - ${eq.name}'
                                    : a.equipmentId,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              subtitle: Text(
                                '${user?.fullName ?? a.userId}\n'
                                'Début : ${_formatDate(a.startDate)}'
                                '${a.endDate != null ? ' • Restitué : ${_formatDate(a.endDate!)}' : ' • En cours'}',
                              ),
                              isThreeLine: true,
                              trailing: a.isActive
                                  ? ElevatedButton(
                                      onPressed: () =>
                                          _returnEquipment(provider, a.id),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor:
                                            const Color(0xFF2563EB),
                                        foregroundColor: Colors.white,
                                      ),
                                      child: const Text('Restituer'),
                                    )
                                  : const Icon(
                                      Icons.check_circle,
                                      color: Colors.green,
                                    ),
                            ),
                          );
                        },
                      ),
                  ],
                ),
        ),
      ],
    );
  }
}
