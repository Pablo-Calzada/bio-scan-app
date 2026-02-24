import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../../data/api/api_service.dart';
import '../../shared/style/colors.dart';
import '../../shared/widgets/bioscan_app_bar.dart';

class IngredienteBarf {
  final String nombre;
  final double proteina, grasa, fibra, calcio, fosforo;
  double gramos; // Mutable porque el usuario lo edita

  IngredienteBarf({
    required this.nombre,
    required this.proteina,
    required this.grasa,
    required this.fibra,
    required this.calcio,
    required this.fosforo,
    this.gramos = 0.0,
  });
}

class DietaBarfBuilderPage extends StatefulWidget {
  final int idAnimal;
  final String nombreAnimal;

  const DietaBarfBuilderPage({
    super.key,
    required this.idAnimal,
    required this.nombreAnimal,
  });

  @override
  State<DietaBarfBuilderPage> createState() => _DietaBarfBuilderPageState();
}

class _DietaBarfBuilderPageState extends State<DietaBarfBuilderPage> {
  final TextEditingController _searchController = TextEditingController();
  final ApiService _api = ApiService();
  bool _isSaving = false;

  // Lista de ingredientes seleccionados en el constructor
  final List<IngredienteBarf> _selectedItems = [];

  // MOCK de base de datos de ingredientes (luego se conectará a get_ingredientes.php)
  final List<IngredienteBarf> _dbIngredientes = [
    IngredienteBarf(
      nombre: "Carne de Pollo",
      proteina: 20.0,
      grasa: 9.0,
      fibra: 0.0,
      calcio: 12.0,
      fosforo: 15.0,
    ),
    IngredienteBarf(
      nombre: "Hígado de Ternera",
      proteina: 19.0,
      grasa: 4.0,
      fibra: 0.0,
      calcio: 8.0,
      fosforo: 350.0,
    ),
    IngredienteBarf(
      nombre: "Zanahoria",
      proteina: 1.0,
      grasa: 0.2,
      fibra: 3.0,
      calcio: 33.0,
      fosforo: 35.0,
    ),
    IngredienteBarf(
      nombre: "Hueso carnoso (Carcasa)",
      proteina: 14.0,
      grasa: 12.0,
      fibra: 0.0,
      calcio: 1500.0,
      fosforo: 900.0,
    ),
  ];

  List<IngredienteBarf> _searchResults = [];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _search(String query) {
    if (query.isEmpty) {
      setState(() => _searchResults = []);
      return;
    }
    setState(() {
      _searchResults = _dbIngredientes
          .where((item) => item.nombre.toLowerCase().contains(query.toLowerCase()))
          .toList();
    });
  }

  void _addItem(IngredienteBarf item) {
    // Evitar duplicados
    if (!_selectedItems.any((e) => e.nombre == item.nombre)) {
      setState(() {
        _selectedItems.add(
          IngredienteBarf(
            nombre: item.nombre,
            proteina: item.proteina,
            grasa: item.grasa,
            fibra: item.fibra,
            calcio: item.calcio,
            fosforo: item.fosforo,
            gramos: 100.0,
          ),
        );
      });
    }
    _searchController.clear();
    _search('');
  }

  // --- CÁLCULOS EN TIEMPO REAL ---
  double get _totalGramos => _selectedItems.fold(0, (sum, item) => sum + item.gramos);

  double get _totalProteina =>
      _selectedItems.fold(0, (sum, item) => sum + (item.proteina * item.gramos / 100));
  double get _totalGrasa =>
      _selectedItems.fold(0, (sum, item) => sum + (item.grasa * item.gramos / 100));
  double get _totalFibra =>
      _selectedItems.fold(0, (sum, item) => sum + (item.fibra * item.gramos / 100));
  double get _totalCalcio =>
      _selectedItems.fold(0, (sum, item) => sum + (item.calcio * item.gramos / 100));
  double get _totalFosforo =>
      _selectedItems.fold(0, (sum, item) => sum + (item.fosforo * item.gramos / 100));

  Future<void> _saveDieta() async {
    if (_selectedItems.isEmpty) return;

    setState(() => _isSaving = true);

    final List<Map<String, dynamic>> itemsParaPhp = _selectedItems
        .map((e) => {
              "ingrediente": e.nombre,
              "gramos": e.gramos,
            })
        .toList();

    final result = await _saveDietaHttp(widget.idAnimal, itemsParaPhp);

    if (!mounted) return;
    setState(() => _isSaving = false);

    if (result['status'] == 'success') {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Dieta BARF guardada con éxito"),
          backgroundColor: kGold,
        ),
      );
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text((result['message'] ?? 'Error') as String),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<Map<String, dynamic>> _saveDietaHttp(
    int idAnimal,
    List<Map<String, dynamic>> items,
  ) async {
    try {
      final base = _api.baseUrl.endsWith('/')
          ? _api.baseUrl.substring(0, _api.baseUrl.length - 1)
          : _api.baseUrl;

      final uri = Uri.parse('$base/save_dieta.php');

      final response = await http.post(
        uri,
        headers: {"Content-Type": "application/json; charset=UTF-8"},
        body: jsonEncode({
          "id_animal": idAnimal,
          "items": items,
        }),
      );

      final body = response.bodyBytes;
      final decoded = utf8.decode(body);
      final parsed = jsonDecode(decoded);

      if (parsed is Map<String, dynamic>) return parsed;
      return {"status": "error", "message": "Respuesta inválida del servidor"};
    } catch (_) {
      return {"status": "error", "message": "Fallo de conexión al guardar dieta"};
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: BioScanAppBar(
        title: "Constructor BARF - ${widget.nombreAnimal}",
        showBackButton: true,
      ),
      body: Column(
        children: [
          // BUSCADOR
          Padding(
            padding: const EdgeInsets.all(20),
            child: TextField(
              controller: _searchController,
              onChanged: _search,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(
                hintText: "Buscar alimento...",
                prefixIcon: Icon(Icons.search, color: kGold),
              ),
            ),
          ),

          // RESULTADOS DE BÚSQUEDA
          if (_searchResults.isNotEmpty)
            Container(
              height: 120,
              color: Colors.black54,
              child: ListView.builder(
                itemCount: _searchResults.length,
                itemBuilder: (ctx, i) {
                  final item = _searchResults[i];
                  return ListTile(
                    title: Text(item.nombre, style: const TextStyle(color: Colors.white)),
                    trailing: const Icon(Icons.add_circle, color: kGold),
                    onTap: () => _addItem(item),
                  );
                },
              ),
            ),

          // LISTA DE INGREDIENTES AÑADIDOS
          Expanded(
            child: _selectedItems.isEmpty
                ? const Center(
                    child: Text(
                      "Busca y añade alimentos para empezar",
                      style: TextStyle(color: Colors.grey),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(15),
                    itemCount: _selectedItems.length,
                    itemBuilder: (ctx, i) {
                      final item = _selectedItems[i];
                      return Card(
                        color: kSurface,
                        margin: const EdgeInsets.only(bottom: 10),
                        child: Padding(
                          padding: const EdgeInsets.all(15),
                          child: Row(
                            children: [
                              Expanded(
                                flex: 2,
                                child: Text(
                                  item.nombre,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                              Expanded(
                                flex: 1,
                                child: TextFormField(
                                  initialValue: item.gramos.toStringAsFixed(0),
                                  keyboardType: TextInputType.number,
                                  style: const TextStyle(
                                    color: kGold,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  decoration: const InputDecoration(
                                    suffixText: "g",
                                    suffixStyle: TextStyle(color: Colors.grey),
                                  ),
                                  onChanged: (val) {
                                    setState(() {
                                      item.gramos = double.tryParse(val) ?? 0.0;
                                    });
                                  },
                                ),
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete_outline, color: Colors.red),
                                onPressed: () => setState(() => _selectedItems.removeAt(i)),
                              )
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),

          // PANEL DE TOTALES EN TIEMPO REAL
          Container(
            padding: const EdgeInsets.all(25),
            decoration: BoxDecoration(
              color: Colors.black,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
              boxShadow: [
                BoxShadow(
                  color: kGold.withOpacity(0.1),
                  blurRadius: 20,
                ),
              ],
            ),
            child: Column(
              children: [
                const Text(
                  "Análisis Nutricional (Estimado)",
                  style: TextStyle(color: kGold, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 15),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _MacroInfo("Ración", "${_totalGramos.toStringAsFixed(0)}g"),
                    _MacroInfo("Proteína", "${_totalProteina.toStringAsFixed(1)}g"),
                    _MacroInfo("Grasa", "${_totalGrasa.toStringAsFixed(1)}g"),
                    _MacroInfo("Fibra", "${_totalFibra.toStringAsFixed(1)}g"),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _MacroInfo("Calcio", "${_totalCalcio.toStringAsFixed(0)}mg", isMineral: true),
                    _MacroInfo("Fósforo", "${_totalFosforo.toStringAsFixed(0)}mg", isMineral: true),
                  ],
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton.icon(
                    onPressed: _selectedItems.isEmpty || _isSaving ? null : _saveDieta,
                    icon: _isSaving
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(color: Colors.black, strokeWidth: 2),
                          )
                        : const Icon(Icons.save),
                    label: const Text("GUARDAR DIETA DEFINITIVA"),
                  ),
                )
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _MacroInfo(String label, String val, {bool isMineral = false}) {
    return Column(
      children: [
        Text(
          val,
          style: TextStyle(
            color: isMineral ? Colors.blueAccent : Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 10)),
      ],
    );
  }
}