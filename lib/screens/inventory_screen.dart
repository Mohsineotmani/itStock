import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/stock_provider.dart';
import '../widgets/status_badge.dart';
import 'equipment_detail_screen.dart';
import 'equipment_form_screen.dart';

/// Écran d'inventaire permettant de rechercher, filtrer et ajouter des équipements.
class InventoryScreen extends StatefulWidget {
  const InventoryScreen({super.key});

  @override
  State<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends State<InventoryScreen> {
  String _search = '';
  bool _onlyAvailable = false;
  String _selectedCategory = 'Tout';

  final List<String> _categories = const [
    'Tout',
    'Ordinateur',
    'Écran',
    'Réseau',
    'Imprimante',
    'Accessoire',
  ];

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
        width: 44,
        height: 44,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return CircleAvatar(
            radius: 22,
            backgroundColor: color,
            child: Icon(icon, color: Colors.white),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<StockProvider>();

    final filtered = provider.equipments.where((eq) {
      final query = _search.toLowerCase();
      final matchesSearch = eq.reference.toLowerCase().contains(query) ||
          eq.name.toLowerCase().contains(query);
      final matchesCategory =
          _selectedCategory == 'Tout' || eq.category == _selectedCategory;
      final matchesAvailable = !_onlyAvailable || provider.isAvailable(eq);
      return matchesSearch && matchesCategory && matchesAvailable;
    }).toList();

    return Scaffold(
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: TextField(
              decoration: const InputDecoration(
                hintText: 'Rechercher par référence ou nom...',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
                filled: true,
                fillColor: Colors.white,
              ),
              onChanged: (value) => setState(() => _search = value),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                FilterChip(
                  label: const Text('Disponibles uniquement'),
                  selected: _onlyAvailable,
                  onSelected: (value) {
                    setState(() => _onlyAvailable = value);
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                for (final cat in _categories)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(cat),
                      selected: _selectedCategory == cat,
                      onSelected: (_) {
                        setState(() => _selectedCategory = cat);
                      },
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: provider.isLoading && provider.equipments.isEmpty
                ? const Center(child: CircularProgressIndicator())
                : filtered.isEmpty
                    ? const Center(child: Text('Aucun équipement trouvé.'))
                    : ListView(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 80),
                        children: [
                          for (final eq in filtered)
                            Card(
                              child: ListTile(
                                leading: _buildCategoryAvatar(eq.category),
                                title: Text(
                                  eq.name,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                subtitle: Text('${eq.reference} • ${eq.category}'),
                                trailing: StatusBadge(
                                  status: provider.getStatus(eq),
                                ),
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => EquipmentDetailScreen(
                                        equipmentId: eq.id,
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                        ],
                      ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFF2563EB),
        foregroundColor: Colors.white,
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const EquipmentFormScreen()),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
