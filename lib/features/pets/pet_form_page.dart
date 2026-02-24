import 'package:flutter/material.dart';

import '../../data/api/api_service.dart';
import '../../data/models/pet_profile.dart';
import '../../shared/style/colors.dart';
import '../../shared/widgets/bioscan_app_bar.dart';

enum PetFormMode { create, edit }

class PetFormPage extends StatefulWidget {
  final dynamic userId;
  final PetFormMode mode;
  final PetProfile? pet;

  const PetFormPage({
    super.key,
    required this.userId,
    required this.mode,
    this.pet,
  });

  @override
  State<PetFormPage> createState() => _PetFormPageState();
}

class _PetFormPageState extends State<PetFormPage> {
  final ApiService _api = ApiService();

  final TextEditingController _nameCtrl = TextEditingController();
  final TextEditingController _speciesCtrl = TextEditingController();
  final TextEditingController _breedCtrl = TextEditingController();
  final TextEditingController _ageCtrl = TextEditingController();
  final TextEditingController _weightCtrl = TextEditingController();
  final TextEditingController _notesCtrl = TextEditingController();

  bool _saving = false;

  @override
  void initState() {
    super.initState();

    if (widget.mode == PetFormMode.edit && widget.pet != null) {
      final p = widget.pet!;
      _nameCtrl.text = p.name;
      _speciesCtrl.text = p.species;
      _breedCtrl.text = p.breed;
      _ageCtrl.text = p.age > 0 ? p.age.toString() : '';
      _weightCtrl.text = p.weight > 0 ? p.weight.toStringAsFixed(1) : '';
      _notesCtrl.text = (p.notes ?? '');
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _speciesCtrl.dispose();
    _breedCtrl.dispose();
    _ageCtrl.dispose();
    _weightCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  void _snack(String msg, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: color),
    );
  }

  Future<void> _save() async {
    final name = _nameCtrl.text.trim();
    final species = _speciesCtrl.text.trim();
    final breed = _breedCtrl.text.trim();
    final age = int.tryParse(_ageCtrl.text.trim()) ?? 0;
    final weight = double.tryParse(_weightCtrl.text.replaceAll(',', '.').trim()) ?? 0.0;
    final notes = _notesCtrl.text.trim();

    if (name.isEmpty) {
      _snack('El nombre es obligatorio', kWarning);
      return;
    }
    if (species.isEmpty) {
      _snack('La especie es obligatoria', kWarning);
      return;
    }

    setState(() => _saving = true);

    Map<String, dynamic> result;

    try {
      if (widget.mode == PetFormMode.create) {
        result = await _api.createPet(
          userId: widget.userId,
          name: name,
          species: species,
          breed: breed.isEmpty ? null : breed,
          age: age <= 0 ? null : age.toString(),
          weight: weight <= 0 ? null : weight.toString(),
        );
      } else {
        // Si tu backend tiene endpoint update_pet.php, lo conectaremos luego.
        // Por ahora hacemos createPet como fallback y avisamos.
        result = {
          'status': 'error',
          'message': 'Edición aún no conectada (falta update_pet.php)',
        };
      }
    } catch (_) {
      result = {'status': 'error', 'message': 'Error de red'};
    }

    if (!mounted) return;
    setState(() => _saving = false);

    if (result['status'] == 'success') {
      _snack('Guardado correctamente', kSuccess);
      Navigator.pop(context, true);
    } else {
      _snack((result['message'] ?? 'Error') as String, kError);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.mode == PetFormMode.edit;

    return Scaffold(
      appBar: BioScanAppBar(
        title: isEdit ? 'Editar mascota' : 'Nueva mascota',
        showBackButton: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _FormCard(
                child: Column(
                  children: [
                    TextField(
                      controller: _nameCtrl,
                      style: const TextStyle(color: Colors.white),
                      decoration: const InputDecoration(
                        labelText: 'Nombre',
                        prefixIcon: Icon(Icons.pets, color: kGold),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _speciesCtrl,
                      style: const TextStyle(color: Colors.white),
                      decoration: const InputDecoration(
                        labelText: 'Especie',
                        prefixIcon: Icon(Icons.category, color: kGold),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _breedCtrl,
                      style: const TextStyle(color: Colors.white),
                      decoration: const InputDecoration(
                        labelText: 'Raza (opcional)',
                        prefixIcon: Icon(Icons.badge, color: kGold),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _ageCtrl,
                            keyboardType: TextInputType.number,
                            style: const TextStyle(color: Colors.white),
                            decoration: const InputDecoration(
                              labelText: 'Edad (años)',
                              prefixIcon: Icon(Icons.cake, color: kGold),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextField(
                            controller: _weightCtrl,
                            keyboardType: TextInputType.number,
                            style: const TextStyle(color: Colors.white),
                            decoration: const InputDecoration(
                              labelText: 'Peso (kg)',
                              prefixIcon: Icon(Icons.monitor_weight, color: kGold),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _notesCtrl,
                      style: const TextStyle(color: Colors.white),
                      maxLines: 3,
                      decoration: const InputDecoration(
                        labelText: 'Notas (opcional)',
                        prefixIcon: Icon(Icons.notes, color: kGold),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                height: 50,
                child: ElevatedButton.icon(
                  onPressed: _saving ? null : _save,
                  icon: _saving
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(color: Colors.black, strokeWidth: 2),
                        )
                      : const Icon(Icons.save),
                  label: Text(isEdit ? 'GUARDAR CAMBIOS' : 'CREAR MASCOTA'),
                ),
              ),
              if (isEdit)
                Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: Text(
                    'Nota: la edición aún no está conectada. Si quieres, hacemos update_pet.php y lo enlazamos.',
                    style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 12),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FormCard extends StatelessWidget {
  final Widget child;

  const _FormCard({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: kSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.08)),
      ),
      child: child,
    );
  }
}