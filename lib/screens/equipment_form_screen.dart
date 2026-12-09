import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/equipment.dart';
import '../providers/stock_provider.dart';

/// Formulaire pour ajouter un nouvel équipement ou modifier un équipement existant.
class EquipmentFormScreen extends StatefulWidget {
  final Equipment? equipment;

  const EquipmentFormScreen({super.key, this.equipment});

  @override
  State<EquipmentFormScreen> createState() => _EquipmentFormScreenState();
}

class _EquipmentFormScreenState extends State<EquipmentFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _refController;
  late TextEditingController _nameController;
  late String _category;
  late String _condition;
  bool _isSaving = false;

  final List<String> _categories = const [
    'Ordinateur',
    'Écran',
    'Réseau',
    'Imprimante',
    'Accessoire',
  ];

  final List<String> _conditions = const [
    'Fonctionnel',
    'En maintenance',
    'En panne',
  ];

  @override
  void initState() {
    super.initState();
    _refController = TextEditingController(
      text: widget.equipment?.reference ?? '',
    );
    _nameController = TextEditingController(
      text: widget.equipment?.name ?? '',
    );
    _category = _categories.contains(widget.equipment?.category)
        ? widget.equipment!.category
        : _categories.first;
    _condition = _conditions.contains(widget.equipment?.condition)
        ? widget.equipment!.condition
        : _conditions.first;
  }

  @override
  void dispose() {
    _refController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  /// Valide le formulaire puis enregistre l'équipement dans Supabase.
  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);
    final provider = context.read<StockProvider>();

    String? error;
    if (widget.equipment == null) {
      error = await provider.addEquipment(
        _refController.text,
        _nameController.text,
        _category,
        _condition,
      );
    } else {
      error = await provider.updateEquipment(
        Equipment(
          id: widget.equipment!.id,
          reference: _refController.text,
          name: _nameController.text,
          category: _category,
          condition: _condition,
        ),
      );
    }

    if (!mounted) return;
    setState(() => _isSaving = false);

    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error), backgroundColor: Colors.red),
      );
    } else {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.equipment != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? 'Modifier équipement' : 'Nouvel équipement'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  TextFormField(
                    controller: _refController,
                    decoration: const InputDecoration(
                      labelText: 'Référence',
                      hintText: 'Ex: PC-2026-001',
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) {
                        return 'La référence est obligatoire';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _nameController,
                    decoration: const InputDecoration(
                      labelText: 'Nom',
                      hintText: 'Ex: Dell Latitude 5540',
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) {
                        return 'Le nom est obligatoire';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    value: _category,
                    decoration: const InputDecoration(
                      labelText: 'Catégorie',
                      border: OutlineInputBorder(),
                    ),
                    items: _categories
                        .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                        .toList(),
                    onChanged: (value) {
                      if (value != null) setState(() => _category = value);
                    },
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    value: _condition,
                    decoration: const InputDecoration(
                      labelText: 'État',
                      border: OutlineInputBorder(),
                    ),
                    items: _conditions
                        .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                        .toList(),
                    onChanged: (value) {
                      if (value != null) setState(() => _condition = value);
                    },
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      onPressed: _isSaving ? null : _save,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF2563EB),
                        foregroundColor: Colors.white,
                      ),
                      child: _isSaving
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : Text(isEdit ? 'Enregistrer' : 'Ajouter'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
