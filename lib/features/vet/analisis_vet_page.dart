import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../shared/style/colors.dart';
import '../../shared/widgets/bioscan_app_bar.dart';

class AnalisisVetPage extends StatefulWidget {
  const AnalisisVetPage({super.key});

  @override
  State<AnalisisVetPage> createState() => _AnalisisVetPageState();
}

class _AnalisisVetPageState extends State<AnalisisVetPage> {
  final TextEditingController _petNameCtrl = TextEditingController();
  final TextEditingController _notesCtrl = TextEditingController();

  // Parámetros ejemplo (puedes cambiar por los de tu proyecto real)
  final TextEditingController _weightCtrl = TextEditingController(text: '10');
  final TextEditingController _temperatureCtrl = TextEditingController(text: '38.5');
  final TextEditingController _hrCtrl = TextEditingController(text: '90');

  String _analysisType = 'Chequeo general';

  final List<String> _analysisTypes = const [
    'Chequeo general',
    'Digestivo',
    'Dermatológico',
    'Renal',
    'Hepático',
    'Endocrino',
  ];

  @override
  void dispose() {
    _petNameCtrl.dispose();
    _notesCtrl.dispose();
    _weightCtrl.dispose();
    _temperatureCtrl.dispose();
    _hrCtrl.dispose();
    super.dispose();
  }

  String _buildReport() {
    final petName = _petNameCtrl.text.trim().isEmpty ? 'Mascota' : _petNameCtrl.text.trim();
    final weight = _weightCtrl.text.trim();
    final temp = _temperatureCtrl.text.trim();
    final hr = _hrCtrl.text.trim();
    final notes = _notesCtrl.text.trim();

    final interpretation = _interpret(
      weight: double.tryParse(weight.replaceAll(',', '.')),
      temperature: double.tryParse(temp.replaceAll(',', '.')),
      hr: int.tryParse(hr),
    );

    return '''
BIO-SCAN — Informe de análisis (borrador)

• Mascota: $petName
• Tipo: $_analysisType

PARÁMETROS
• Peso: ${weight.isEmpty ? '—' : '$weight kg'}
• Temperatura: ${temp.isEmpty ? '—' : '$temp ºC'}
• Frecuencia cardiaca: ${hr.isEmpty ? '—' : '$hr bpm'}

INTERPRETACIÓN (orientativa)
$interpretation

NOTAS
${notes.isEmpty ? '—' : notes}

(Informe generado por Bio-Scan)
''';
  }

  String _interpret({double? weight, double? temperature, int? hr}) {
    final lines = <String>[];

    if (weight == null || weight <= 0) {
      lines.add('• Peso: no informado o no válido.');
    } else {
      lines.add('• Peso: $weight kg.');
    }

    if (temperature == null) {
      lines.add('• Temperatura: no informada.');
    } else if (temperature < 37.5) {
      lines.add('• Temperatura: baja (posible hipotermia).');
    } else if (temperature > 39.2) {
      lines.add('• Temperatura: alta (posible fiebre).');
    } else {
      lines.add('• Temperatura: dentro de rango habitual.');
    }

    if (hr == null) {
      lines.add('• Frecuencia cardiaca: no informada.');
    } else if (hr < 60) {
      lines.add('• Frecuencia cardiaca: baja (bradicardia).');
    } else if (hr > 140) {
      lines.add('• Frecuencia cardiaca: alta (taquicardia).');
    } else {
      lines.add('• Frecuencia cardiaca: dentro de rango habitual.');
    }

    lines.add('');
    lines.add('Nota: Esto es orientativo. Ajusta la lógica según especie/edad/raza y tu protocolo clínico.');

    return lines.join('\n');
  }

  void _copyReport() {
    final report = _buildReport();
    Clipboard.setData(ClipboardData(text: report));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Informe copiado al portapapeles'),
        backgroundColor: kGold,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const BioScanAppBar(
        title: 'Análisis Vet',
        showBackButton: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _Header(),
              const SizedBox(height: 14),

              _Card(
                child: Column(
                  children: [
                    TextField(
                      controller: _petNameCtrl,
                      style: const TextStyle(color: Colors.white),
                      decoration: const InputDecoration(
                        labelText: 'Nombre de la mascota (opcional)',
                        prefixIcon: Icon(Icons.pets, color: kGold),
                      ),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      value: _analysisType,
                      items: _analysisTypes
                          .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                          .toList(),
                      onChanged: (v) => setState(() => _analysisType = v ?? _analysisType),
                      decoration: const InputDecoration(
                        labelText: 'Tipo de análisis',
                        prefixIcon: Icon(Icons.biotech, color: kGold),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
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
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextField(
                            controller: _temperatureCtrl,
                            keyboardType: TextInputType.number,
                            style: const TextStyle(color: Colors.white),
                            decoration: const InputDecoration(
                              labelText: 'Temp (ºC)',
                              prefixIcon: Icon(Icons.thermostat, color: kGold),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _hrCtrl,
                      keyboardType: TextInputType.number,
                      style: const TextStyle(color: Colors.white),
                      decoration: const InputDecoration(
                        labelText: 'Frecuencia cardiaca (bpm)',
                        prefixIcon: Icon(Icons.favorite, color: kGold),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _notesCtrl,
                      maxLines: 4,
                      style: const TextStyle(color: Colors.white),
                      decoration: const InputDecoration(
                        labelText: 'Notas / Observaciones',
                        prefixIcon: Icon(Icons.notes, color: kGold),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),
              _Card(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'Vista previa (borrador)',
                      style: TextStyle(color: kGold, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.25),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.white.withOpacity(0.06)),
                      ),
                      child: Text(
                        _buildReport(),
                        style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 12, height: 1.25),
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      height: 50,
                      child: ElevatedButton.icon(
                        onPressed: _copyReport,
                        icon: const Icon(Icons.copy),
                        label: const Text('COPIAR INFORME'),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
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
            child: Icon(Icons.biotech, color: Colors.black),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Análisis Vet',
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                ),
                const SizedBox(height: 2),
                Text(
                  'Genera un borrador e interpretación orientativa.',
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

class _Card extends StatelessWidget {
  final Widget child;

  const _Card({required this.child});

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