import 'package:flutter/material.dart';

/// Affiche un petit badge coloré selon le statut de l'équipement.
class StatusBadge extends StatelessWidget {
  final String status;

  const StatusBadge({super.key, required this.status});

  /// Construit le badge avec la couleur adaptée au statut.
  @override
  Widget build(BuildContext context) {
    Color color;
    Color bgColor;
    if (status == 'Disponible') {
      color = Colors.green;
      bgColor = Colors.green.shade50;
    } else if (status == 'Affecté') {
      color = const Color(0xFF2563EB);
      bgColor = Colors.blue.shade50;
    } else if (status == 'En maintenance') {
      color = Colors.orange;
      bgColor = Colors.orange.shade50;
    } else {
      color = Colors.red;
      bgColor = Colors.red.shade50;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color),
      ),
      child: Text(
        status,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
