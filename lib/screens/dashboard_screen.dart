import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/stock_provider.dart';

/// Écran tableau de bord affichant les statistiques du parc et les affectations en cours.
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  /// Formate une date au format jj/mm/aaaa.
  String _formatDate(DateTime date) {
    final d = date.day.toString().padLeft(2, '0');
    final m = date.month.toString().padLeft(2, '0');
    final y = date.year.toString();
    return '$d/$m/$y';
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<StockProvider>();
    final equipments = provider.equipments;

    final total = equipments.length;
    final availableCount =
        equipments.where((e) => provider.isAvailable(e)).length;
    final assignedCount =
        equipments.where((e) => provider.getStatus(e) == 'Affecté').length;
    final issueCount = equipments
        .where(
          (e) => e.condition == 'En maintenance' || e.condition == 'En panne',
        )
        .length;

    final percentAssigned = total == 0 ? 0 : ((assignedCount * 100) / total).round();
    final activeAssignments =
        provider.assignments.where((a) => a.isActive).toList();

    if (provider.isLoading && equipments.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: const Color(0xFF2563EB),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Taux d\'utilisation du parc',
                style: TextStyle(color: Colors.white70, fontSize: 14),
              ),
              const SizedBox(height: 8),
              Text(
                '$percentAssigned % des équipements affectés',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _StatCard(
                  title: 'Parc total',
                  value: total.toString(),
                  icon: Icons.devices,
                  color: const Color(0xFF2563EB),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _StatCard(
                  title: 'Disponibles',
                  value: availableCount.toString(),
                  icon: Icons.check_circle,
                  color: Colors.green,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _StatCard(
                  title: 'Affectés',
                  value: assignedCount.toString(),
                  icon: Icons.person,
                  color: const Color(0xFF2563EB),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _StatCard(
                  title: 'Maint. / Panne',
                  value: issueCount.toString(),
                  icon: Icons.build,
                  color: Colors.orange,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          const Text(
            'Affectations en cours',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          if (activeAssignments.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Text('Aucune affectation en cours.'),
              ),
            )
          else
            ...activeAssignments.map((a) {
              final eq = provider.findEquipmentById(a.equipmentId);
              final user = provider.findUserById(a.userId);
              return Card(
                child: ListTile(
                  leading: const Icon(Icons.laptop, color: Color(0xFF2563EB)),
                  title: Text(eq != null ? '${eq.reference} - ${eq.name}' : a.equipmentId),
                  subtitle: Text(
                    'Affecté à : ${user?.fullName ?? a.userId}\nDepuis le ${_formatDate(a.startDate)}',
                  ),
                  isThreeLine: true,
                ),
              );
            }),
      ],
    );
  }
}

/// Petite carte réutilisable pour afficher un compteur sur le tableau de bord.
class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(height: 12),
            Text(
              value,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(title, style: const TextStyle(color: Colors.grey)),
          ],
        ),
      ),
    );
  }
}
