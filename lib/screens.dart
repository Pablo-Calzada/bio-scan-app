import 'package:flutter/material.dart';
import 'package:flutter_application_1/data.dart';
import 'package:flutter_application_1/widgets.dart';
import 'dart:math';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter_application_1/api_service.dart';
import 'package:flutter_application_1/pdf_generator.dart';

// --- PANTALLA 1: DASHBOARD (HOME) ---
class HomePage extends StatelessWidget {
  const HomePage({super.key});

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
      Navigator.push(context, MaterialPageRoute(builder: (c) => const AnalisisVetPage()));
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("¡Escaneo completado con éxito!"), backgroundColor: Color(0xFFD4AF37)));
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
              showSearch(context: context, delegate: BioScanSearchDelegate());
            },
          ),
          const SizedBox(width: 10),
        ],
      ),
      drawer: const BioScanDrawer(),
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
                        Expanded(child: _buildQuickAccessBtn(context, "Análisis Vet", Icons.monitor_heart, () => Navigator.push(context, MaterialPageRoute(builder: (c) => const AnalisisVetPage())))),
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

// --- PANTALLA 2: ANÁLISIS VET ---
class AnalisisVetPage extends StatefulWidget {
  const AnalisisVetPage({super.key});
  @override
  State<AnalisisVetPage> createState() => _AnalisisVetPageState();
}

class _AnalisisVetPageState extends State<AnalisisVetPage> {
  List<Map<String, dynamic>> files = [
    {'title': 'Analitica_Sangre.pdf', 'date': '02 Feb 26', 'type': 'PDF', 'isGood': true, 'category': 'Chequeo General', 'url': 'https://www.w3.org/WAI/ER/tests/xhtml/testfiles/resources/pdf/dummy.pdf'},
    {'title': 'Ecografia_Digestiva.jpg', 'date': '15 Ene 26', 'type': 'JPG', 'isGood': false, 'category': 'Análisis Digestivo', 'url': 'https://via.placeholder.com/600/D4AF37/FFFFFF?text=Ecografia'},
  ];

  final List<Map<String, dynamic>> sections = [
    {'title': 'Chequeo General', 'icon': Icons.assignment_turned_in, 'sub': 'Última rev: 02 Feb', 'ok': true},
    {'title': 'Análisis Digestivo', 'icon': Icons.biotech, 'sub': 'Última rev: 15 Ene', 'ok': false},
    {'title': 'Peso y Medidas', 'icon': Icons.monitor_weight, 'sub': 'Control mensual', 'ok': true},
  ];

  Future<void> _abrirUrl(String? urlString) async {
    if (urlString == null) return;
    final Uri url = Uri.parse(urlString);
    try {
      if (!await launchUrl(url, mode: LaunchMode.externalApplication)) throw Exception('Error');
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('No se pudo abrir el archivo'), backgroundColor: Colors.red));
    }
  }

  void _confirmarBorrado(Map<String, dynamic> file) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: kCardBg,
        title: const Text('¿Eliminar archivo?', style: TextStyle(color: Colors.white)),
        content: Text('Se eliminará permanentemente "${file['title']}".', style: const TextStyle(color: Colors.grey)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('CANCELAR', style: TextStyle(color: kGold))),
          ElevatedButton(
            onPressed: () { setState(() => files.remove(file)); Navigator.pop(ctx); ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${file['title']} eliminado'))); },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
            child: const Text('ELIMINAR'),
          )
        ],
      ),
    );
  }

  void _showUploadDialog(String category) {
    final ctrl = TextEditingController();
    showDialog(context: context, builder: (ctx) => AlertDialog(
      backgroundColor: kCardBg,
      title: Text('Subir a: $category', style: const TextStyle(color: Colors.white)),
      content: TextField(controller: ctrl, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(labelText: 'Nombre archivo', hintText: 'Ej: Result.pdf')),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar', style: TextStyle(color: kGold))),
        ElevatedButton(onPressed: () {
          if (ctrl.text.isNotEmpty) {
            setState(() { files.insert(0, {'title': ctrl.text, 'date': 'Hoy', 'type': 'PDF', 'isGood': true, 'category': category, 'url': 'https://www.w3.org/WAI/ER/tests/xhtml/testfiles/resources/pdf/dummy.pdf'}); });
            Navigator.pop(ctx);
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Archivo subido correctamente')));
          }
        }, style: ElevatedButton.styleFrom(backgroundColor: kGold, foregroundColor: Colors.black), child: const Text('SUBIR'))
      ],
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.black,
        leadingWidth: 100,
        leading: Row(
          children: [
            IconButton(
              icon: const Icon(Icons.arrow_back, color: kGold),
              onPressed: () => Navigator.pop(context), 
            ),
            Builder(
              builder: (context) => IconButton(
                icon: const Icon(Icons.menu, color: kGold),
                onPressed: () => Scaffold.of(context).openDrawer(),
              ),
            ),
          ],
        ),
        title: const Text("BIO-SCAN", style: TextStyle(color: kGold, fontWeight: FontWeight.bold, letterSpacing: 1)),
        centerTitle: true,
      ),
      drawer: const BioScanDrawer(),
      body: SingleChildScrollView(
        child: Center(
          child: Container(
            constraints: const BoxConstraints(maxWidth: 600), 
            padding: const EdgeInsets.all(30),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Ficha Clínica Digital', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: kGold)),
              const SizedBox(height: 20),
              Container(padding: const EdgeInsets.all(20), decoration: BoxDecoration(color: kCardBg, borderRadius: BorderRadius.circular(20), border: Border.all(color: kGold.withOpacity(0.3))), child: const Row(children: [
                CircleAvatar(radius: 35, backgroundColor: Colors.black, child: Icon(Icons.pets, size: 35, color: kGold)), 
                SizedBox(width: 20), 
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('MAX', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white)), 
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text('Golden Retriever • ID: 98109', style: TextStyle(color: Colors.grey))
                  )
                ]))
              ])),
              const SizedBox(height: 30),
              const Row(children: [
                Expanded(child: VitalCard(title: 'Peso', value: '32.5 kg', icon: Icons.monitor_weight)), 
                SizedBox(width: 10), 
                Expanded(child: VitalCard(title: 'Ritmo', value: '80 bpm', icon: Icons.favorite)), 
                SizedBox(width: 10), 
                Expanded(child: VitalCard(title: 'Temp', value: '38.5 °C', icon: Icons.thermostat))
              ]),
              const SizedBox(height: 40),
              const Text('Historial Clínico', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: kGold)),
              const SizedBox(height: 10),
              ...sections.map((s) => _buildAccordion(s)),
              const SizedBox(height: 40),
              NutritionalPlanCard(onAction: () => Navigator.push(context, MaterialPageRoute(builder: (c) => const FormularioPage()))),
            ]),
          ),
        ),
      ),
    );
  }

  Widget _buildAccordion(Map<String, dynamic> data) {
    final categoryFiles = files.where((f) => f['category'] == data['title']).toList();
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      decoration: BoxDecoration(color: kCardBg, borderRadius: BorderRadius.circular(15)),
      child: Theme(data: Theme.of(context).copyWith(dividerColor: Colors.transparent), child: ExpansionTile(
        iconColor: kGold, collapsedIconColor: kGold,
        leading: Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: kGold.withOpacity(0.1), borderRadius: BorderRadius.circular(8)), child: Icon(data['icon'], color: kGold, size: 20)),
        title: Text(data['title'], style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
        subtitle: Text(data['sub'], style: const TextStyle(color: Colors.grey)),
        childrenPadding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        children: [
          const Divider(color: Colors.grey),
          InkWell(onTap: () => _showUploadDialog(data['title']), child: Container(width: double.infinity, padding: const EdgeInsets.symmetric(vertical: 12), decoration: BoxDecoration(color: kGold.withOpacity(0.1), borderRadius: BorderRadius.circular(10), border: Border.all(color: kGold)), child: const Center(child: Text("SUBIR NUEVO ARCHIVO", style: TextStyle(fontWeight: FontWeight.bold, color: kGold))))),
          const SizedBox(height: 15),
          if (categoryFiles.isEmpty) const Text("Sin archivos.", style: TextStyle(color: Colors.grey, fontStyle: FontStyle.italic))
          else ...categoryFiles.map((f) => HistoryItem(title: f['title'], date: f['date'], fileType: f['type'], isGood: f['isGood'], onView: () => _abrirUrl(f['url']), onDownload: () => _abrirUrl(f['url']), onDelete: () => _confirmarBorrado(f)))
        ],
      )),
    );
  }
}

// --- PANTALLA 3: FORMULARIO (CALCULADORA) ---
class FormularioPage extends StatefulWidget {
  const FormularioPage({super.key});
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
            IconButton(
              icon: const Icon(Icons.arrow_back, color: kGold),
              onPressed: () => Navigator.pop(context), 
            ),
            Builder(
              builder: (context) => IconButton(
                icon: const Icon(Icons.menu, color: kGold),
                onPressed: () => Scaffold.of(context).openDrawer(),
              ),
            ),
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
            
            // TITULO
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween, 
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: const Text(
                      'Calculadora Nutricional', 
                      style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: kGold),
                      maxLines: 1,
                    ),
                  ),
                ),
                const SizedBox(width: 15),
                MouseRegion(
                  cursor: SystemMouseCursors.click,
                  child: TextButton.icon(
                    onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (c) => const AnalisisVetPage())),
                    icon: const Icon(Icons.monitor_heart, color: Colors.white, size: 18),
                    label: const Text('VER ANÁLISIS', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
                    style: TextButton.styleFrom(
                      backgroundColor: Colors.white10, 
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12), 
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20), side: BorderSide(color: Colors.white.withOpacity(0.2)))
                    ),
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(25),
              decoration: BoxDecoration(color: kCardBg, borderRadius: BorderRadius.circular(20), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 15)]),
              child: Column(children: [
                Row(children: [
                  Expanded(flex: 3, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text("Peso: ${_peso.toStringAsFixed(2)} kg", style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
                    Slider(value: _peso, min: 2, max: 60, activeColor: kGold, onChanged: (v) => setState(() => _peso = v)),
                    const SizedBox(height: 10),
                    Row(children: ["Sedentario", "Normal", "Activo"].asMap().entries.map((e) => _buildActBtn(e.value, e.key)).toList()),
                  ])),
                  if (MediaQuery.of(context).size.width > 600) Container(width: 1, height: 100, color: Colors.grey[700], margin: const EdgeInsets.symmetric(horizontal: 20)),
                  
                  // ZONA DE RESULTADOS
                  Expanded(flex: 2, child: Container(
                    padding: const EdgeInsets.all(15), decoration: BoxDecoration(color: kGold, borderRadius: BorderRadius.circular(15)),
                    child: Column(children: [
                      Text("${res['g']}g", style: const TextStyle(color: Colors.black, fontSize: 32, fontWeight: FontWeight.bold)),
                      Text("${res['k']} kcal/día", style: const TextStyle(color: Colors.black87)),
                      const SizedBox(height: 5),
                      Text("Coste: ${res['p']}€ / día", style: const TextStyle(color: Colors.black, fontSize: 12)),
                      
                      const SizedBox(height: 10),
                      
                      // --- BOTÓN PDF CORREGIDO ---
                      SizedBox(
                        height: 35,
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: () {
                            PdfGenerator.generarReporteNutricional(
                              // AQUÍ ESTÁ EL CAMBIO: Redondeamos antes de enviar
                              peso: double.parse(_peso.toStringAsFixed(2)), 
                              actividad: ["Sedentario", "Normal", "Activo"][_actividad],
                              kcal: res['k'],
                              gramos: res['g'],
                              coste: res['p'].toString()
                            );
                          },
                          icon: const Icon(Icons.picture_as_pdf, size: 16, color: Colors.white),
                          label: const Text("GENERAR PDF", style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white)),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.black,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                            padding: EdgeInsets.zero
                          ),
                        ),
                      )
                    ]),
                  ))
                ]),
              ]),
            ),
            const SizedBox(height: 40),
            LayoutBuilder(builder: (ctx, constr) {
              bool wide = constr.maxWidth > 700;
              var cards = [
                MenuOptionCard(title: 'Menús Diarios', subtitle: 'Maintenance', desc: 'Envío estándar.', icon: Icons.home_filled, isWide: wide, onAction: () => Navigator.push(context, MaterialPageRoute(builder: (c) => CatalogPage(title: "Catálogo General", themeColor: kGold, products: catalogoDiario)))),
                SizedBox(width: wide ? 20 : 0, height: wide ? 0 : 20),
                MenuOptionCard(title: 'Nutrición Vet', subtitle: 'Prescripción', desc: 'Gastro, Renal.', icon: Icons.medical_services, isWide: wide, isMedical: true, onAction: () => Navigator.push(context, MaterialPageRoute(builder: (c) => CatalogPage(title: "Prescripción Veterinaria", themeColor: Colors.redAccent, products: catalogoVet)))),
              ];
              return wide ? Row(crossAxisAlignment: CrossAxisAlignment.start, children: cards.map((e) => e is SizedBox ? e : Expanded(child: e)).toList()) : Column(children: cards);
            }),
          ]),
        )),
      ),
    );
  }

  Widget _buildActBtn(String label, int index) {
    bool selected = _actividad == index;
    return Expanded(
      child: MouseRegion(
        cursor: SystemMouseCursors.click, 
        child: GestureDetector(
          onTap: () => setState(() => _actividad = index),
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 4),
            padding: const EdgeInsets.symmetric(vertical: 10),
            decoration: BoxDecoration(color: selected ? kGold : Colors.transparent, border: Border.all(color: selected ? kGold : Colors.grey.shade700), borderRadius: BorderRadius.circular(8)),
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(label, style: TextStyle(color: selected ? Colors.black : Colors.grey[400], fontSize: 12, fontWeight: selected ? FontWeight.bold : FontWeight.normal)),
              )
            ),
          ),
        ),
      ),
    );
  }
}

// --- PANTALLAS SECUNDARIAS (SETTINGS) ---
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
              Text(
                "1. Uso de la Aplicación\nEl uso de Bio-Scan implica la aceptación total de las políticas de uso. Esta herramienta es un soporte para el diagnóstico veterinario, pero no sustituye el criterio profesional del facultativo.",
                style: TextStyle(color: Colors.white),
              ),
              SizedBox(height: 15),
              Text(
                "2. Privacidad de Datos\nTodos los datos médicos y personales recopilados están encriptados y protegidos bajo la normativa vigente de Protección de Datos (RGPD). No compartimos información con terceros sin autorización explícita.",
                style: TextStyle(color: Colors.grey),
              ),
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
                
                _buildExpandableSetting(
                  Icons.person, "Editar Perfil", "Modificar datos personales",
                  children: [
                    _buildInput("Nombre", "Dr. Alejandro"),
                    const SizedBox(height: 10),
                    _buildInput("Email", "alejandro@bioscan.vet"),
                    const SizedBox(height: 10),
                    _buildInput("Nº Colegiado", "280041"),
                    const SizedBox(height: 20),
                    SizedBox(width: double.infinity, child: ElevatedButton(onPressed: (){ ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Perfil actualizado"), backgroundColor: kGold)); }, style: ElevatedButton.styleFrom(backgroundColor: kGold, foregroundColor: Colors.black), child: const Text("GUARDAR CAMBIOS")))
                  ]
                ),

                _buildExpandableSetting(
                  Icons.lock, "Cambiar Contraseña", "Actualizar seguridad",
                  children: [
                    _buildInput("Contraseña Actual", "****", isPassword: true),
                    const SizedBox(height: 10),
                    _buildInput("Nueva Contraseña", "", isPassword: true),
                    const SizedBox(height: 10),
                    _buildInput("Repetir Nueva", "", isPassword: true),
                    const SizedBox(height: 20),
                    SizedBox(width: double.infinity, child: ElevatedButton(onPressed: (){ ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Contraseña actualizada"), backgroundColor: kGold)); }, style: ElevatedButton.styleFrom(backgroundColor: kGold, foregroundColor: Colors.black), child: const Text("ACTUALIZAR")))
                  ]
                ),

                const SizedBox(height: 30),
                const Text("Preferencias", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: kGold)),
                const SizedBox(height: 10),
                SwitchListTile(title: const Text("Notificaciones Push", style: TextStyle(color: Colors.white)), subtitle: const Text("Alertas de citas", style: TextStyle(color: Colors.grey)), value: _notificaciones, activeThumbColor: kGold, onChanged: (v) => setState(() => _notificaciones = v), secondary: const Icon(Icons.notifications_active, color: Colors.grey)),
                SwitchListTile(title: const Text("Modo Oscuro", style: TextStyle(color: Colors.white)), subtitle: Text(_modoOscuro ? "Activado" : "Desactivado", style: const TextStyle(color: Colors.grey)), value: _modoOscuro, activeThumbColor: kGold, onChanged: (val) => setState(() => _modoOscuro = val), secondary: const Icon(Icons.dark_mode, color: Colors.grey)),
                SwitchListTile(title: const Text("Face ID / Touch ID", style: TextStyle(color: Colors.white)), subtitle: const Text("Acceso biométrico", style: TextStyle(color: Colors.grey)), value: _biometria, activeThumbColor: kGold, onChanged: (v) => setState(() => _biometria = v), secondary: const Icon(Icons.fingerprint, color: Colors.grey)),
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
    return TextFormField(
      initialValue: initValue,
      obscureText: isPassword,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.grey),
        enabledBorder: const OutlineInputBorder(borderSide: BorderSide(color: Colors.grey)),
        focusedBorder: const OutlineInputBorder(borderSide: BorderSide(color: kGold)),
        filled: true,
        fillColor: Colors.white10
      ),
    );
  }

  Widget _buildExpandableSetting(IconData icon, String title, String subtitle, {required List<Widget> children}) {
    return Card(
      color: kCardBg, elevation: 0, margin: const EdgeInsets.only(bottom: 8),
      clipBehavior: Clip.antiAlias,
      child: ExpansionTile(
        iconColor: kGold,
        collapsedIconColor: Colors.grey,
        leading: Icon(icon, color: Colors.grey[500]),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w500, color: Colors.white)),
        subtitle: Text(subtitle, style: const TextStyle(color: Colors.grey)),
        childrenPadding: const EdgeInsets.all(20),
        children: children,
      ),
    );
  }

  Widget _buildSettingTile(IconData icon, String title, String subtitle, {bool showArrow = true, VoidCallback? onTap}) {
    return Card(
      color: kCardBg, elevation: 0, margin: const EdgeInsets.only(bottom: 8),
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        onTap: onTap, 
        leading: Icon(icon, color: Colors.grey[500]), 
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w500, color: Colors.white)), 
        subtitle: subtitle.isNotEmpty ? Text(subtitle, style: const TextStyle(color: Colors.grey)) : null, 
        trailing: showArrow ? const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey) : null
      ),
    );
  }
}

// --- SOPORTE ---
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
              Row(children: [Expanded(child: _buildContactCard(Icons.phone, "Llamar", "+34 900 123 456")), const SizedBox(width: 15), Expanded(child: _buildContactCard(Icons.email, "Email", "vip@bioscan.vet"))]),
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

// --- CATALOGO Y CESTA ---
class CatalogPage extends StatefulWidget {
  final String title;
  final Color themeColor;
  final List<Product> products;
  const CatalogPage({super.key, required this.title, required this.themeColor, required this.products});
  @override
  State<CatalogPage> createState() => _CatalogPageState();
}

class _CatalogPageState extends State<CatalogPage> {
  String _searchQuery = "";
  final ApiService _apiService = ApiService(); 
  late Future<List<Product>> _futureProducts; 

  @override
  void initState() {
    super.initState();
    _futureProducts = _apiService.getProductos(); 
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.title, style: TextStyle(color: widget.themeColor))),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (c) => CartPage(cartItems: globalCart, themeColor: widget.themeColor))).then((_) => setState((){})), 
        backgroundColor: widget.themeColor, 
        icon: const Icon(Icons.shopping_cart, color: Colors.black), 
        label: Text("${globalCart.length} | Ver Cesta", style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold))
      ),
      body: Column(children: [
        Padding(padding: const EdgeInsets.all(20), child: TextField(onChanged: (v) => setState(() => _searchQuery = v), style: const TextStyle(color: Colors.white), decoration: const InputDecoration(hintText: "Buscar...", prefixIcon: Icon(Icons.search, color: Colors.grey)))),
        Expanded(
          child: FutureBuilder<List<Product>>(
            future: _futureProducts,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return Center(child: CircularProgressIndicator(color: widget.themeColor));
              } 
              else if (snapshot.hasError) {
                return Center(child: Text("Error de conexión: ${snapshot.error}", style: const TextStyle(color: Colors.red), textAlign: TextAlign.center));
              } 
              else if (snapshot.hasData) {
                final apiProducts = snapshot.data!;
                final displayList = apiProducts.where((p) => p.name.toLowerCase().contains(_searchQuery.toLowerCase())).toList();

                if (displayList.isEmpty) return const Center(child: Text("No hay productos.", style: TextStyle(color: Colors.grey)));

                return GridView.builder(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 80), 
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(maxCrossAxisExtent: 250, childAspectRatio: 0.75, crossAxisSpacing: 15, mainAxisSpacing: 15), 
                  itemCount: displayList.length, 
                  itemBuilder: (ctx, i) => _buildProductCard(displayList[i])
                );
              }
              return const SizedBox();
            },
          )
        )
      ]),
    );
  }

  Widget _buildProductCard(Product p) {
    return Container(
      decoration: BoxDecoration(color: kCardBg, borderRadius: BorderRadius.circular(15), border: Border.all(color: Colors.grey.withOpacity(0.2))),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Expanded(flex: 4, child: Center(child: Icon(p.icon, size: 50, color: widget.themeColor))),
        Expanded(flex: 4, child: Padding(padding: const EdgeInsets.all(12), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(p.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Colors.white), maxLines: 1),
          Text(p.description, style: const TextStyle(color: Colors.grey, fontSize: 11)),
          const Spacer(),
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text("${p.price.toStringAsFixed(2)}€", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: widget.themeColor)),
            InkWell(onTap: () {setState(() => globalCart.add(p)); ScaffoldMessenger.of(context).hideCurrentSnackBar(); ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${p.name} añadido'), backgroundColor: widget.themeColor));}, child: Container(padding: const EdgeInsets.all(6), decoration: BoxDecoration(color: widget.themeColor, borderRadius: BorderRadius.circular(8)), child: const Icon(Icons.add, color: Colors.black, size: 18)))
          ])
        ])))
      ]),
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
  @override
  Widget build(BuildContext context) {
    double total = widget.cartItems.fold(0, (sum, item) => sum + item.price);
    return Scaffold(
      appBar: AppBar(title: const Text("Mi Cesta")),
      body: widget.cartItems.isEmpty ? const Center(child: Text("Cesta vacía", style: TextStyle(color: Colors.grey))) : Column(children: [
        Expanded(child: ListView.builder(itemCount: widget.cartItems.length, itemBuilder: (c, i) => ListTile(title: Text(widget.cartItems[i].name, style: const TextStyle(color: Colors.white)), subtitle: Text("${widget.cartItems[i].price} €", style: const TextStyle(color: Colors.grey)), trailing: IconButton(icon: const Icon(Icons.delete, color: Colors.red), onPressed: () => setState(() => widget.cartItems.removeAt(i)))))),
        Container(padding: const EdgeInsets.all(30), decoration: BoxDecoration(color: kCardBg, borderRadius: const BorderRadius.vertical(top: Radius.circular(30))), child: Column(children: [
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [const Text("Total:", style: TextStyle(fontSize: 18, color: Colors.white)), Text("${total.toStringAsFixed(2)} €", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: widget.themeColor))]),
          const SizedBox(height: 20),
          SizedBox(width: double.infinity, height: 55, child: ElevatedButton(
            onPressed: () {
              if (widget.cartItems.isEmpty) return;
              Navigator.push(context, MaterialPageRoute(builder: (c) => PaymentPage(totalAmount: total)));
            }, 
            style: ElevatedButton.styleFrom(backgroundColor: widget.themeColor, foregroundColor: Colors.black), 
            child: const Text("PAGAR AHORA")
          ))
        ]))
      ]),
    );
  }
}

// --- DELEGADO DE BÚSQUEDA ---
class BioScanSearchDelegate extends SearchDelegate {
  static List<String> searchHistory = [
    "Max", "Luna", "Rocky", "Análisis Sangre", "Ecografía", "Dieta Renal", "Chequeo", "Vacunación"
  ];

  @override
  ThemeData appBarTheme(BuildContext context) {
    return Theme.of(context).copyWith(
      scaffoldBackgroundColor: Colors.black,
      appBarTheme: const AppBarTheme(backgroundColor: Colors.black, iconTheme: IconThemeData(color: kGold)),
      inputDecorationTheme: const InputDecorationTheme(hintStyle: TextStyle(color: Colors.grey), border: InputBorder.none),
      textTheme: const TextTheme(titleLarge: TextStyle(color: Colors.white, fontSize: 18)),
    );
  }

  @override
  List<Widget>? buildActions(BuildContext context) {
    return [IconButton(onPressed: () => query = '', icon: const Icon(Icons.clear, color: Colors.grey))];
  }

  @override
  Widget? buildLeading(BuildContext context) {
    return IconButton(onPressed: () => close(context, null), icon: const Icon(Icons.arrow_back, color: kGold));
  }

  @override
  Widget buildResults(BuildContext context) {
    if (query.trim().isNotEmpty && !searchHistory.contains(query)) {
      searchHistory.insert(0, query);
    }
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.search, size: 80, color: kGold),
          const SizedBox(height: 20),
          Text("Resultados para \"$query\"", style: const TextStyle(color: kGold, fontSize: 18, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    return StatefulBuilder(
      builder: (context, setState) {
        List<String> matchQuery = [];
        for (var term in searchHistory) {
          if (term.toLowerCase().contains(query.toLowerCase())) {
            matchQuery.add(term);
          }
        }
        return ListView.builder(
          itemCount: matchQuery.length,
          itemBuilder: (context, index) {
            var result = matchQuery[index];
            return ListTile(
              leading: const Icon(Icons.history, color: Colors.grey),
              title: Text(result, style: const TextStyle(color: Colors.white)),
              trailing: IconButton(
                icon: const Icon(Icons.close, color: Colors.grey, size: 20),
                onPressed: () {
                  searchHistory.remove(result);
                  setState(() {}); 
                },
              ),
              onTap: () {
                query = result;
                showResults(context);
              },
            );
          },
        );
      },
    );
  }
}

// --- PÁGINA: PASARELA DE PAGO ---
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
          content: const Text("Su pedido ha sido procesado correctamente. Recibirá un email con los detalles.", style: TextStyle(color: Colors.grey), textAlign: TextAlign.center),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(ctx); 
                Navigator.popUntil(context, (route) => route.isFirst); 
              }, 
              child: const Text("VOLVER AL INICIO", style: TextStyle(color: kGold, fontWeight: FontWeight.bold))
            )
          ],
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Pasarela de Pago")),
      body: SingleChildScrollView(
        child: Center(
          child: Container(
            constraints: const BoxConstraints(maxWidth: 600),
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  height: 200,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(colors: [Color(0xFFD4AF37), Color(0xFF8B735B)], begin: Alignment.topLeft, end: Alignment.bottomRight),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [BoxShadow(color: kGold.withOpacity(0.3), blurRadius: 20)]
                  ),
                  padding: const EdgeInsets.all(25),
                  child: const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Icon(Icons.nfc, color: Colors.black54, size: 30), Text("VISA", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 24, fontStyle: FontStyle.italic))]),
                      Text("**** **** **** 4242", style: TextStyle(fontSize: 22, letterSpacing: 2, fontWeight: FontWeight.bold)),
                      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text("Dr. Alejandro", style: TextStyle(fontWeight: FontWeight.bold)), Text("12/28", style: TextStyle(fontWeight: FontWeight.bold))])
                    ],
                  ),
                ),
                const SizedBox(height: 30),
                const Text("Detalles de Pago", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
                const SizedBox(height: 20),
                const TextField(style: TextStyle(color: Colors.white), decoration: InputDecoration(labelText: "Número de Tarjeta", prefixIcon: Icon(Icons.credit_card, color: kGold), filled: true, fillColor: kCardBg)),
                const SizedBox(height: 15),
                const Row(children: [
                  Expanded(child: TextField(style: TextStyle(color: Colors.white), decoration: InputDecoration(labelText: "Caducidad (MM/AA)", prefixIcon: Icon(Icons.calendar_today, color: kGold), filled: true, fillColor: kCardBg))),
                  SizedBox(width: 15),
                  Expanded(child: TextField(style: TextStyle(color: Colors.white), decoration: InputDecoration(labelText: "CVV", prefixIcon: Icon(Icons.lock, color: kGold), filled: true, fillColor: kCardBg))),
                ]),
                const SizedBox(height: 15),
                const TextField(style: TextStyle(color: Colors.white), decoration: InputDecoration(labelText: "Titular de la Tarjeta", prefixIcon: Icon(Icons.person, color: kGold), filled: true, fillColor: kCardBg)),
                const SizedBox(height: 40),
                SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _processPayment,
                    style: ElevatedButton.styleFrom(backgroundColor: kGold, foregroundColor: Colors.black),
                    child: _isLoading 
                      ? const CircularProgressIndicator(color: Colors.black) 
                      : Text("PAGAR ${widget.totalAmount.toStringAsFixed(2)} €", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}