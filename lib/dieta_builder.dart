import 'package:flutter/material.dart';
import 'dart:math';
import 'package:flutter_application_1/api_service.dart';
import 'package:flutter_application_1/data.dart'; 
import 'package:flutter_application_1/widgets.dart'; 
import 'package:flutter_application_1/main.dart'; 

class IngredienteBarf {
  final String nombre;
  final double proteina, grasa, fibra, calcio, fosforo, kcal;
  double gramos; 

  IngredienteBarf({
    required this.nombre, required this.proteina, required this.grasa, 
    required this.fibra, required this.calcio, required this.fosforo, required this.kcal,
    this.gramos = 0.0,
  });

  factory IngredienteBarf.fromJson(Map<String, dynamic> json) {
    return IngredienteBarf(
      nombre: json['nombre'] ?? json['Nombre'] ?? json['Ingrediente'] ?? 'Desconocido',
      proteina: double.tryParse(json['proteina_bruta']?.toString() ?? json['proteina']?.toString() ?? '0') ?? 0.0,
      grasa: double.tryParse(json['grasa_bruta']?.toString() ?? json['grasa']?.toString() ?? '0') ?? 0.0,
      fibra: double.tryParse(json['fibra']?.toString() ?? '0') ?? 0.0,
      calcio: double.tryParse(json['calcio']?.toString() ?? '0') ?? 0.0,
      fosforo: double.tryParse(json['fosforo']?.toString() ?? '0') ?? 0.0,
      kcal: double.tryParse(json['calorias']?.toString() ?? json['kcal']?.toString() ?? json['energia']?.toString() ?? '0') ?? 0.0,
    );
  }
}

class DietaBarfBuilderPage extends StatefulWidget {
  final int idAnimal;
  final String nombreAnimal;

  const DietaBarfBuilderPage({super.key, required this.idAnimal, required this.nombreAnimal});

  @override
  State<DietaBarfBuilderPage> createState() => _DietaBarfBuilderPageState();
}

class _DietaBarfBuilderPageState extends State<DietaBarfBuilderPage> {
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _nombreDietaController = TextEditingController(); 
  final ApiService _api = ApiService();
  bool _isSaving = false;
  bool _isLoadingDb = true; 

  List<IngredienteBarf> _selectedItems = [];
  List<IngredienteBarf> _dbIngredientes = []; 
  List<IngredienteBarf> _searchResults = [];

  Map<String, List<IngredienteBarf>> _dietasGuardadas = {};
  String? _dietaSeleccionada; 

  double _pesoMascota = 0;
  double _racionObjetivo = 0;

  @override
  void initState() {
    super.initState();
    _calcularRacionObjetivo();
    _cargarBaseDeDatos(); 
  }

  void _calcularRacionObjetivo() {
    final pet = activePetNotifier.value;
    if (pet != null) {
      _pesoMascota = double.tryParse(pet['peso_kg'].toString()) ?? 0;
      String act = pet['actividad']?.toString().toLowerCase() ?? 'media';
      int indexAct = act == 'baja' ? 0 : (act == 'alta' ? 2 : 1);
      double rer = 70 * pow(_pesoMascota, 0.75).toDouble();
      _racionObjetivo = ((rer * [1.2, 1.5, 1.8][indexAct]) / 3.5).roundToDouble(); 
    }
  }

  void _cargarBaseDeDatos() async {
    final ingredientesBD = await _api.getIngredientesBarf();
    final dietaRaw = await _api.getDietaAnimal(widget.idAnimal);
    
    if (mounted) {
      setState(() {
        _dbIngredientes = ingredientesBD.map((e) => IngredienteBarf.fromJson(e)).toList();
        _dietasGuardadas.clear();

        for (var row in dietaRaw) {
          String nombreD = row['nombre'] ?? 'Dieta Base';
          
          // BLINDAJE: Siempre creamos la dieta en el mapa para que aparezca la pestaña
          if (!_dietasGuardadas.containsKey(nombreD)) {
            _dietasGuardadas[nombreD] = [];
          }

          // Solo procesamos el ingrediente si no es null 
          if (row['ingrediente'] != null) {
            String nombreIngLimpio = row['ingrediente'].toString().trim().toLowerCase();

            final ingCatalogo = _dbIngredientes.firstWhere(
              (ing) => ing.nombre.trim().toLowerCase() == nombreIngLimpio,
              orElse: () => IngredienteBarf(nombre: row['ingrediente'], proteina: 0.0, grasa: 0.0, fibra: 0.0, calcio: 0.0, fosforo: 0.0, kcal: 0.0),
            );

            bool yaExiste = _dietasGuardadas[nombreD]!.any((item) => item.nombre == ingCatalogo.nombre);
            
            if (!yaExiste) {
              _dietasGuardadas[nombreD]!.add(
                IngredienteBarf(
                  nombre: ingCatalogo.nombre, 
                  proteina: ingCatalogo.proteina, grasa: ingCatalogo.grasa, fibra: ingCatalogo.fibra,
                  calcio: ingCatalogo.calcio, fosforo: ingCatalogo.fosforo, kcal: ingCatalogo.kcal,
                  gramos: double.tryParse(row['gramos'].toString()) ?? 0.0,
                )
              );
            }
          }
        }

        if (_dietasGuardadas.isNotEmpty) {
          _seleccionarDieta(_dietasGuardadas.keys.first);
        }
        _isLoadingDb = false; 
      });
    }
  }

  void _seleccionarDieta(String? nombreDieta) {
    setState(() {
      _dietaSeleccionada = nombreDieta;
      if (nombreDieta == null) {
        _nombreDietaController.clear();
        _selectedItems = [];
      } else {
        _nombreDietaController.text = nombreDieta;
        _selectedItems = _dietasGuardadas[nombreDieta]!.map((e) => IngredienteBarf(
          nombre: e.nombre, proteina: e.proteina, grasa: e.grasa, 
          fibra: e.fibra, calcio: e.calcio, fosforo: e.fosforo, kcal: e.kcal, gramos: e.gramos
        )).toList();
      }
    });
  }

  String _quitarTildes(String texto) {
    return texto.toLowerCase()
        .replaceAll(RegExp(r'[áàäâ]'), 'a')
        .replaceAll(RegExp(r'[éèëê]'), 'e')
        .replaceAll(RegExp(r'[íìïî]'), 'i')
        .replaceAll(RegExp(r'[óòöô]'), 'o')
        .replaceAll(RegExp(r'[úùüû]'), 'u');
  }

  void _search(String query) {
    if (query.isEmpty) {
      setState(() => _searchResults = []);
      return;
    }
    
    String busquedaLimpia = _quitarTildes(query);
    setState(() {
      _searchResults = _dbIngredientes.where((item) {
        String nombreLimpio = _quitarTildes(item.nombre);
        return nombreLimpio.contains(busquedaLimpia);
      }).toList();
    });
  }

  void _addItem(IngredienteBarf item) {
    if (!_selectedItems.any((e) => e.nombre == item.nombre)) {
      setState(() {
        _selectedItems.add(
          IngredienteBarf(
            nombre: item.nombre, proteina: item.proteina, grasa: item.grasa, 
            fibra: item.fibra, calcio: item.calcio, fosforo: item.fosforo, kcal: item.kcal, gramos: 100.0
          )
        );
      });
    }
    _searchController.clear();
    _search('');
  }

  // --- MOTOR DE CÁLCULO ---
  double get _totalGramos => _selectedItems.fold(0, (sum, item) => sum + item.gramos);
  double get _totalKcal => _selectedItems.fold(0, (sum, item) => sum + (item.kcal * item.gramos / 100));
  double get _totalProteina => _selectedItems.fold(0, (sum, item) => sum + (item.proteina * item.gramos / 100));
  double get _totalGrasa => _selectedItems.fold(0, (sum, item) => sum + (item.grasa * item.gramos / 100));
  double get _totalFibra => _selectedItems.fold(0, (sum, item) => sum + (item.fibra * item.gramos / 100));
  double get _totalCalcio => _selectedItems.fold(0, (sum, item) => sum + (item.calcio * item.gramos / 100));
  double get _totalFosforo => _selectedItems.fold(0, (sum, item) => sum + (item.fosforo * item.gramos / 100));

  double get _protPorKg => _pesoMascota > 0 ? _totalProteina / _pesoMascota : 0;
  double get _kcalPorKg => _pesoMascota > 0 ? _totalKcal / _pesoMascota : 0;

  double get _porcentajeRacion {
    if (_racionObjetivo <= 0) return 0.0;
    if (_totalGramos.round() == _racionObjetivo.round()) return 100.0;
    double pct = (_totalGramos / _racionObjetivo) * 100;
    return double.parse(pct.toStringAsFixed(1)); 
  }

  void _saveDieta() async {
    if (_selectedItems.isEmpty) return;
    if (_nombreDietaController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Debes ponerle un nombre a la dieta"), backgroundColor: Colors.orange));
      return;
    }

    setState(() => _isSaving = true);

    List<Map<String, dynamic>> itemsParaPhp = _selectedItems.map((e) => {
      "ingrediente": e.nombre,
      "gramos": e.gramos
    }).toList();

    final result = await _api.saveDietaBarf(widget.idAnimal, _nombreDietaController.text, itemsParaPhp); 
    
    setState(() => _isSaving = false);

    if (result['status'] == 'success') {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Dieta guardada con éxito"), backgroundColor: kGold));
      _cargarBaseDeDatos(); 
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(result['message']), backgroundColor: Colors.red));
    }
  }

  @override
  Widget build(BuildContext context) {
    bool racionAlcanzada = _totalGramos.round() >= _racionObjetivo.round() && _racionObjetivo > 0;

    return Scaffold(
      appBar: AppBar(title: Text("Formular: ${widget.nombreAnimal}")),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 20),
            color: kCardBg,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text("Ración Objetivo:", style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold)),
                Text("${_racionObjetivo.toStringAsFixed(0)} g/día", style: const TextStyle(color: kGold, fontSize: 18, fontWeight: FontWeight.bold)),
              ],
            ),
          ),

          if (!_isLoadingDb)
            Container(
              height: 55,
              padding: const EdgeInsets.only(top: 10),
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                children: [
                  ChoiceChip(
                    label: const Text("+ Nueva Dieta", style: TextStyle(fontWeight: FontWeight.bold)),
                    selected: _dietaSeleccionada == null,
                    selectedColor: kGold,
                    backgroundColor: Colors.black,
                    onSelected: (val) => _seleccionarDieta(null),
                  ),
                  const SizedBox(width: 10),
                  ..._dietasGuardadas.keys.map((nombre) {
                    return Padding(
                      padding: const EdgeInsets.only(right: 10),
                      child: ChoiceChip(
                        label: Text(nombre),
                        selected: _dietaSeleccionada == nombre,
                        selectedColor: kGold,
                        backgroundColor: Colors.black,
                        onSelected: (val) => _seleccionarDieta(nombre),
                      ),
                    );
                  }).toList(),
                ],
              ),
            ),

          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                TextField(
                  controller: _nombreDietaController,
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                  decoration: InputDecoration(
                    hintText: "Nombre de la dieta (Ej. Pollo Renal)", 
                    prefixIcon: const Icon(Icons.edit_document, color: kGold),
                    filled: true, fillColor: Colors.black45,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none)
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _searchController,
                  onChanged: _search,
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    hintText: "Buscar alimento sin tildes...", 
                    prefixIcon: const Icon(Icons.search, color: kGold),
                    filled: true, fillColor: Colors.black45,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none)
                  ),
                ),
              ],
            ),
          ),
          
          if (_isLoadingDb) 
            const Padding(padding: EdgeInsets.all(20.0), child: Center(child: CircularProgressIndicator(color: kGold))),

          if (_searchResults.isNotEmpty)
            Container(
              height: 140,
              color: Colors.black54,
              child: ListView.builder(
                itemCount: _searchResults.length,
                itemBuilder: (ctx, i) {
                  final item = _searchResults[i];
                  return ListTile(
                    title: Text(item.nombre, style: const TextStyle(color: Colors.white)),
                    subtitle: Text("Prot: ${item.proteina}% | Grasa: ${item.grasa}%", style: const TextStyle(color: Colors.grey, fontSize: 11)),
                    trailing: const Icon(Icons.add_circle, color: kGold),
                    onTap: () => _addItem(item),
                  );
                },
              ),
            ),
            
          Expanded(
            child: _selectedItems.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.restaurant_menu, size: 60, color: Colors.grey.withOpacity(0.5)),
                        const SizedBox(height: 15),
                        const Text("Busca y añade alimentos para empezar", style: TextStyle(color: Colors.grey)),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 15),
                    itemCount: _selectedItems.length,
                    itemBuilder: (ctx, i) {
                      final item = _selectedItems[i];
                      return Card(
                        color: kCardBg,
                        margin: const EdgeInsets.only(bottom: 10),
                        child: Padding(
                          padding: const EdgeInsets.all(10),
                          child: Row(
                            children: [
                              Expanded(flex: 3, child: Text(item.nombre, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 13))),
                              Expanded(
                                flex: 2,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 5),
                                  decoration: BoxDecoration(color: Colors.black, borderRadius: BorderRadius.circular(8)),
                                  child: TextFormField(
                                    key: ObjectKey(item), 
                                    initialValue: item.gramos.toStringAsFixed(0),
                                    keyboardType: TextInputType.number,
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(color: kGold, fontWeight: FontWeight.bold, fontSize: 16),
                                    decoration: const InputDecoration(suffixText: "g", suffixStyle: TextStyle(color: Colors.grey, fontSize: 12), border: InputBorder.none),
                                    onChanged: (val) {
                                      setState(() {
                                        item.gramos = double.tryParse(val) ?? 0.0;
                                      });
                                    },
                                  ),
                                ),
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                                onPressed: () => setState(() => _selectedItems.removeAt(i)),
                              )
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
          
          Container(
            padding: const EdgeInsets.all(25),
            decoration: BoxDecoration(color: Colors.black, borderRadius: const BorderRadius.vertical(top: Radius.circular(30)), boxShadow: [BoxShadow(color: racionAlcanzada ? Colors.green.withOpacity(0.1) : kGold.withOpacity(0.1), blurRadius: 20)]),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text("Total: ${_totalGramos.toStringAsFixed(0)} g", style: TextStyle(color: racionAlcanzada ? Colors.green : Colors.white, fontWeight: FontWeight.bold, fontSize: 18)),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(color: kCardBg, borderRadius: BorderRadius.circular(8)),
                      child: Text(
                        _porcentajeRacion == 100.0 ? "100% Objetivo" : "${_porcentajeRacion.toStringAsFixed(1)} % Objetivo", 
                        style: const TextStyle(color: kGold, fontSize: 12, fontWeight: FontWeight.bold)
                      ),
                    )
                  ],
                ),
                const SizedBox(height: 15),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _macroInfo("Kcal", _totalKcal.toStringAsFixed(2), Icons.local_fire_department),
                    _macroInfo("Proteína", "${_totalProteina.toStringAsFixed(2)}g", Icons.fitness_center),
                    _macroInfo("Grasa", "${_totalGrasa.toStringAsFixed(2)}g", Icons.opacity), 
                  ],
                ),
                const SizedBox(height: 10),
                const Divider(color: Colors.white10),
                const SizedBox(height: 5),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _macroInfo("Prot/Kg", "${_protPorKg.toStringAsFixed(2)}g", Icons.pets, isMineral: true),
                    _macroInfo("Calcio", "${_totalCalcio.toStringAsFixed(2)}mg", Icons.science, isMineral: true),
                    _macroInfo("Fósforo", "${_totalFosforo.toStringAsFixed(2)}mg", Icons.science, isMineral: true),
                  ],
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity, height: 50,
                  child: ElevatedButton.icon(
                    onPressed: _selectedItems.isEmpty || _isSaving ? null : _saveDieta,
                    style: ElevatedButton.styleFrom(backgroundColor: racionAlcanzada ? Colors.green : kGold),
                    icon: _isSaving ? const CircularProgressIndicator(color: Colors.black) : const Icon(Icons.save),
                    label: Text(racionAlcanzada ? "GUARDAR DIETA COMPLETA" : "GUARDAR DIETA (Incompleta)", style: const TextStyle(fontWeight: FontWeight.bold)),
                  ),
                )
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _macroInfo(String label, String val, IconData icon, {bool isMineral = false}) {
    return Column(
      children: [
        Icon(icon, size: 16, color: isMineral ? Colors.blueAccent : Colors.grey),
        const SizedBox(height: 4),
        Text(val, style: TextStyle(color: isMineral ? Colors.blueAccent : Colors.white, fontWeight: FontWeight.bold, fontSize: 14)),
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 10)),
      ],
    );
  }
}