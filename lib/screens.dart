import 'package:flutter/material.dart';
import 'package:flutter_application_1/data.dart';
import 'package:flutter_application_1/widgets.dart';
import 'dart:math';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter_application_1/api_service.dart';
import 'package:flutter_application_1/pdf_generator.dart';

// --- PANTALLA 1: ---
// Pantalla principal que sirve como panel de control para el veterinario.
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  // Simulación visual de un escaneo biométrico.
  // Muestra un diálogo de carga y luego redirige al perfil de la mascota.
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

    // Retraso artificial de 3 segundos para simular procesamiento
    Future.delayed(const Duration(seconds: 3), () {
      Navigator.pop(context); // Cierra el diálogo
      Navigator.push(context, MaterialPageRoute(builder: (c) => const AnalisisVetPage()));
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("¡Escaneo completado con éxito!"), backgroundColor: Color(0xFFD4AF37))
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.black,
        iconTheme: const IconThemeData(color: kGold),
        title: const Text("BIO-SCAN", style: TextStyle(color: kGold, fontWeight: FontWeight.bold, letterSpacing: 1)),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.search, color: kGold),
            onPressed: () {
              // Llama al buscador personalizado
              showSearch(context: context, delegate: BioScanSearchDelegate());
            },
          ),
          const SizedBox(width: 10),
        ],
      ),
      drawer: const BioScanDrawer(), // Menú lateral definido en widgets.dart
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(30.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start, 
          children: [
            Center(
              child: Container(
                constraints: const BoxConstraints(maxWidth: 600),
                width: double.infinity,
                child: const Text('Hola, Doctor/a 👋', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: kGold)),
              ),
            ),
            const SizedBox(height: 30),
            // Fila de tarjetas con estadísticas rápidas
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
            // Sección de Accesos Rápidos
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
                        Expanded(child: _buildQuickAccessBtn(context, "Perfil Mascota", Icons.monitor_heart, () => Navigator.push(context, MaterialPageRoute(builder: (c) => const AnalisisVetPage())))),
                        const SizedBox(width: 15),
                        Expanded(child: _buildQuickAccessBtn(context, "Calculadora", Icons.calculate, () => Navigator.push(context, MaterialPageRoute(builder: (c) => const FormularioPage())))),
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
            // Lista de próximas citas del día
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

  // Construye un botón estilizado para el acceso rápido.
  Widget _buildQuickAccessBtn(BuildContext context, String title, IconData icon, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 25, horizontal: 10),
        decoration: BoxDecoration(color: kCardBg, borderRadius: BorderRadius.circular(15), border: Border.all(color: kGold.withOpacity(0.5)), boxShadow: [BoxShadow(color: kGold.withOpacity(0.1), blurRadius: 10)]),
        child: Column(
          children: [
            Icon(icon, size: 40, color: kGold),
            const SizedBox(height: 10),
            Text(title, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 16)),
          ],
        ),
      ),
    );
  }

  // Tarjeta destacada para iniciar el escaneo Bio-Scan.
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

// --- PANTALLA 2: PERFIL DE MASCOTA ---
// Maneja la creación y edición del perfil de una mascota.
// Incluye lógica condicional según si es perro o gato.
class AnalisisVetPage extends StatefulWidget {
  const AnalisisVetPage({super.key});
  @override
  State<AnalisisVetPage> createState() => _AnalisisVetPageState();
}

class _AnalisisVetPageState extends State<AnalisisVetPage> {
  String? _selectedSpecies; // Almacena si se eligió 'perro' o 'gato'

  // Estado del formulario
  String _selectedBreed = 'Mestizo';
  int _birthYear = 2024;
  int _birthMonth = 1;
  double _weight = 5.0;
  bool _isSterilized = false;
  String _appetite = 'Normal';
  String _stool = 'Ideal';
  String _selectedPathology = 'Ninguna';
  final TextEditingController _allergyController = TextEditingController();

  final List<String> _meses = ['Enero', 'Febrero', 'Marzo', 'Abril', 'Mayo', 'Junio', 'Julio', 'Agosto', 'Septiembre', 'Octubre', 'Noviembre', 'Diciembre'];

  final List<String> _patologiasOptions = [
    'Ninguna', 'Alergias/Intolerancias', 'Digestión sensible', 'Problemas de piel', 
    'Problemas articulares', 'Problemas dentales', 'Diabetes', 'Epilepsia', 
    'Hipotiroidismo', 'Síndrome de Cushing', 'Cristales (Estruvita)', 'Oxalato Cálcico'
  ];

  // Devuelve la lista de razas basada en la especie seleccionada.
  List<String> get _currentBreeds {
    if (_selectedSpecies == 'gato') {
      return ['Mestizo', 'Común Europeo', 'Siamés', 'Persa', 'Bengalí', 'Sphynx', 'Maine Coon'];
    }
    return ['Mestizo', 'Labrador', 'Golden Retriever', 'Pastor Alemán', 'Bulldog', 'Chihuahua'];
  }

  // Lógica dinámica para la imagen:
  // Los gatos tienen una silueta fija, los perros cambian según el peso.
  String get _petImage {
    if (_selectedSpecies == 'gato') {
      return "https://cdn-icons-png.flaticon.com/512/616/616430.png";
    } else {
      if (_weight < 12) return "https://cdn-icons-png.flaticon.com/512/194/194279.png";
      if (_weight < 28) return "https://cdn-icons-png.flaticon.com/512/616/616554.png";
      return "https://cdn-icons-png.flaticon.com/512/2829/2829818.png";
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
            // Si está en el formulario, vuelve a la selección de especie. Si no, sale de la pantalla.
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
      drawer: const BioScanDrawer(),
      body: _selectedSpecies == null ? _buildSpeciesSelection() : _buildPetForm(),
    );
  }

  // Paso 1: Interfaz para elegir entre Perro o Gato.
  Widget _buildSpeciesSelection() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(30.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text("¿QUÉ MASCOTA VAMOS A REGISTRAR?", textAlign: TextAlign.center, style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
            const SizedBox(height: 50),
            Row(
              children: [
                Expanded(child: _speciesCard("PERRO", "https://cdn-icons-png.flaticon.com/512/2829/2829818.png", "perro")),
                const SizedBox(width: 20),
                Expanded(child: _speciesCard("GATO", "https://cdn-icons-png.flaticon.com/512/616/616430.png", "gato")),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // Widget de tarjeta interactiva para seleccionar especie.
  Widget _speciesCard(String label, String imageUrl, String species) {
    return InkWell(
      onTap: () => setState(() {
        _selectedSpecies = species;
        _selectedBreed = 'Mestizo';
        _weight = species == 'gato' ? 4.0 : 15.0; // Pesos por defecto razonables
      }),
      child: Container(
        padding: const EdgeInsets.all(30),
        decoration: BoxDecoration(color: kCardBg, borderRadius: BorderRadius.circular(20), border: Border.all(color: kGold.withOpacity(0.5))),
        child: Column(
          children: [
            Image.network(imageUrl, height: 60, color: kGold),
            const SizedBox(height: 15),
            Text(label, style: const TextStyle(color: kGold, fontWeight: FontWeight.bold, fontSize: 18)),
          ],
        ),
      ),
    );
  }

  // Paso 2: Formulario detallado de la mascota.
  Widget _buildPetForm() {
    return SingleChildScrollView(
      child: Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 600), 
          padding: const EdgeInsets.all(30),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Center(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 400),
                height: 120,
                child: Image.network(_petImage, color: kGold),
              ),
            ),
            const SizedBox(height: 30),
            _label("Raza"),
            DropdownButtonFormField<String>(
              value: _selectedBreed,
              dropdownColor: kCardBg,
              decoration: _decor(Icons.pets),
              items: _currentBreeds.map((r) => DropdownMenuItem(value: r, child: Text(r))).toList(),
              onChanged: (v) => setState(() => _selectedBreed = v!),
            ),
            const SizedBox(height: 20),
            _label("Fecha de nacimiento"),
            Row(children: [
              Expanded(child: _buildYearDropdown()),
              const SizedBox(width: 15),
              Expanded(child: _buildMonthDropdown()),
            ]),
            const SizedBox(height: 20),
            _label("Peso actual: ${_weight.toStringAsFixed(1)} kg"),
            Slider(
              value: _weight, min: 1, max: _selectedSpecies == 'gato' ? 15 : 80,
              activeColor: kGold,
              onChanged: (v) => setState(() => _weight = v),
            ),
            const SizedBox(height: 10),
            _toggleCard("¿Está esterilizado/a?", _isSterilized, (v) => setState(() => _isSterilized = v)),
            const SizedBox(height: 20),
            Row(children: [
              Expanded(child: _simpleDrop("Apetito", _appetite, ['Glotón', 'Normal', 'Caprichoso'], (v) => setState(() => _appetite = v!))),
              const SizedBox(width: 15),
              Expanded(child: _simpleDrop("Heces", _stool, ['Líquida', 'Blanda', 'Ideal', 'Estreñido'], (v) => setState(() => _stool = v!))),
            ]),
            const SizedBox(height: 25),
            _label("Patologías detectadas"),
            DropdownButtonFormField<String>(
              value: _selectedPathology,
              dropdownColor: kCardBg,
              decoration: _decor(Icons.medical_services),
              items: _patologiasOptions.map((p) => DropdownMenuItem(value: p, child: Text(p, style: const TextStyle(fontSize: 13)))).toList(),
              onChanged: (v) => setState(() => _selectedPathology = v!),
            ),
            // Campo extra si se seleccionan alergias
            if (_selectedPathology == 'Alergias/Intolerancias') ...[
              const SizedBox(height: 15),
              TextField(
                controller: _allergyController,
                style: const TextStyle(color: Colors.white),
                decoration: _decor(Icons.warning).copyWith(labelText: "Especificar alergia", hintText: "Ej: Pollo, Ácaros..."),
              ),
            ],
            const SizedBox(height: 40),
            SizedBox(
              width: double.infinity, height: 55,
              child: ElevatedButton(
                onPressed: () => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Perfil actualizado correctamente"), backgroundColor: kGold)),
                child: const Text("ACTUALIZAR PERFIL EN DB", style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            )
          ]),
        ),
      ),
    );
  }

  // Métodos auxiliares de diseño de widgets para el formulario
  Widget _label(String t) => Padding(padding: const EdgeInsets.only(bottom: 8, left: 4), child: Text(t, style: const TextStyle(color: kGold, fontWeight: FontWeight.bold)));
  InputDecoration _decor(IconData i) => InputDecoration(prefixIcon: Icon(i, color: kGold), border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)));

  Widget _buildYearDropdown() => DropdownButtonFormField<int>(
    value: _birthYear, 
    dropdownColor: kCardBg, 
    decoration: _decor(Icons.calendar_today).copyWith(labelText: "Año"),
    items: List.generate(20, (i) => 2026 - i).map((y) => DropdownMenuItem(value: y, child: Text(y.toString(), style: const TextStyle(fontSize: 14)))).toList(),
    onChanged: (v) => setState(() => _birthYear = v!),
  );

  Widget _buildMonthDropdown() => DropdownButtonFormField<int>(
    value: _birthMonth, 
    dropdownColor: kCardBg, 
    decoration: _decor(Icons.access_time).copyWith(labelText: "Mes"),
    items: List.generate(12, (i) => i + 1).map((m) => DropdownMenuItem(value: m, child: Text(_meses[m - 1], style: const TextStyle(fontSize: 14)))).toList(),
    onChanged: (v) => setState(() => _birthMonth = v!),
  );

  Widget _toggleCard(String t, bool val, Function(bool) fn) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 5),
    decoration: BoxDecoration(color: kCardBg, borderRadius: BorderRadius.circular(12)),
    child: SwitchListTile(title: Text(t, style: const TextStyle(color: Colors.white, fontSize: 14)), value: val, activeColor: kGold, onChanged: fn),
  );

  Widget _simpleDrop(String l, String v, List<String> opts, Function(String?) fn) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Text(l, style: const TextStyle(color: Colors.grey, fontSize: 11)),
    DropdownButtonFormField<String>(value: v, dropdownColor: kCardBg, items: opts.map((o) => DropdownMenuItem(value: o, child: Text(o, style: const TextStyle(fontSize: 13)))).toList(), onChanged: fn),
  ]);
}

// --- PANTALLA 3: CALCULADORA NUTRICIONAL ---
// Permite calcular las calorías y ración diaria recomendada.
class FormularioPage extends StatefulWidget {
  const FormularioPage({super.key});
  @override
  State<FormularioPage> createState() => _FormularioPageState();
}

class _FormularioPageState extends State<FormularioPage> {
  double _peso = 32.5;
  int _actividad = 1; // 0: Sedentario, 1: Normal, 2: Activo

  // Realiza los cálculos matemáticos basados en el peso y nivel de actividad.
  Map<String, dynamic> get _calc {
    // RER (Resting Energy Requirement)
    double rer = 70 * pow(_peso, 0.75).toDouble();
    // kcal diarias según factor de actividad
    double kcal = rer * [1.2, 1.5, 1.8][_actividad];
    // Ración estimada en gramos (asumiendo dieta estándar de 3.5 kcal/g)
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
      drawer: const BioScanDrawer(),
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
                    onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (c) => const AnalisisVetPage())),
                    icon: const Icon(Icons.monitor_heart, color: Colors.white, size: 18),
                    label: const Text('VER PERFIL', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
                    style: TextButton.styleFrom(backgroundColor: Colors.white10, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20))),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            // Panel de control de peso y actividad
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
                // Resultado del cálculo
                Expanded(flex: 2, child: Container(
                  padding: const EdgeInsets.all(15), decoration: BoxDecoration(color: kGold, borderRadius: BorderRadius.circular(15)),
                  child: Column(children: [
                    Text("${res['g']}g", style: const TextStyle(color: Colors.black, fontSize: 32, fontWeight: FontWeight.bold)),
                    Text("${res['k']} kcal/día", style: const TextStyle(color: Colors.black87)),
                    const SizedBox(height: 10),
                    // Llama al generador de PDF definido externamente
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

  // Botón de selección de actividad física.
  Widget _buildActBtn(String label, int index) {
    bool s = _actividad == index;
    return Expanded(child: GestureDetector(
      onTap: () => setState(() => _actividad = index),
      child: Container(margin: const EdgeInsets.symmetric(horizontal: 2), padding: const EdgeInsets.symmetric(vertical: 8), decoration: BoxDecoration(color: s ? kGold : Colors.transparent, border: Border.all(color: s ? kGold : Colors.grey), borderRadius: BorderRadius.circular(8)), child: Center(child: Text(label, style: TextStyle(color: s ? Colors.black : Colors.grey, fontSize: 10)))),
    ));
  }

  // Enlaces a los catálogos de productos.
  Widget _buildMenuCards(BuildContext context) {
    return Column(children: [
      MenuOptionCard(title: 'Menús Diarios', subtitle: 'Mantenimiento', desc: 'Envío estándar.', icon: Icons.home_filled, isWide: false, onAction: () => Navigator.push(context, MaterialPageRoute(builder: (c) => CatalogPage(title: "Catálogo General", themeColor: kGold, products: catalogoDiario)))),
      const SizedBox(height: 20),
      MenuOptionCard(title: 'Nutrición Vet', subtitle: 'Prescripción', desc: 'Gastro, Renal.', icon: Icons.medical_services, isWide: false, isMedical: true, onAction: () => Navigator.push(context, MaterialPageRoute(builder: (c) => CatalogPage(title: "Prescripción Veterinaria", themeColor: Colors.redAccent, products: catalogoVet)))),
    ]);
  }
}

// --- CATALOGO ---
// Muestra la lista de productos obtenidos desde la base de datos (XAMPP).
class CatalogPage extends StatefulWidget {
  final String title;
  final Color themeColor;
  final List<Product> products;
  const CatalogPage({super.key, required this.title, required this.themeColor, required this.products});
  @override
  State<CatalogPage> createState() => _CatalogPageState();
}

class _CatalogPageState extends State<CatalogPage> {
  String _query = ""; // Filtro de búsqueda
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
          // Uso de FutureBuilder para conectar con el backend asíncronamente
          child: FutureBuilder<List<Product>>(
            future: _api.getProductos(),
            builder: (context, snap) {
              if (snap.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
              if (snap.hasError) return Center(child: Text("Error: ${snap.error}"));
              // Filtro local del catálogo basado en el texto introducido
              final list = (snap.data ?? []).where((p) => p.name.toLowerCase().contains(_query.toLowerCase())).toList();
              return GridView.builder(padding: const EdgeInsets.all(20), gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, childAspectRatio: 0.8, crossAxisSpacing: 10, mainAxisSpacing: 10), itemCount: list.length, itemBuilder: (c, i) => _buildCard(list[i]));
            }
          ),
        )
      ]),
    );
  }

  // Construye cada tarjeta de producto.
  Widget _buildCard(Product p) => Container(
    decoration: BoxDecoration(color: kCardBg, borderRadius: BorderRadius.circular(15)),
    child: Column(children: [
      Expanded(child: Icon(p.icon, size: 40, color: widget.themeColor)),
      Text(p.name, style: const TextStyle(fontWeight: FontWeight.bold)),
      Text("${p.price}€"),
      IconButton(icon: const Icon(Icons.add_shopping_cart), onPressed: () => setState(() => globalCart.add(p)))
    ]),
  );
}

// --- CESTA MEJORADA ---
// Gestión de los artículos seleccionados con agrupación por cantidad.
class CartPage extends StatefulWidget {
  final List<Product> cartItems;
  final Color themeColor;
  const CartPage({super.key, required this.cartItems, required this.themeColor});
  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  
  // Añade o elimina unidades del carrito global.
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
    // Agrupa los productos por nombre para mostrar cantidades unificadas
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
              // Resumen final y botón de pago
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

// --- PASARELA DE PAGO ---
// Simula el proceso final de transacción.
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

// --- BUSCADOR ---
// Delegado para manejar la búsqueda global dentro de la aplicación.
class BioScanSearchDelegate extends SearchDelegate {
  @override
  List<Widget>? buildActions(BuildContext context) => [IconButton(onPressed: () => query = '', icon: const Icon(Icons.clear))];
  @override
  Widget? buildLeading(BuildContext context) => IconButton(onPressed: () => close(context, null), icon: const Icon(Icons.arrow_back));
  @override
  Widget buildResults(BuildContext context) => Center(child: Text("Resultados: $query"));
  @override
  Widget buildSuggestions(BuildContext context) => const SizedBox();
}

// --- PANTALLAS DE CONFIGURACIÓN Y SOPORTE ---
// Maneja las preferencias del usuario y la edición del perfil del veterinario.
class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});
  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  bool _notificaciones = true;
  bool _biometria = true;
  bool _modoOscuro = true;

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
                
                // Opción para abrir el formulario de registro de nuevos usuarios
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

                _buildExpandableSetting(Icons.person, "Editar Perfil", "Modificar datos personales", children: [_buildInput("Nombre", ""), _buildInput("Email", ""), const SizedBox(height: 20), SizedBox(width: double.infinity, child: ElevatedButton(onPressed: (){}, style: ElevatedButton.styleFrom(backgroundColor: kGold, foregroundColor: Colors.black), child: const Text("GUARDAR CAMBIOS")))]),
                _buildExpandableSetting(Icons.lock, "Cambiar Contraseña", "Actualizar seguridad", children: [_buildInput("Contraseña Actual", "", isPassword: true), _buildInput("Nueva Contraseña", "", isPassword: true), const SizedBox(height: 20), SizedBox(width: double.infinity, child: ElevatedButton(onPressed: (){}, style: ElevatedButton.styleFrom(backgroundColor: kGold, foregroundColor: Colors.black), child: const Text("ACTUALIZAR")))]),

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

  Widget _buildInput(String label, String initValue, {bool isPassword = false}) {
    return TextFormField(initialValue: initValue, obscureText: isPassword, style: const TextStyle(color: Colors.white), decoration: InputDecoration(labelText: label, labelStyle: const TextStyle(color: Colors.grey), enabledBorder: const OutlineInputBorder(borderSide: BorderSide(color: Colors.grey)), focusedBorder: const OutlineInputBorder(borderSide: BorderSide(color: kGold)), filled: true, fillColor: Colors.white10));
  }

  Widget _buildExpandableSetting(IconData icon, String title, String subtitle, {required List<Widget> children}) {
    return Card(color: kCardBg, elevation: 0, margin: const EdgeInsets.only(bottom: 8), clipBehavior: Clip.antiAlias, child: ExpansionTile(iconColor: kGold, collapsedIconColor: Colors.grey, leading: Icon(icon, color: Colors.grey[500]), title: Text(title, style: const TextStyle(fontWeight: FontWeight.w500, color: Colors.white)), subtitle: Text(subtitle, style: const TextStyle(color: Colors.grey)), childrenPadding: const EdgeInsets.all(20), children: children));
  }

  Widget _buildSettingTile(IconData icon, String title, String subtitle, {bool showArrow = true, VoidCallback? onTap}) {
    return Card(color: kCardBg, elevation: 0, margin: const EdgeInsets.only(bottom: 8), clipBehavior: Clip.antiAlias, child: ListTile(onTap: onTap, leading: Icon(icon, color: Colors.grey[500]), title: Text(title, style: const TextStyle(fontWeight: FontWeight.w500, color: Colors.white)), subtitle: subtitle.isNotEmpty ? Text(subtitle, style: const TextStyle(color: Colors.grey)) : null, trailing: showArrow ? const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey) : null));
  }
}

// Pantalla para enviar tickets de ayuda al equipo técnico.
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

// --- NUEVA PANTALLA DE REGISTRO ---
// Maneja la creación de nuevos usuarios en la base de datos PostgreSQL.
class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});
  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();
  
  // Controladores de texto para capturar la entrada del usuario
  final TextEditingController _nomCtrl = TextEditingController();
  final TextEditingController _ape1Ctrl = TextEditingController();
  final TextEditingController _ape2Ctrl = TextEditingController();
  final TextEditingController _emailCtrl = TextEditingController();
  final TextEditingController _passCtrl = TextEditingController();
  final TextEditingController _dniCtrl = TextEditingController(); 
  
  bool _isLoading = false;

  // Valida el formulario y envía los datos al ApiService.
  void _register() async {
    if (!_formKey.currentState!.validate()) return;
    
    setState(() => _isLoading = true);
    final api = ApiService();
    
    // Llama al servidor enviando los datos para la tabla de usuarios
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

    // Lógica de respuesta basada en el JSON devuelto por PHP
    if (result['status'] == 'success') {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Usuario creado con éxito"), backgroundColor: kGold));
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(result['message'] ?? "Error"), backgroundColor: Colors.red));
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

  // Campo de entrada reutilizable con validación.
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