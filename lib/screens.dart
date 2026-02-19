import 'package:flutter/material.dart';
import 'package:flutter_application_1/data.dart';
import 'package:flutter_application_1/widgets.dart';
import 'dart:math';
import 'package:flutter_application_1/api_service.dart';
import 'package:flutter_application_1/pdf_generator.dart';

// PANTALLA 1: DASHBOARD (HOME)
class HomePage extends StatelessWidget {
  final int userId;
  final String userName;
  const HomePage({super.key, required this.userId, required this.userName});

  void _simularEscaneo(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E1E),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 20),
            const CircularProgressIndicator(color: Color(0xFFD4AF37)), 
            const SizedBox(height: 20),
            const Text("Iniciando Bio-Scan...", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            Text("Conectando con sensores...", style: TextStyle(color: Colors.grey[400], fontSize: 12)),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );

    Future.delayed(const Duration(seconds: 3), () {
      Navigator.pop(context); 
      Navigator.push(context, MaterialPageRoute(builder: (c) => AnalisisVetPage(idUsuario: userId, userName: userName)));
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("¡Escaneo completado con éxito!"), backgroundColor: Color(0xFFD4AF37))
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: BioScanAppBar(
        userId: userId, 
        userName: userName,
        showSearch: true,
      ),
      drawer: BioScanDrawer(
        userId: userId,
        userName: userName
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(30.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start, 
          children: [
            Center(
              child: Container(
                constraints: const BoxConstraints(maxWidth: 600),
                width: double.infinity,
                child: Text('Hola, $userName 👋', style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: kGold)),
              ),
            ),
            const SizedBox(height: 30),
            
            Center(
              child: Container(
                constraints: const BoxConstraints(maxWidth: 600),
                child: const Row(
                  children: [
                    Expanded(child: DashboardCard(title: 'Pacientes Hoy', value: '12', icon: Icons.pets)),
                    SizedBox(width: 10), 
                    Expanded(child: DashboardCard(title: 'Escaneos Bio', value: '5', icon: Icons.qr_code_scanner)),
                    SizedBox(width: 10),
                    Expanded(child: DashboardCard(title: 'Dietas Env.', value: '8', icon: Icons.delivery_dining)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 40),
            
            Center(
              child: Container(
                constraints: const BoxConstraints(maxWidth: 600),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Accesos Rápidos', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),
                    const SizedBox(height: 15),
                    Row(
                      children: [
                        Expanded(child: _buildQuickAccessBtn(context, "Nuevo\nPaciente", Icons.add_circle_outline,
                         () => Navigator.push(context, MaterialPageRoute(builder: (c) => AnalisisVetPage(idUsuario: userId, userName: userName))))),
                        const SizedBox(width: 10),
                        Expanded(child: _buildQuickAccessBtn(context, "Mis\nPacientes", Icons.format_list_bulleted, 
                         () => Navigator.push(context, MaterialPageRoute(builder: (c) => MisPacientesPage(idUsuario: userId))))),
                        const SizedBox(width: 10),
                        Expanded(child: _buildQuickAccessBtn(context, "Calculadora\nNutricional", Icons.calculate,
                         () => Navigator.push(context, MaterialPageRoute(builder: (c) => FormularioPage(userId: userId, userName: userName))))),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 40),
            
            Center(
              child: Container(
                constraints: const BoxConstraints(maxWidth: 600),
                child: _buildHeroCard(context), 
              ),
            ),
            const SizedBox(height: 40),
            
            Center(
              child: Container(
                constraints: const BoxConstraints(maxWidth: 600),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Próximas Citas', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: kGold)),
                    const SizedBox(height: 15),
                    Container(
                      decoration: BoxDecoration(color: kCardBg, borderRadius: BorderRadius.circular(15), border: Border.all(color: Colors.white10)),
                      child: const Column(
                        children: [
                          AppointmentRow(name: 'Luna', time: '10:30', type: 'Revisión', icon: Icons.calendar_today),
                          Divider(color: Colors.white10),
                          AppointmentRow(name: 'Rocky', time: '11:15', type: 'Dieta', icon: Icons.local_shipping),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickAccessBtn(BuildContext context, String title, IconData icon, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 5),
        decoration: BoxDecoration(color: kCardBg, borderRadius: BorderRadius.circular(15), border: Border.all(color: kGold.withOpacity(0.5)), boxShadow: [BoxShadow(color: kGold.withOpacity(0.1), blurRadius: 10)]),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 30, color: kGold),
            const SizedBox(height: 10),
            Text(title, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 13)),
          ],
        ),
      ),
    );
  }

  Widget _buildHeroCard(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(30),
      decoration: BoxDecoration(gradient: LinearGradient(colors: [kGold.withOpacity(0.2), Colors.black]), borderRadius: BorderRadius.circular(20), border: Border.all(color: kGold)),
      child: Row(children: [Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Nuevo Escaneo Bio-Scan', style: TextStyle(color: kGold, fontSize: 24, fontWeight: FontWeight.bold)),
        const SizedBox(height: 20),
        ElevatedButton.icon(
          onPressed: () => _simularEscaneo(context), 
          icon: const Icon(Icons.play_arrow_rounded, color: Colors.black), 
          label: const Text('INICIAR ESCANEO'), 
          style: ElevatedButton.styleFrom(backgroundColor: kGold)
        )
      ]))]),
    );
  }
}

// PANTALLA 2: PERFIL DE MASCOTA
class AnalisisVetPage extends StatefulWidget {
  final int idUsuario;
  final String userName;

  const AnalisisVetPage({super.key, required this.idUsuario, required this.userName}); 

  @override
  State<AnalisisVetPage> createState() => _AnalisisVetPageState();
}

class _AnalisisVetPageState extends State<AnalisisVetPage> {
  String? _selectedSpecies; 
  final TextEditingController _nameController = TextEditingController(); 
  String _selectedBreed = 'Mestizo';
  int _birthYear = 2024;
  int _birthMonth = 1;
  double _weight = 15.0;
  String _actividad = 'media'; 
  bool _isSterilized = false;
  String _appetite = 'normal';
  String _stool = 'ideal';
  String _selectedPathology = 'Ninguna';
  final TextEditingController _allergyController = TextEditingController();
  bool _isLoading = false; 

  final List<String> _meses = ['Enero', 'Febrero', 'Marzo', 'Abril', 'Mayo', 'Junio', 'Julio', 'Agosto', 'Septiembre', 'Octubre', 'Noviembre', 'Diciembre'];

  final List<String> _patologiasOptions = [
    'Ninguna', 'Alergias/Intolerancias', 'Digestión sensible', 'Problemas de piel', 
    'Problemas articulares', 'Problemas dentales', 'Diabetes', 'Epilepsia', 
    'Hipotiroidismo', 'Síndrome de Cushing', 'Cristales (Estruvita)', 'Oxalato Cálcico'
  ];

  List<String> get _currentBreeds {
    if (_selectedSpecies == 'gato') {
      return ['Mestizo', 'Común Europeo', 'Siamés', 'Persa', 'Bengalí', 'Sphynx', 'Maine Coon'];
    } else if (_selectedSpecies == 'huron') {
      return ['Mestizo', 'Sable', 'Albino', 'Champagne', 'Blanco de ojos negros', 'Angora'];
    }
    return ['Mestizo', 'Labrador', 'Golden Retriever', 'Pastor Alemán', 'Bulldog', 'Chihuahua'];
  }

  String get _petImage {
    if (_selectedSpecies == 'gato') return "https://cdn-icons-png.flaticon.com/512/616/616430.png";
    if (_selectedSpecies == 'huron') return "https://cdn-icons-png.flaticon.com/512/334/334982.png"; 
    
    if (_weight < 12) return "https://cdn-icons-png.flaticon.com/512/194/194279.png";
    if (_weight < 28) return "https://cdn-icons-png.flaticon.com/512/616/616554.png";
    return "https://cdn-icons-png.flaticon.com/512/2829/2829818.png";
  }

  void _saveProfile() async {
    if (_selectedSpecies == null) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Error interno: Especie no seleccionada"), backgroundColor: Colors.red));
        return;
    }
    if (_nameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("El nombre de la mascota es obligatorio"), backgroundColor: Colors.red));
      return;
    }

    setState(() => _isLoading = true);

    Map<String, dynamic> petData = {
      "nombre": _nameController.text,
      "raza": _selectedBreed,
      "nacimiento_ano": _birthYear,
      "nacimiento_mes": _birthMonth,
      "peso_kg": _weight,
      "actividad": _actividad,
      "esterilizado": _isSterilized,
      "apetito": _appetite,
      "heces": _stool,
      "patologias": _selectedPathology,
      "alergias_detalle": _allergyController.text,
    };

    final result = await ApiService().savePetProfile(petData, _selectedSpecies!, widget.idUsuario);

    setState(() => _isLoading = false);

    if (result['status'] == 'success') {
      String msg = _selectedSpecies == 'gato' ? "Perfil de gato guardado" : _selectedSpecies == 'huron' ? "Perfil de hurón guardado" : "Perfil de perro guardado";
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg), backgroundColor: kGold));
      Navigator.pop(context); 
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(result['message'] ?? "Error desconocido"), backgroundColor: Colors.red));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.black,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: kGold),
          onPressed: () {
            if (_selectedSpecies != null) {
              setState(() => _selectedSpecies = null);
            } else {
              Navigator.pop(context);
            }
          }, 
        ),
        title: Text(_selectedSpecies == null ? "NUEVO PERFIL" : "PERFIL ${_selectedSpecies!.toUpperCase()}", style: const TextStyle(color: kGold, fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      drawer: BioScanDrawer(userId: widget.idUsuario, userName: widget.userName),
      body: _selectedSpecies == null ? _buildSpeciesSelection() : _buildPetForm(),
    );
  }

  Widget _buildSpeciesSelection() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text("¿QUÉ MASCOTA VAMOS A REGISTRAR?", textAlign: TextAlign.center, style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
            const SizedBox(height: 50),
            Row(
              children: [
                Expanded(child: _speciesCard("PERRO", "https://cdn-icons-png.flaticon.com/512/2829/2829818.png", "perro")),
                const SizedBox(width: 10),
                Expanded(child: _speciesCard("GATO", "https://cdn-icons-png.flaticon.com/512/616/616430.png", "gato")),
                const SizedBox(width: 10),
                Expanded(child: _speciesCard("HURÓN", "https://cdn-icons-png.flaticon.com/512/334/334982.png", "huron")), 
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _speciesCard(String label, String imageUrl, String species) {
    return InkWell(
      onTap: () => setState(() {
        _selectedSpecies = species;
        _selectedBreed = 'Mestizo'; 
        _weight = species == 'gato' ? 4.0 : (species == 'huron' ? 1.0 : 15.0); 
      }),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 25, horizontal: 10),
        decoration: BoxDecoration(color: kCardBg, borderRadius: BorderRadius.circular(20), border: Border.all(color: kGold.withOpacity(0.5))),
        child: Column(
          children: [
            Image.network(imageUrl, height: 45, color: kGold),
            const SizedBox(height: 15),
            Text(label, style: const TextStyle(color: kGold, fontWeight: FontWeight.bold, fontSize: 13)),
          ],
        ),
      ),
    );
  }

  Widget _buildPetForm() {
    double maxWeight = _selectedSpecies == 'gato' ? 15 : (_selectedSpecies == 'huron' ? 5 : 80);

    return SingleChildScrollView(
      child: Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 600), 
          padding: const EdgeInsets.all(30),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Center(child: AnimatedContainer(duration: const Duration(milliseconds: 400), height: 100, child: Image.network(_petImage, color: kGold))),
            const SizedBox(height: 30),
            
            TextField(
              controller: _nameController,
              style: const TextStyle(color: Colors.white),
              decoration: _decor(Icons.pets).copyWith(labelText: "Nombre del paciente", hintText: "Ej. Toby"),
            ),
            const SizedBox(height: 20),

            _label("Raza"),
            DropdownButtonFormField<String>(initialValue: _selectedBreed, dropdownColor: kCardBg, decoration: _decor(Icons.category), items: _currentBreeds.map((r) => DropdownMenuItem(value: r, child: Text(r))).toList(), onChanged: (v) => setState(() => _selectedBreed = v!)),
            const SizedBox(height: 20),
            
            _label("Fecha de nacimiento"),
            Row(children: [Expanded(child: _buildYearDropdown()), const SizedBox(width: 15), Expanded(child: _buildMonthDropdown())]),
            const SizedBox(height: 20),
            
            _label("Peso actual: ${_weight.toStringAsFixed(1)} kg"),
            Slider(
              value: _weight, 
              min: 0.5, 
              max: maxWeight, 
              activeColor: kGold, 
              onChanged: (v) => setState(() => _weight = v)
            ),
            const SizedBox(height: 10),
            
            _toggleCard("¿Está esterilizado/a?", _isSterilized, (v) => setState(() => _isSterilized = v)),
            const SizedBox(height: 20),

            _label("Nivel de actividad física"),
            DropdownButtonFormField<String>(initialValue: _actividad, dropdownColor: kCardBg, decoration: _decor(Icons.directions_run), items: ['alta', 'media', 'baja'].map((a) => DropdownMenuItem(value: a, child: Text(a))).toList(), onChanged: (v) => setState(() => _actividad = v!)),
            const SizedBox(height: 20),

            Row(children: [
              Expanded(child: _simpleDrop("Apetito", _appetite, ['comisqui', 'normal', 'gloton'], (v) => setState(() => _appetite = v!))),
              const SizedBox(width: 15),
              Expanded(child: _simpleDrop("Heces", _stool, ['estrenido', 'ideal', 'blanda', 'liquida'], (v) => setState(() => _stool = v!))),
            ]),
            const SizedBox(height: 25),
            
            _label("Patologías detectadas"),
            DropdownButtonFormField<String>(initialValue: _selectedPathology, dropdownColor: kCardBg, decoration: _decor(Icons.medical_services), items: _patologiasOptions.map((p) => DropdownMenuItem(value: p, child: Text(p, style: const TextStyle(fontSize: 13)))).toList(), onChanged: (v) => setState(() => _selectedPathology = v!)),
            
            if (_selectedPathology == 'Alergias/Intolerancias') ...[
              const SizedBox(height: 15),
              TextField(controller: _allergyController, style: const TextStyle(color: Colors.white), decoration: _decor(Icons.warning).copyWith(labelText: "Especificar alergia", hintText: "Ej: Pollo, Ácaros...")),
            ],
            
            const SizedBox(height: 40),
            
            SizedBox(
              width: double.infinity, height: 55,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _saveProfile,
                child: _isLoading ? const CircularProgressIndicator(color: Colors.black) : const Text("ACTUALIZAR PERFIL EN DB", style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            )
          ]),
        ),
      ),
    );
  }

  Widget _label(String t) => Padding(padding: const EdgeInsets.only(bottom: 8, left: 4), child: Text(t, style: const TextStyle(color: kGold, fontWeight: FontWeight.bold)));
  InputDecoration _decor(IconData i) => InputDecoration(prefixIcon: Icon(i, color: kGold), border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)));
  Widget _buildYearDropdown() => DropdownButtonFormField<int>(initialValue: _birthYear, dropdownColor: kCardBg, decoration: _decor(Icons.calendar_today).copyWith(labelText: "Año"), items: List.generate(20, (i) => 2026 - i).map((y) => DropdownMenuItem(value: y, child: Text(y.toString(), style: const TextStyle(fontSize: 14)))).toList(), onChanged: (v) => setState(() => _birthYear = v!));
  Widget _buildMonthDropdown() => DropdownButtonFormField<int>(initialValue: _birthMonth, dropdownColor: kCardBg, decoration: _decor(Icons.access_time).copyWith(labelText: "Mes"), items: List.generate(12, (i) => i + 1).map((m) => DropdownMenuItem(value: m, child: Text(_meses[m - 1], style: const TextStyle(fontSize: 14)))).toList(), onChanged: (v) => setState(() => _birthMonth = v!));
  Widget _toggleCard(String t, bool val, Function(bool) fn) => Container(padding: const EdgeInsets.symmetric(horizontal: 5), decoration: BoxDecoration(color: kCardBg, borderRadius: BorderRadius.circular(12)), child: SwitchListTile(title: Text(t, style: const TextStyle(color: Colors.white, fontSize: 14)), value: val, activeThumbColor: kGold, onChanged: fn));
  Widget _simpleDrop(String l, String v, List<String> opts, Function(String?) fn) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(l, style: const TextStyle(color: Colors.grey, fontSize: 11)), DropdownButtonFormField<String>(initialValue: v, dropdownColor: kCardBg, items: opts.map((o) => DropdownMenuItem(value: o, child: Text(o, style: const TextStyle(fontSize: 13)))).toList(), onChanged: fn)]);
}

// PANTALLA 3: CALCULADORA NUTRICIONAL
class FormularioPage extends StatefulWidget {
  final int userId;
  final String userName;
  const FormularioPage({super.key, required this.userId, required this.userName});

  @override
  State<FormularioPage> createState() => _FormularioPageState();
}

class _FormularioPageState extends State<FormularioPage> {
  double _peso = 32.5;
  int _actividad = 1;

  Map<String, dynamic> get _calc {
    double rer = 70 * pow(_peso, 0.75).toDouble();
    double kcal = rer * [1.2, 1.5, 1.8][_actividad];
    double gr = kcal / 3.5;
    return {'k': kcal.round(), 'g': gr.round(), 'p': (gr * 0.015).toStringAsFixed(2)};
  }

  @override
  Widget build(BuildContext context) {
    final res = _calc;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.black,
        leadingWidth: 100, 
        leading: Row(
          children: [
            IconButton(icon: const Icon(Icons.arrow_back, color: kGold), onPressed: () => Navigator.pop(context)),
            Builder(builder: (context) => IconButton(icon: const Icon(Icons.menu, color: kGold), onPressed: () => Scaffold.of(context).openDrawer())),
          ],
        ),
        title: const Text("BIO-SCAN", style: TextStyle(color: kGold, fontWeight: FontWeight.bold, letterSpacing: 1)),
        centerTitle: true,
      ),
      drawer: BioScanDrawer(userId: widget.userId, userName: widget.userName),
      body: SingleChildScrollView(
        child: Center(child: Container(
          constraints: const BoxConstraints(maxWidth: 600), 
          padding: const EdgeInsets.all(30),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween, 
              children: [
                const Text('Calculadora Nutricional', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: kGold)),
                MouseRegion(
                  cursor: SystemMouseCursors.click,
                  child: TextButton.icon(
                    onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (c) => AnalisisVetPage(idUsuario: widget.userId, userName: widget.userName))),
                    icon: const Icon(Icons.monitor_heart, color: Colors.white, size: 18),
                    label: const Text('VER PERFIL', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
                    style: TextButton.styleFrom(backgroundColor: Colors.white10, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20))),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(25),
              decoration: BoxDecoration(color: kCardBg, borderRadius: BorderRadius.circular(20)),
              child: Row(children: [
                Expanded(flex: 3, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text("Peso: ${_peso.toStringAsFixed(2)} kg", style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
                  Slider(value: _peso, min: 2, max: 60, activeColor: kGold, onChanged: (v) => setState(() => _peso = v)),
                  const SizedBox(height: 10),
                  Row(children: ["Sedentario", "Normal", "Activo"].asMap().entries.map((e) => _buildActBtn(e.value, e.key)).toList()),
                ])),
                const SizedBox(width: 20),
                Expanded(flex: 2, child: Container(
                  padding: const EdgeInsets.all(15), decoration: BoxDecoration(color: kGold, borderRadius: BorderRadius.circular(15)),
                  child: Column(children: [
                    Text("${res['g']}g", style: const TextStyle(color: Colors.black, fontSize: 32, fontWeight: FontWeight.bold)),
                    Text("${res['k']} kcal/día", style: const TextStyle(color: Colors.black87)),
                    const SizedBox(height: 10),
                    ElevatedButton(
                      onPressed: () => PdfGenerator.generarReporteNutricional(peso: _peso, actividad: ["Sedentario", "Normal", "Activo"][_actividad], kcal: res['k'], gramos: res['g'], coste: res['p'].toString()),
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.black, padding: EdgeInsets.zero),
                      child: const Text("PDF", style: TextStyle(color: Colors.white, fontSize: 12)),
                    )
                  ]),
                ))
              ]),
            ),
            const SizedBox(height: 40),
            _buildMenuCards(context),
          ]),
        )),
      ),
    );
  }

  Widget _buildActBtn(String label, int index) {
    bool s = _actividad == index;
    return Expanded(child: GestureDetector(
      onTap: () => setState(() => _actividad = index),
      child: Container(margin: const EdgeInsets.symmetric(horizontal: 2), padding: const EdgeInsets.symmetric(vertical: 8), decoration: BoxDecoration(color: s ? kGold : Colors.transparent, border: Border.all(color: s ? kGold : Colors.grey), borderRadius: BorderRadius.circular(8)), child: Center(child: Text(label, style: TextStyle(color: s ? Colors.black : Colors.grey, fontSize: 10)))),
    ));
  }

  Widget _buildMenuCards(BuildContext context) {
    return Column(children: [
      MenuOptionCard(title: 'Menús Diarios', subtitle: 'Mantenimiento', desc: 'Envío estándar.', icon: Icons.home_filled, isWide: false, onAction: () => Navigator.push(context, MaterialPageRoute(builder: (c) => CatalogPage(title: "Catálogo General", themeColor: kGold, products: catalogoDiario)))),
      const SizedBox(height: 20),
      MenuOptionCard(title: 'Nutrición Veterinario', subtitle: 'Prescripción', desc: 'Gastro, Renal.', icon: Icons.medical_services, isWide: false, isMedical: true, onAction: () => Navigator.push(context, MaterialPageRoute(builder: (c) => CatalogPage(title: "Prescripción Veterinaria", themeColor: Colors.redAccent, products: catalogoVet)))),
    ]);
  }
}

// PANTALLAS DE E-COMMERCE
class CatalogPage extends StatefulWidget {
  final String title;
  final Color themeColor;
  final List<Product> products;
  const CatalogPage({super.key, required this.title, required this.themeColor, required this.products});
  @override
  State<CatalogPage> createState() => _CatalogPageState();
}

class _CatalogPageState extends State<CatalogPage> {
  String _query = "";
  final ApiService _api = ApiService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.title, style: TextStyle(color: widget.themeColor))),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (c) => CartPage(cartItems: globalCart, themeColor: widget.themeColor))).then((_) => setState((){})), 
        backgroundColor: widget.themeColor, 
        label: Text("Cesta: ${globalCart.length}", style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold))
      ),
      body: Column(children: [
        Padding(padding: const EdgeInsets.all(20), child: TextField(onChanged: (v) => setState(() => _query = v), decoration: const InputDecoration(hintText: "Buscar...", prefixIcon: Icon(Icons.search)))),
        Expanded(
          child: FutureBuilder<List<Product>>(
            future: _api.getProductos(),
            builder: (context, snap) {
              if (snap.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator(color: kGold));
              
              List<Product> listadoFinal = [];
              if (snap.hasError || !snap.hasData || snap.data!.isEmpty) {
                listadoFinal = widget.products; 
              } else {
                listadoFinal = snap.data!;
              }
              
              final list = listadoFinal.where((p) => p.name.toLowerCase().contains(_query.toLowerCase())).toList();
              
              if (list.isEmpty) {
                return const Center(child: Text("No hay productos disponibles.", style: TextStyle(color: Colors.grey)));
              }
              
              return GridView.builder(
                padding: const EdgeInsets.all(20), 
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2, 
                  childAspectRatio: 0.75, 
                  crossAxisSpacing: 10, 
                  mainAxisSpacing: 10
                ), 
                itemCount: list.length, 
                itemBuilder: (c, i) => _ProductCard(
                  product: list[i],
                  themeColor: widget.themeColor,
                  onAdd: () => setState(() => globalCart.add(list[i]))
                )
              );
            }
          ),
        )
      ]),
    );
  }
}

class _ProductCard extends StatefulWidget {
  final Product product;
  final Color themeColor;
  final VoidCallback onAdd;

  const _ProductCard({required this.product, required this.themeColor, required this.onAdd});

  @override
  State<_ProductCard> createState() => _ProductCardState();
}

class _ProductCardState extends State<_ProductCard> {
  final TextEditingController _pctCtrl = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(color: kCardBg, borderRadius: BorderRadius.circular(15)),
      child: Column(
        children: [
          const SizedBox(height: 15),
          Expanded(child: Icon(widget.product.icon, size: 40, color: widget.themeColor)),
          const SizedBox(height: 5),
          Text(widget.product.name, style: const TextStyle(fontWeight: FontWeight.bold), textAlign: TextAlign.center),
          Text("${widget.product.price}€", style: const TextStyle(color: Colors.grey, fontSize: 12)),
          const SizedBox(height: 10),
          
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 35, 
                    child: TextField(
                      controller: _pctCtrl,
                      keyboardType: TextInputType.number, 
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.white, fontSize: 14),
                      decoration: InputDecoration(
                        hintText: "%",
                        hintStyle: const TextStyle(color: Colors.grey),
                        contentPadding: EdgeInsets.zero,
                        filled: true,
                        fillColor: Colors.black45, 
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8), 
                Container(
                  height: 35,
                  width: 35,
                  decoration: BoxDecoration(
                    color: widget.themeColor.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: IconButton(
                    padding: EdgeInsets.zero,
                    icon: Icon(Icons.add_shopping_cart, size: 18, color: widget.themeColor),
                    onPressed: () {
                      widget.onAdd();
                      
                      String pct = _pctCtrl.text.isNotEmpty ? _pctCtrl.text : "0";
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text("Añadido $pct% de ${widget.product.name}"), 
                          backgroundColor: widget.themeColor,
                          duration: const Duration(seconds: 1),
                        )
                      );
                      
                      _pctCtrl.clear(); 
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class CartPage extends StatefulWidget {
  final List<Product> cartItems;
  final Color themeColor;
  const CartPage({super.key, required this.cartItems, required this.themeColor});
  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  void _updateQuantity(Product product, bool increment) {
    setState(() {
      if (increment) {
        widget.cartItems.add(product);
      } else {
        widget.cartItems.remove(product); 
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    Map<String, int> quantities = {};
    Map<String, Product> uniqueProducts = {};

    for (var item in widget.cartItems) {
      if (!quantities.containsKey(item.name)) {
        quantities[item.name] = 0;
        uniqueProducts[item.name] = item;
      }
      quantities[item.name] = quantities[item.name]! + 1;
    }

    final uniqueList = uniqueProducts.values.toList();
    double total = widget.cartItems.fold(0, (sum, item) => sum + item.price);

    return Scaffold(
      appBar: AppBar(title: const Text("Mi Cesta")),
      body: widget.cartItems.isEmpty 
        ? const Center(child: Text("Cesta vacía", style: TextStyle(color: Colors.grey))) 
        : Column(
            children: [
              Expanded(
                child: ListView.builder(
                  itemCount: uniqueList.length,
                  itemBuilder: (context, index) {
                    final product = uniqueList[index];
                    final qty = quantities[product.name] ?? 0;
                    final subtotal = product.price * qty;

                    return Card(
                      color: kCardBg,
                      margin: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      child: Padding(
                        padding: const EdgeInsets.all(12.0),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(color: Colors.black, borderRadius: BorderRadius.circular(10)),
                              child: Icon(product.icon, color: widget.themeColor, size: 30),
                            ),
                            const SizedBox(width: 15),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(product.name, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 16)),
                                  Text("${product.price} € / ud", style: const TextStyle(color: Colors.grey, fontSize: 12)),
                                  const SizedBox(height: 5),
                                  Text("Subtotal: ${subtotal.toStringAsFixed(2)} €", style: TextStyle(color: widget.themeColor, fontWeight: FontWeight.bold, fontSize: 13)),
                                ],
                              ),
                            ),
                            Row(
                              children: [
                                _qtyButton(Icons.remove, () => _updateQuantity(product, false)),
                                Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 8),
                                  child: Text("$qty", style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                                ),
                                _qtyButton(Icons.add, () => _updateQuantity(product, true)),
                              ],
                            ),
                            const SizedBox(width: 10),
                            IconButton(
                              icon: const Icon(Icons.delete_outline, color: Colors.red),
                              onPressed: () {
                                setState(() => widget.cartItems.removeWhere((p) => p.name == product.name));
                              },
                            )
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              Container(
                padding: const EdgeInsets.all(30),
                decoration: BoxDecoration(color: kCardBg, borderRadius: const BorderRadius.vertical(top: Radius.circular(30)), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.5), blurRadius: 20)]),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween, 
                      children: [
                        const Text("Total:", style: TextStyle(fontSize: 18, color: Colors.white)), 
                        Text("${total.toStringAsFixed(2)} €", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: widget.themeColor))
                      ]
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity, 
                      height: 55, 
                      child: ElevatedButton(
                        onPressed: () {
                          if (widget.cartItems.isEmpty) return;
                          Navigator.push(context, MaterialPageRoute(builder: (c) => PaymentPage(totalAmount: total)));
                        }, 
                        style: ElevatedButton.styleFrom(backgroundColor: widget.themeColor, foregroundColor: Colors.black), 
                        child: const Text("PAGAR AHORA")
                      )
                    )
                  ]
                )
              )
            ],
          ),
    );
  }

  Widget _qtyButton(IconData icon, VoidCallback onTap) {
    return Container(
      width: 32, height: 32,
      decoration: BoxDecoration(color: widget.themeColor.withOpacity(0.2), borderRadius: BorderRadius.circular(8), border: Border.all(color: widget.themeColor)),
      child: IconButton(padding: EdgeInsets.zero, icon: Icon(icon, size: 18, color: widget.themeColor), onPressed: onTap),
    );
  }
}

class PaymentPage extends StatefulWidget {
  final double totalAmount;
  const PaymentPage({super.key, required this.totalAmount});
  @override
  State<PaymentPage> createState() => _PaymentPageState();
}

class _PaymentPageState extends State<PaymentPage> {
  bool _isLoading = false;

  void _processPayment() {
    setState(() => _isLoading = true);
    Future.delayed(const Duration(seconds: 2), () {
      setState(() => _isLoading = false);
      globalCart.clear(); 
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => AlertDialog(
          backgroundColor: kCardBg,
          icon: const Icon(Icons.check_circle, color: kGold, size: 60),
          title: const Text("¡Pago Exitoso!", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          actions: [
            TextButton(onPressed: () => Navigator.popUntil(context, (route) => route.isFirst), child: const Text("VOLVER AL INICIO", style: TextStyle(color: kGold, fontWeight: FontWeight.bold)))
          ],
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Pasarela de Pago")),
      body: Center(
        child: Container(
          padding: const EdgeInsets.all(30),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Icon(Icons.credit_card, size: 80, color: kGold),
            const SizedBox(height: 20),
            Text("Total a pagar: ${widget.totalAmount.toStringAsFixed(2)} €", style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white)),
            const SizedBox(height: 40),
            SizedBox(width: double.infinity, height: 55, child: ElevatedButton(onPressed: _isLoading ? null : _processPayment, child: _isLoading ? const CircularProgressIndicator(color: Colors.black) : const Text("CONFIRMAR PAGO")))
          ]),
        ),
      ),
    );
  }
}

// --- PANTALLA DE CONFIGURACIÓN CON CAMBIO DE CONTRASEÑA REAL ---
class SettingsPage extends StatefulWidget {
  final int userId; 
  const SettingsPage({super.key, required this.userId});
  
  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  bool _notificaciones = true;
  bool _biometria = true;
  bool _modoOscuro = true;
  bool _isLoadingPass = false;

  final TextEditingController _nomCtrl = TextEditingController();
  final TextEditingController _emailCtrl = TextEditingController();
  final TextEditingController _currentPassCtrl = TextEditingController();
  final TextEditingController _newPassCtrl = TextEditingController();

  void _cambiarPassword() async {
    if (_currentPassCtrl.text.isEmpty || _newPassCtrl.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Rellena ambos campos"), backgroundColor: Colors.orange));
      return;
    }

    setState(() => _isLoadingPass = true);
    final result = await ApiService().changePassword(widget.userId, _currentPassCtrl.text, _newPassCtrl.text);
    setState(() => _isLoadingPass = false);

    if (result['status'] == 'success') {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("¡Contraseña actualizada con éxito!"), backgroundColor: kGold));
      _currentPassCtrl.clear();
      _newPassCtrl.clear();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(result['message']), backgroundColor: Colors.red));
    }
  }

  void _mostrarTerminos() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: kCardBg,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        title: const Text("Términos y Condiciones", style: TextStyle(color: kGold, fontWeight: FontWeight.bold)),
        content: const SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("1. Uso de la Aplicación\nEl uso de Bio-Scan implica la aceptación total...", style: TextStyle(color: Colors.white)),
              SizedBox(height: 15),
              Text("2. Privacidad de Datos\nTodos los datos médicos recopilados están encriptados...", style: TextStyle(color: Colors.grey)),
            ],
          ),
        ),
        actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("CERRAR", style: TextStyle(color: kGold, fontWeight: FontWeight.bold)))],
      ),
    );
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Configuración")),
      body: SingleChildScrollView(
        child: Center(
          child: Container(
            constraints: const BoxConstraints(maxWidth: 600), 
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("Cuenta", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: kGold)),
                const SizedBox(height: 10),
                
                Card(
                  color: kCardBg, elevation: 0, margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading: const Icon(Icons.person_add, color: kGold),
                    title: const Text("Crear Nuevo Usuario", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
                    subtitle: const Text("Registrar en base de datos", style: TextStyle(color: Colors.grey)),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (c) => const RegisterPage())),
                  ),
                ),

                _buildExpandableSetting(Icons.person, "Editar Perfil", "Modificar datos personales", children: [
                  _buildInput("Nombre", _nomCtrl), 
                  const SizedBox(height: 15),
                  _buildInput("Email", _emailCtrl), 
                  const SizedBox(height: 20), 
                  SizedBox(width: double.infinity, height: 45, child: ElevatedButton(onPressed: (){}, style: ElevatedButton.styleFrom(backgroundColor: kGold, foregroundColor: Colors.black), child: const Text("GUARDAR CAMBIOS")))
                ]),
                
                _buildExpandableSetting(Icons.lock, "Cambiar Contraseña", "Actualizar seguridad", children: [
                  _buildInput("Contraseña Actual", _currentPassCtrl, isPassword: true), 
                  const SizedBox(height: 15),
                  _buildInput("Nueva Contraseña", _newPassCtrl, isPassword: true), 
                  const SizedBox(height: 20), 
                  SizedBox(
                    width: double.infinity, height: 45, 
                    child: ElevatedButton(
                      onPressed: _isLoadingPass ? null : _cambiarPassword, 
                      style: ElevatedButton.styleFrom(backgroundColor: kGold, foregroundColor: Colors.black), 
                      child: _isLoadingPass ? const CircularProgressIndicator(color: Colors.black) : const Text("ACTUALIZAR")
                    )
                  )
                ]),

                const SizedBox(height: 30),
                const Text("Preferencias", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: kGold)),
                const SizedBox(height: 10),
                SwitchListTile(title: const Text("Notificaciones Push", style: TextStyle(color: Colors.white)), subtitle: const Text("Alertas de citas", style: TextStyle(color: Colors.grey)), value: _notificaciones, activeThumbColor: kGold, onChanged: (v) => setState(() => _notificaciones = v), secondary: const Icon(Icons.notifications_active, color: Colors.grey)),
                SwitchListTile(title: const Text("Modo Oscuro", style: TextStyle(color: Colors.white)), subtitle: Text(_modoOscuro ? "Activado" : "Desactivado", style: const TextStyle(color: Colors.grey)), value: _modoOscuro, activeThumbColor: kGold, onChanged: (val) => setState(() => _modoOscuro = val), secondary: const Icon(Icons.dark_mode, color: Colors.grey)),
                SwitchListTile(title: const Text("Face ID / Touch ID", style: TextStyle(color: Colors.white)), value: _biometria, activeThumbColor: kGold, onChanged: (v) => setState(() => _biometria = v), secondary: const Icon(Icons.fingerprint, color: Colors.grey)),
                const SizedBox(height: 30),
                const Text("Información", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: kGold)),
                const SizedBox(height: 10),
                _buildSettingTile(Icons.info_outline, "Versión de la App", "v2.0 Gold Edition", showArrow: false),
                _buildSettingTile(Icons.description, "Términos y Condiciones", "", onTap: _mostrarTerminos),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInput(String label, TextEditingController ctrl, {bool isPassword = false}) {
    return TextField(
      controller: ctrl,
      obscureText: isPassword,
      style: const TextStyle(color: Colors.white), 
      decoration: InputDecoration(
        labelText: label, 
        labelStyle: const TextStyle(color: Colors.grey), 
        enabledBorder: const OutlineInputBorder(borderSide: BorderSide(color: Colors.grey)), 
        focusedBorder: const OutlineInputBorder(borderSide: BorderSide(color: kGold)), 
        filled: true, fillColor: Colors.white10
      )
    );
  }

  Widget _buildExpandableSetting(IconData icon, String title, String subtitle, {required List<Widget> children}) {
    return Card(color: kCardBg, elevation: 0, margin: const EdgeInsets.only(bottom: 8), clipBehavior: Clip.antiAlias, child: ExpansionTile(iconColor: kGold, collapsedIconColor: Colors.grey, leading: Icon(icon, color: Colors.grey[500]), title: Text(title, style: const TextStyle(fontWeight: FontWeight.w500, color: Colors.white)), subtitle: Text(subtitle, style: const TextStyle(color: Colors.grey)), childrenPadding: const EdgeInsets.all(20), children: children));
  }

  Widget _buildSettingTile(IconData icon, String title, String subtitle, {bool showArrow = true, VoidCallback? onTap}) {
    return Card(color: kCardBg, elevation: 0, margin: const EdgeInsets.only(bottom: 8), clipBehavior: Clip.antiAlias, child: ListTile(onTap: onTap, leading: Icon(icon, color: Colors.grey[500]), title: Text(title, style: const TextStyle(fontWeight: FontWeight.w500, color: Colors.white)), subtitle: subtitle.isNotEmpty ? Text(subtitle, style: const TextStyle(color: Colors.grey)) : null, trailing: showArrow ? const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey) : null));
  }
}

class SupportPage extends StatelessWidget {
  const SupportPage({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Soporte Técnico")),
      body: SingleChildScrollView(
        child: Center(
          child: Container(
            constraints: const BoxConstraints(maxWidth: 600),
            padding: const EdgeInsets.all(25),
            child: Column(children: [
              Center(child: Icon(Icons.support_agent, size: 80, color: kGold.withOpacity(0.5))),
              const SizedBox(height: 20),
              const Text("¿Cómo podemos ayudarte?", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: kGold)),
              const SizedBox(height: 30),
              Row(children: [Expanded(child: _buildContactCard(Icons.phone, "Llamar", "+34 900 123 456")), const SizedBox(width: 15), Expanded(child: _buildContactCard(Icons.email, "Email", "nutricione@gmail.com"))]),
              const SizedBox(height: 30),
              Container(
                padding: const EdgeInsets.all(20), decoration: BoxDecoration(color: kCardBg, borderRadius: BorderRadius.circular(15)),
                child: Column(children: [
                  const TextField(style: TextStyle(color: Colors.white), decoration: InputDecoration(labelText: "Asunto", prefixIcon: Icon(Icons.title, color: Colors.grey))),
                  const SizedBox(height: 15),
                  const TextField(style: TextStyle(color: Colors.white), maxLines: 5, decoration: InputDecoration(labelText: "Describe tu problema...", alignLabelWithHint: true)),
                  const SizedBox(height: 20),
                  SizedBox(width: double.infinity, height: 50, child: ElevatedButton.icon(onPressed: () {Navigator.pop(context); ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Ticket enviado"), backgroundColor: kGold));}, icon: const Icon(Icons.send, color: Colors.black), label: const Text("ENVIAR TICKET"), style: ElevatedButton.styleFrom(backgroundColor: kGold)))
                ]),
              )
            ]),
          ),
        ),
      ),
    );
  }

  Widget _buildContactCard(IconData icon, String title, String sub) {
    return Container(
      padding: const EdgeInsets.all(15), decoration: BoxDecoration(color: kCardBg, borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.grey.shade800)),
      child: Column(children: [Icon(icon, color: kGold, size: 30), const SizedBox(height: 10), Text(title, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white)), Text(sub, style: const TextStyle(fontSize: 12, color: Colors.grey))]),
    );
  }
}

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});
  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();
  
  final TextEditingController _nomCtrl = TextEditingController();
  final TextEditingController _ape1Ctrl = TextEditingController();
  final TextEditingController _ape2Ctrl = TextEditingController();
  final TextEditingController _emailCtrl = TextEditingController();
  final TextEditingController _passCtrl = TextEditingController();
  final TextEditingController _dniCtrl = TextEditingController(); 
  
  bool _isLoading = false; 

  void _register() async {
    if (!_formKey.currentState!.validate()) return;
    
    setState(() => _isLoading = true);
    final api = ApiService();
    
    final result = await api.registerUser(
      _nomCtrl.text, 
      _emailCtrl.text, 
      _passCtrl.text, 
      _dniCtrl.text,
      apellido1: _ape1Ctrl.text,
      apellido2: _ape2Ctrl.text,
    );

    setState(() => _isLoading = false);

    if (!mounted) return;

    if (result['status'] == 'success') {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Usuario creado con éxito"), backgroundColor: kGold));
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(result['message'] ?? "Error de servidor"), backgroundColor: Colors.red));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Nuevo Usuario")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(25),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              const Icon(Icons.verified_user, size: 80, color: kGold),
              const SizedBox(height: 20),
              
              _input("Nombre", _nomCtrl, Icons.person),
              const SizedBox(height: 15),
              _input("Primer Apellido", _ape1Ctrl, Icons.person_outline),
              const SizedBox(height: 15),
              _input("Segundo Apellido", _ape2Ctrl, Icons.person_outline),
              const SizedBox(height: 15),
              _input("DNI / Nº Colegiado", _dniCtrl, Icons.badge),
              const SizedBox(height: 15),
              _input("Email", _emailCtrl, Icons.email),
              const SizedBox(height: 15),
              _input("Contraseña", _passCtrl, Icons.lock, isPass: true),
              
              const SizedBox(height: 30),
              SizedBox(
                width: double.infinity, 
                height: 50, 
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _register, 
                  style: ElevatedButton.styleFrom(backgroundColor: kGold, foregroundColor: Colors.black), 
                  child: _isLoading 
                    ? const CircularProgressIndicator(color: Colors.black) 
                    : const Text("REGISTRAR", style: TextStyle(fontWeight: FontWeight.bold))
                )
              )
            ],
          ),
        ),
      ),
    );
  }

  Widget _input(String label, TextEditingController ctrl, IconData icon, {bool isPass = false}) {
    return TextFormField(
      controller: ctrl,
      obscureText: isPass,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: kGold),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        filled: true,
        fillColor: kCardBg
      ),
      validator: (v) => v!.isEmpty ? "Campo requerido" : null
    );
  }
}

// PANTALLA: MIS PACIENTES
class MisPacientesPage extends StatefulWidget {
  final int idUsuario;
  const MisPacientesPage({super.key, required this.idUsuario});

  @override
  State<MisPacientesPage> createState() => _MisPacientesPageState();
}

class _MisPacientesPageState extends State<MisPacientesPage> {
  final ApiService _api = ApiService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Mis Pacientes", style: TextStyle(color: kGold)),
        backgroundColor: Colors.black,
        iconTheme: const IconThemeData(color: kGold),
      ),
      body: FutureBuilder<List<dynamic>>(
        future: _api.getPerrosPorUsuario(widget.idUsuario),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator(color: kGold));
          if (snapshot.hasError) return Center(child: Text("Error: ${snapshot.error}", style: const TextStyle(color: Colors.white)));

          final pacientes = snapshot.data ?? [];
          if (pacientes.isEmpty) return const Center(child: Text("Aún no tienes mascotas registradas.", style: TextStyle(color: Colors.grey, fontSize: 18)));

          return ListView.builder(
            padding: const EdgeInsets.all(20),
            itemCount: pacientes.length,
            itemBuilder: (context, index) {
              final paciente = pacientes[index];
              
              String patologia = paciente['patologias'].toString().replaceAll('{', '').replaceAll('}', '').replaceAll('"', '');
              
              bool esGato = paciente['especie'] == 'gato';
              bool esHuron = paciente['especie'] == 'huron';
              
              String avatarImg = esGato 
                  ? "https://cdn-icons-png.flaticon.com/512/616/616430.png" 
                  : esHuron 
                      ? "https://cdn-icons-png.flaticon.com/512/334/334982.png"
                      : "https://cdn-icons-png.flaticon.com/512/2829/2829818.png";
                  
              Color colorTexto = esGato ? Colors.white70 : (esHuron ? Colors.orange[300]! : kGold);
              Color colorFondo = esGato ? Colors.white.withOpacity(0.1) : (esHuron ? Colors.orange[300]!.withOpacity(0.1) : kGold.withOpacity(0.1));
              Color colorBorde = esGato ? Colors.white.withOpacity(0.3) : (esHuron ? Colors.orange[300]!.withOpacity(0.3) : kGold.withOpacity(0.3));

              return Card(
                color: kCardBg,
                margin: const EdgeInsets.only(bottom: 15),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                child: ListTile(
                  contentPadding: const EdgeInsets.all(15),
                  
                  leading: Container(
                    width: 50, height: 50,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: colorFondo, 
                      borderRadius: BorderRadius.circular(12), 
                      border: Border.all(color: colorBorde)
                    ),
                    child: Image.network(avatarImg, color: colorTexto),
                  ),
                  
                  title: Row(
                    children: [
                      Expanded(
                        child: Text(
                          paciente['nombre'], 
                          style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold), 
                          overflow: TextOverflow.ellipsis
                        )
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(color: colorFondo, borderRadius: BorderRadius.circular(8)),
                        child: Text(
                          esGato ? "GATO" : (esHuron ? "HURÓN" : "PERRO"), 
                          style: TextStyle(color: colorTexto, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1)
                        ),
                      )
                    ],
                  ),
                  
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 8),
                      Text("Raza: ${paciente['raza']} | Peso: ${paciente['peso_kg']} kg", style: const TextStyle(color: Colors.grey, fontSize: 13)),
                      const SizedBox(height: 5),
                      Text("Patología: $patologia", style: const TextStyle(color: Colors.redAccent, fontSize: 12)),
                    ],
                  ),
                  trailing: const Icon(Icons.arrow_forward_ios, color: Colors.grey, size: 16),
                  
                  onTap: () {
                    Navigator.push(
                      context, 
                      MaterialPageRoute(
                        builder: (c) => DietaBarfBuilderPage(
                          idAnimal: paciente['id'], 
                          nombreAnimal: paciente['nombre']
                        )
                      )
                    );
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});
  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController _emailCtrl = TextEditingController();
  final TextEditingController _passCtrl = TextEditingController();
  bool _isLoading = false;

  void _handleLogin() async {
    final emailLimpio = _emailCtrl.text.trim();

    if (emailLimpio.isEmpty || _passCtrl.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Rellena todos los campos"), backgroundColor: Colors.orange));
      return;
    }

    setState(() => _isLoading = true);
    final result = await ApiService().login(emailLimpio, _passCtrl.text);
    setState(() => _isLoading = false);

    if (result['status'] == 'success') {
      Navigator.pushReplacement(
        context, 
        MaterialPageRoute(builder: (c) => HomePage(userId: result['id_user'], userName: result['nombre']))
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(result['message']), backgroundColor: Colors.red));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(30),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.pets, size: 80, color: kGold),
              const Text("BIO-SCAN", style: TextStyle(color: kGold, fontSize: 24, fontWeight: FontWeight.bold)),
              const SizedBox(height: 30),
              TextField(controller: _emailCtrl, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(labelText: "Email", prefixIcon: Icon(Icons.email, color: kGold))),
              const SizedBox(height: 15),
              TextField(controller: _passCtrl, obscureText: true, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(labelText: "Contraseña", prefixIcon: Icon(Icons.lock, color: kGold))),
              const SizedBox(height: 30),
              SizedBox(
                width: double.infinity, height: 50,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _handleLogin,
                  child: _isLoading ? const CircularProgressIndicator(color: Colors.black) : const Text("INICIAR SESIÓN"),
                ),
              ),
              const SizedBox(height: 15),
              TextButton(
                onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (c) => const RecoverPasswordPage())),
                child: const Text("¿Has olvidado tu contraseña?", style: TextStyle(color: kGold, fontWeight: FontWeight.bold)),
              ),
              TextButton(
                onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (c) => const RegisterPage())),
                child: const Text("¿No tienes cuenta? Regístrate aquí", style: TextStyle(color: Colors.grey)),
              )
            ],
          ),
        ),
      ),
    );
  }
}

// --- CONSTRUCTOR BARF CON PARSER CORREGIDO ---
class IngredienteBarf {
  final String nombre;
  final double proteina, grasa, fibra, calcio, fosforo;
  double gramos; 

  IngredienteBarf({
    required this.nombre, required this.proteina, required this.grasa, 
    required this.fibra, required this.calcio, required this.fosforo,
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
  final ApiService _api = ApiService();
  bool _isSaving = false;
  bool _isLoadingDb = true; 

  List<IngredienteBarf> _selectedItems = [];
  List<IngredienteBarf> _dbIngredientes = []; 
  List<IngredienteBarf> _searchResults = [];

  @override
  void initState() {
    super.initState();
    _cargarBaseDeDatos(); 
  }

  void _cargarBaseDeDatos() async {
    final ingredientesBD = await _api.getIngredientesBarf();
    final dietaGuardada = await _api.getDietaAnimal(widget.idAnimal);
    
    if (mounted) {
      setState(() {
        _dbIngredientes = ingredientesBD.map((e) => IngredienteBarf.fromJson(e)).toList();
        _selectedItems = []; 
        
        for (var itemGuardado in dietaGuardada) {
          String nombreGuardadoLimpio = itemGuardado['ingrediente'].toString().trim().toLowerCase();

          final ingCatalogo = _dbIngredientes.firstWhere(
            (ing) => ing.nombre.trim().toLowerCase() == nombreGuardadoLimpio,
            orElse: () => IngredienteBarf(nombre: itemGuardado['ingrediente'], proteina: 0.0, grasa: 0.0, fibra: 0.0, calcio: 0.0, fosforo: 0.0),
          );
          
          _selectedItems.add(
            IngredienteBarf(
              nombre: ingCatalogo.nombre, 
              proteina: ingCatalogo.proteina,
              grasa: ingCatalogo.grasa,
              fibra: ingCatalogo.fibra,
              calcio: ingCatalogo.calcio,
              fosforo: ingCatalogo.fosforo,
              gramos: double.tryParse(itemGuardado['gramos'].toString()) ?? 0.0,
            )
          );
        }
        
        _isLoadingDb = false; 
      });
    }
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
    if (!_selectedItems.any((e) => e.nombre == item.nombre)) {
      setState(() {
        _selectedItems.add(
          IngredienteBarf(
            nombre: item.nombre, proteina: item.proteina, grasa: item.grasa, 
            fibra: item.fibra, calcio: item.calcio, fosforo: item.fosforo, gramos: 100.0
          )
        );
      });
    }
    _searchController.clear();
    _search('');
  }

  double get _totalGramos => _selectedItems.fold(0, (sum, item) => sum + item.gramos);
  double get _totalProteina => _selectedItems.fold(0, (sum, item) => sum + (item.proteina * item.gramos / 100));
  double get _totalGrasa => _selectedItems.fold(0, (sum, item) => sum + (item.grasa * item.gramos / 100));
  double get _totalFibra => _selectedItems.fold(0, (sum, item) => sum + (item.fibra * item.gramos / 100));
  double get _totalCalcio => _selectedItems.fold(0, (sum, item) => sum + (item.calcio * item.gramos / 100));
  double get _totalFosforo => _selectedItems.fold(0, (sum, item) => sum + (item.fosforo * item.gramos / 100));

  void _saveDieta() async {
    if (_selectedItems.isEmpty) return;
    setState(() => _isSaving = true);

    List<Map<String, dynamic>> itemsParaPhp = _selectedItems.map((e) => {
      "ingrediente": e.nombre,
      "gramos": e.gramos
    }).toList();

    final result = await _api.saveDietaBarf(widget.idAnimal, itemsParaPhp);
    
    setState(() => _isSaving = false);

    if (result['status'] == 'success') {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Dieta BARF guardada con éxito"), backgroundColor: kGold));
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(result['message']), backgroundColor: Colors.red));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Constructor BARF - ${widget.nombreAnimal}")),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(20),
            child: TextField(
              controller: _searchController,
              onChanged: _search,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(hintText: "Buscar alimento...", prefixIcon: Icon(Icons.search, color: kGold)),
            ),
          ),
          
          if (_isLoadingDb) 
            const Padding(
              padding: EdgeInsets.all(20.0),
              child: Center(child: CircularProgressIndicator(color: kGold)),
            ),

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
          Expanded(
            child: _selectedItems.isEmpty
                ? const Center(child: Text("Busca y añade alimentos para empezar", style: TextStyle(color: Colors.grey)))
                : ListView.builder(
                    padding: const EdgeInsets.all(15),
                    itemCount: _selectedItems.length,
                    itemBuilder: (ctx, i) {
                      final item = _selectedItems[i];
                      return Card(
                        color: kCardBg,
                        margin: const EdgeInsets.only(bottom: 10),
                        child: Padding(
                          padding: const EdgeInsets.all(15),
                          child: Row(
                            children: [
                              Expanded(flex: 2, child: Text(item.nombre, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white))),
                              Expanded(
                                flex: 1,
                                child: TextFormField(
                                  initialValue: item.gramos.toStringAsFixed(0),
                                  keyboardType: TextInputType.number,
                                  style: const TextStyle(color: kGold, fontWeight: FontWeight.bold),
                                  decoration: const InputDecoration(suffixText: "g", suffixStyle: TextStyle(color: Colors.grey)),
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
          Container(
            padding: const EdgeInsets.all(25),
            decoration: BoxDecoration(color: Colors.black, borderRadius: const BorderRadius.vertical(top: Radius.circular(30)), boxShadow: [BoxShadow(color: kGold.withOpacity(0.1), blurRadius: 20)]),
            child: Column(
              children: [
                const Text("Análisis Nutricional (Estimado)", style: TextStyle(color: kGold, fontWeight: FontWeight.bold)),
                const SizedBox(height: 15),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _macroInfo("Ración", "${_totalGramos.toStringAsFixed(0)}g"),
                    _macroInfo("Proteína", "${_totalProteina.toStringAsFixed(1)}g"),
                    _macroInfo("Grasa", "${_totalGrasa.toStringAsFixed(1)}g"),
                    _macroInfo("Fibra", "${_totalFibra.toStringAsFixed(1)}g"),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _macroInfo("Calcio", "${_totalCalcio.toStringAsFixed(0)}mg", isMineral: true),
                    _macroInfo("Fósforo", "${_totalFosforo.toStringAsFixed(0)}mg", isMineral: true),
                  ],
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity, height: 50,
                  child: ElevatedButton.icon(
                    onPressed: _selectedItems.isEmpty || _isSaving ? null : _saveDieta,
                    icon: _isSaving ? const CircularProgressIndicator(color: Colors.black) : const Icon(Icons.save),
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

  Widget _macroInfo(String label, String val, {bool isMineral = false}) {
    return Column(
      children: [
        Text(val, style: TextStyle(color: isMineral ? Colors.blueAccent : Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 10)),
      ],
    );
  }
}

class RecoverPasswordPage extends StatefulWidget {
  const RecoverPasswordPage({super.key});
  @override
  State<RecoverPasswordPage> createState() => _RecoverPasswordPageState();
}

class _RecoverPasswordPageState extends State<RecoverPasswordPage> {
  final TextEditingController _emailCtrl = TextEditingController();
  bool _isLoading = false;

  void _handleRecovery() async {
    if (_emailCtrl.text.isEmpty) return;
    setState(() => _isLoading = true);
    final result = await ApiService().recoverPassword(_emailCtrl.text);
    setState(() => _isLoading = false);

    print("Respuesta del servidor PHP: $result");

    if (result['status'] == 'success') {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(result['message'] ?? "Contraseña recuperada"), 
        backgroundColor: kGold,
        duration: const Duration(seconds: 10), 
      ));
      Navigator.pop(context); 
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(result['message']), backgroundColor: Colors.red));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Recuperar Contraseña")),
      body: Padding(
        padding: const EdgeInsets.all(30),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.lock_reset, size: 80, color: kGold),
            const SizedBox(height: 20),
            const Text(
              "Introduce tu email de registro. Te generaremos una contraseña temporal y te la enviaremos por correo electrónico.", 
              textAlign: TextAlign.center, 
              style: TextStyle(color: Colors.white, fontSize: 14)
            ),
            const SizedBox(height: 30),
            TextField(controller: _emailCtrl, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(labelText: "Email", prefixIcon: Icon(Icons.email, color: kGold))),
            const SizedBox(height: 30),
            SizedBox(
              width: double.infinity, height: 50,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _handleRecovery,
                child: _isLoading ? const CircularProgressIndicator(color: Colors.black) : const Text("ENVIAR CONTRASEÑA"),
              ),
            )
          ],
        ),
      ),
    );
  }
}