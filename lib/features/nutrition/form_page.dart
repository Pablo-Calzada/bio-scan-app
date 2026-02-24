import 'dart:math';

import 'package:flutter/material.dart';
import '../pdf/pdf_generator.dart';
import '../../data/api/api_service.dart';
import '../../data/models/pet_profile.dart';
import '../../shared/style/colors.dart';
import '../../shared/widgets/bioscan_app_bar.dart';
import 'dieta_builder.dart';

class FormularioPage extends StatefulWidget {
  final dynamic userId;
  final String? userName;

  const FormularioPage({
    super.key,
    this.userId,
    this.userName,
  });

  @override
  State<FormularioPage> createState() => _FormularioPageState();
}

class _FormularioPageState extends State<FormularioPage> {
  final ApiService _api = ApiService();

  // Campos manuales (fallback si no hay listado)
  final TextEditingController _petIdCtrl = TextEditingController();
  final TextEditingController _petNameCtrl = TextEditingController();
  final TextEditingController _weightCtrl = TextEditingController(text: "10");

  // Dropdown actividad
  String _activity = 'Mantenimiento';
  final Map<String, double> _activityFactors = const {
    'Mantenimiento': 1.6,
    'Baja actividad': 1.4,
    'Alta actividad': 2.0,
    'Cachorro': 2.5,
    'Pérdida peso': 1.2,
  };

  // Mascotas cargadas
  bool _loadingPets = false;
  List<PetProfile> _pets = [];
  PetProfile? _selectedPet;

  @override
  void initState() {
    super.initState();
    _loadPetsIfPossible();
  }

  @override
  void dispose() {
    _petIdCtrl.dispose();
    _petNameCtrl.dispose();
    _weightCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadPetsIfPossible() async {
    if (widget.userId == null) return;

    setState(() => _loadingPets = true);

    Map<String, dynamic> result;
    try {
      result = await _api.getMyPets(userId: widget.userId);
    } catch (_) {
      result = {'status': 'error', 'message': 'Error de red'};
    }

    if (!mounted) return;

    final status = (result['status'] ?? '').toString();
    if (status == 'success') {
      final data = result['data'];
      if (data is List) {
        final parsed = <PetProfile>[];
        for (final item in data) {
          if (item is Map<String, dynamic>) {
            parsed.add(PetProfile.fromJson(item));
          } else if (item is Map) {
            parsed.add(PetProfile.fromJson(item.cast<String, dynamic>()));
          }
        }
        setState(() {
          _pets = parsed;
          _selectedPet = parsed.isNotEmpty ? parsed.first : null;

          // Pre-rellenar manuales por comodidad
          if (_selectedPet != null) {
            _petIdCtrl.text = _selectedPet!.id.toString();
            _petNameCtrl.text = _selectedPet!.name;
            if (_selectedPet!.weight > 0) {
              _weightCtrl.text = _selectedPet!.weight.toStringAsFixed(1);
            }
          }
        });
      }
    }

    setState(() => _loadingPets = false);
  }

  int? get _petId {
    final v = int.tryParse(_petIdCtrl.text.trim());
    if (v == null || v <= 0) return null;
    return v;
  }

  String get _petName {
    final v = _petNameCtrl.text.trim();
    return v.isEmpty ? 'Mascota' : v;
  }

  double get _weightKg {
    final v = double.tryParse(_weightCtrl.text.replaceAll(',', '.').trim());
    if (v == null || v <= 0) return 0.0;
    return v;
  }

  double _rer(double kg) {
    // RER = 70 * (kg^0.75)
    return 70.0 * pow(kg, 0.75);
  }

  double _mer(double kg, double factor) => _rer(kg) * factor;

  void _openBarfBuilder() {
    final id = _petId;
    if (id == null) {
      _snack('Indica un ID de mascota válido', kWarning);
      return;
    }
    if (_weightKg <= 0) {
      _snack('Indica un peso válido (kg)', kWarning);
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => DietaBarfBuilderPage(
          idAnimal: id,
          nombreAnimal: _petName,
        ),
      ),
    );
  }

  void _snack(String msg, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: color),
    );
  }

  @override
  Widget build(BuildContext context) {
    final factor = _activityFactors[_activity] ?? 1.6;
    final rer = _weightKg > 0 ? _rer(_weightKg) : 0.0;
    final mer = _weightKg > 0 ? _mer(_weightKg, factor) : 0.0;

    return Scaffold(
      appBar: const BioScanAppBar(
        title: 'Nutrición',
        showBackButton: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _Header(userName: widget.userName),
              const SizedBox(height: 14),

              // Selector de mascota si hay backend/userId
              if (widget.userId != null) ...[
                _SectionTitle(title: 'Mascota'),
                const SizedBox(height: 8),
                _loadingPets
                    ? const Center(child: CircularProgressIndicator())
                    : _pets.isEmpty
                        ? Text(
                            'No se han encontrado mascotas para este usuario. Puedes meter ID/NOMBRE manual.',
                            style: TextStyle(color: Colors.white.withOpacity(0.7)),
                          )
                        : DropdownButtonFormField<PetProfile>(
                            value: _selectedPet,
                            items: _pets
                                .map(
                                  (p) => DropdownMenuItem(
                                    value: p,
                                    child: Text('${p.name} (ID ${p.id})'),
                                  ),
                                )
                                .toList(),
                            onChanged: (p) {
                              setState(() {
                                _selectedPet = p;
                                if (p != null) {
                                  _petIdCtrl.text = p.id.toString();
                                  _petNameCtrl.text = p.name;
                                  if (p.weight > 0) {
                                    _weightCtrl.text = p.weight.toStringAsFixed(1);
                                  }
                                }
                              });
                            },
                          ),
                const SizedBox(height: 14),
              ],

              _SectionTitle(title: 'Datos básicos'),
              const SizedBox(height: 8),

              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _petIdCtrl,
                      keyboardType: TextInputType.number,
                      style: const TextStyle(color: Colors.white),
                      decoration: const InputDecoration(
                        labelText: 'ID Mascota',
                        prefixIcon: Icon(Icons.badge, color: kGold),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: TextField(
                      controller: _petNameCtrl,
                      style: const TextStyle(color: Colors.white),
                      decoration: const InputDecoration(
                        labelText: 'Nombre',
                        prefixIcon: Icon(Icons.pets, color: kGold),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),
              TextField(
                controller: _weightCtrl,
                keyboardType: TextInputType.number,
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(
                  labelText: 'Peso (kg)',
                  prefixIcon: Icon(Icons.monitor_weight, color: kGold),
                ),
                onChanged: (_) => setState(() {}),
              ),

              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: _activity,
                items: _activityFactors.keys
                    .map((k) => DropdownMenuItem(value: k, child: Text(k)))
                    .toList(),
                onChanged: (v) {
                  if (v == null) return;
                  setState(() => _activity = v);
                },
                decoration: const InputDecoration(
                  labelText: 'Actividad / Estado',
                  prefixIcon: Icon(Icons.directions_run, color: kGold),
                ),
              ),

              const SizedBox(height: 18),
              _SectionTitle(title: 'Estimación energética'),
              const SizedBox(height: 10),

              _InfoCard(
                rows: [
                  _InfoRow('RER (kcal/día)', rer == 0 ? '—' : rer.toStringAsFixed(0)),
                  _InfoRow('Factor', factor.toStringAsFixed(2)),
                  _InfoRow('MER (kcal/día)', mer == 0 ? '—' : mer.toStringAsFixed(0)),
                ],
              ),

              const SizedBox(height: 18),
              _SectionTitle(title: 'Constructor BARF'),
              const SizedBox(height: 10),
              Text(
                'Usa el constructor para montar una dieta con ingredientes y ver macros/minerales en tiempo real.',
                style: TextStyle(color: Colors.white.withOpacity(0.7)),
              ),
              const SizedBox(height: 12),

              SizedBox(
                height: 50,
                child: ElevatedButton.icon(
                  onPressed: _openBarfBuilder,
                  icon: const Icon(Icons.restaurant_menu),
                  label: const Text('ABRIR CONSTRUCTOR BARF'),
                ),
              ),

              const SizedBox(height: 14),
              Text(
                'Nota: Este formulario está preparado para conectarlo a tus cálculos NRC/FEDIAF y exportación PDF.',
                style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 12),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  final String? userName;

  const _Header({this.userName});

  @override
  Widget build(BuildContext context) {
    final name = (userName ?? '').trim().isEmpty ? 'Usuario' : userName!.trim();
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: kSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.08)),
      ),
      child: Row(
        children: [
          const CircleAvatar(
            radius: 22,
            backgroundColor: kGold,
            child: Icon(Icons.restaurant_menu, color: Colors.black),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Nutrición • $name',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Cálculo energético y acceso a constructor BARF',
                  style: TextStyle(color: Colors.white.withOpacity(0.65), fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;

  const _SectionTitle({required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: const TextStyle(
        color: Colors.white,
        fontWeight: FontWeight.bold,
        fontSize: 15,
      ),
    );
  }
}

class _InfoRow {
  final String label;
  final String value;

  const _InfoRow(this.label, this.value);
}

class _InfoCard extends StatelessWidget {
  final List<_InfoRow> rows;

  const _InfoCard({required this.rows});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: kSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.08)),
      ),
      child: Column(
        children: rows
            .map(
              (r) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        r.label,
                        style: TextStyle(color: Colors.white.withOpacity(0.75)),
                      ),
                    ),
                    Text(
                      r.value,
                      style: const TextStyle(
                        color: kGold,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            )
            .toList(),
      ),
    );
  }
}