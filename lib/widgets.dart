import 'package:flutter/material.dart';
import 'package:flutter_application_1/screens.dart';

// --- CONSTANTES DE DISEÑO ---
const kGold = Color(0xFFD4AF37); // Dorado corporativo
const kCardBg = Color(0xFF1E1E1E); // Fondo gris oscuro para tarjetas y contenedores

// --- WIDGETS ESTRUCTURALES ---
class BioScanAppBar extends StatelessWidget implements PreferredSizeWidget {
  final bool showSearch; // Controla si se muestra el icono de búsqueda
  const BioScanAppBar({super.key, this.showSearch = false});
  
  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
  
  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: GestureDetector(
        onTap: () {
          // Navegación segura: limpia el historial y vuelve al inicio
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (context) => const HomePage()),
            (route) => false,
          );
        },
        child: MouseRegion(
          cursor: SystemMouseCursors.click, // Cambia el cursor en web al pasar sobre el título
          child: const Text('BIO-SCAN', style: TextStyle(color: kGold, fontWeight: FontWeight.bold)),
        ),
      ),
      iconTheme: const IconThemeData(color: kGold), // Color dorado para el icono del Drawer
      backgroundColor: Colors.black,
      actions: showSearch 
        ? [IconButton(icon: const Icon(Icons.search), onPressed: () {})] 
        : null,
    );
  }
}

// Menú lateral (Drawer) de la aplicación
// Contiene la información del usuario y el acceso a las secciones principales
class BioScanDrawer extends StatelessWidget {
  const BioScanDrawer({super.key});
  
  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: const Color(0xFF121212), // Fondo casi negro
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          // Encabezado del perfil del usuario
          const UserAccountsDrawerHeader(
            decoration: BoxDecoration(color: Colors.black),
            accountName: Text("Anónimo", style: TextStyle(color: kGold, fontWeight: FontWeight.bold)),
            accountEmail: Text("ID:   • En línea", style: TextStyle(color: Colors.grey)),
            currentAccountPicture: CircleAvatar(
              backgroundColor: kGold, 
              child: Icon(Icons.person, color: Colors.black)
            ),
          ),
          // Enlaces de navegación
          _item(context, Icons.dashboard, "Dashboard", () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (c) => const HomePage()))),
          _item(context, Icons.pets, "Perfil Mascota", () => Navigator.push(context, MaterialPageRoute(builder: (c) => const AnalisisVetPage()))),
          _item(context, Icons.calculate, "Calculadora", () => Navigator.push(context, MaterialPageRoute(builder: (c) => const FormularioPage()))),
          
          const Divider(color: Colors.grey), // Separador visual
          
          _item(context, Icons.settings, "Configuración", () => Navigator.push(context, MaterialPageRoute(builder: (c) => const SettingsPage()))),
          _item(context, Icons.headset_mic, "Soporte", () => Navigator.push(context, MaterialPageRoute(builder: (c) => const SupportPage()))),
        ],
      ),
    );
  }

  // Método auxiliar para construir elementos de lista en el Drawer de forma limpia
  Widget _item(BuildContext ctx, IconData icon, String text, VoidCallback tap) => 
      ListTile(
        leading: Icon(icon, color: kGold), 
        title: Text(text, style: const TextStyle(color: Colors.white)), 
        onTap: tap
      );
}

// --- COMPONENTES DE INTERFAZ (CARDS) ---

// Tarjeta pequeña para el Dashboard (contadores)
class DashboardCard extends StatelessWidget {
  final String title, value;
  final IconData icon;
  const DashboardCard({super.key, required this.title, required this.value, required this.icon});
  
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 8),
      decoration: BoxDecoration(
        color: kCardBg, 
        borderRadius: BorderRadius.circular(15), 
        border: Border.all(color: Colors.white10)
      ),
      child: Column(
        children: [
          Icon(icon, color: kGold, size: 28),
          const SizedBox(height: 8),
          Text(
            value, 
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white)
          ),
          const SizedBox(height: 4),
          FittedBox( // Asegura que el texto no se desborde en pantallas pequeñas
            fit: BoxFit.scaleDown,
            child: Text(
              title, 
              textAlign: TextAlign.center, 
              style: const TextStyle(fontSize: 11, color: Colors.grey)
            ),
          ),
        ],
      ),
    );
  }
}

// Tarjeta de constantes vitales (frecuencia cardíaca, temperatura, etc.)
class VitalCard extends StatelessWidget {
  final String title, value;
  final IconData icon;
  const VitalCard({super.key, required this.title, required this.value, required this.icon});
  
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: kCardBg, 
        borderRadius: BorderRadius.circular(15), 
        border: Border.all(color: Colors.white10)
      ),
      child: Column(children: [
        Icon(icon, color: kGold), 
        const SizedBox(height: 5), 
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white)), 
        Text(title, style: const TextStyle(color: Colors.grey, fontSize: 10))
      ]),
    );
  }
}

// Fila para mostrar citas u horarios de atención
class AppointmentRow extends StatelessWidget {
  final String name, time, type;
  final IconData icon;
  const AppointmentRow({super.key, required this.name, required this.time, required this.type, required this.icon});
  
  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: kGold),
      title: Text(name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      subtitle: Text(type, style: const TextStyle(color: Colors.grey)),
      trailing: Text(time, style: const TextStyle(color: kGold, fontWeight: FontWeight.bold)),
    );
  }
}

// Tarjeta destacada para acceder al Plan Nutricional generado
class NutritionalPlanCard extends StatelessWidget {
  final VoidCallback onAction;
  const NutritionalPlanCard({super.key, required this.onAction});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onAction,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: kGold, // Fondo dorado para máxima visibilidad
          borderRadius: BorderRadius.circular(20),
          boxShadow: [BoxShadow(color: kGold.withOpacity(0.2), blurRadius: 10)]
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text("Ver Plan Nutricional", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 18)),
            Icon(Icons.arrow_forward_ios, color: Colors.black, size: 20),
          ],
        ),
      ),
    );
  }
}

// Elemento de lista para el historial médico o de dietas
class HistoryItem extends StatelessWidget {
  final String title, date, fileType;
  final bool isGood; // Determina si requiere revisión o está correcto
  final VoidCallback onView, onDownload, onDelete;

  const HistoryItem({
    super.key,
    required this.title,
    required this.date,
    required this.fileType,
    required this.isGood,
    required this.onView,
    required this.onDownload,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: kCardBg,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10), side: BorderSide(color: Colors.grey.withOpacity(0.2))),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: fileType == 'PDF' ? Colors.red.withOpacity(0.2) : Colors.blue.withOpacity(0.2), 
            borderRadius: BorderRadius.circular(8)
          ),
          child: Text(fileType, style: TextStyle(color: fileType == 'PDF' ? Colors.red : Colors.blue, fontWeight: FontWeight.bold, fontSize: 10)),
        ),
        title: Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14)),
        subtitle: Row(
          children: [
            Text(date, style: const TextStyle(color: Colors.grey, fontSize: 12)),
            const SizedBox(width: 10),
            // Badge visual si el registro necesita atención médica
            if (!isGood) const Text("Revisar", style: TextStyle(color: Colors.orange, fontSize: 12, fontWeight: FontWeight.bold)),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(icon: const Icon(Icons.visibility, color: kGold), onPressed: onView),
            IconButton(icon: const Icon(Icons.delete, color: Colors.grey, size: 20), onPressed: onDelete),
          ],
        ),
      ),
    );
  }
}

// Tarjeta principal para las opciones de menú (Menús Diarios, Nutrición Vet, etc.)
class MenuOptionCard extends StatelessWidget {
  final String title, subtitle, desc;
  final IconData icon;
  final bool isWide; // Controla el ancho de la tarjeta
  final bool isMedical; // Cambia el color a rojo si es de carácter médico/prescripción
  final VoidCallback onAction;

  const MenuOptionCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.desc,
    required this.icon,
    required this.isWide,
    this.isMedical = false, 
    required this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    // Lógica de color dinámica según el tipo de tarjeta
    final Color themeColor = isMedical ? Colors.redAccent : Colors.blue; 

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onAction,
        child: Container(
          width: isWide ? null : double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: kCardBg,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              // Borde más grueso y rojo si es una opción médica
              color: isMedical ? Colors.redAccent.withOpacity(0.5) : kGold.withOpacity(0.3),
              width: isMedical ? 2 : 1
            ),
          ),
          child: Row(
            children: [
              // Icono con contenedor sombreado
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: themeColor.withOpacity(0.1), borderRadius: BorderRadius.circular(15)),
                child: Icon(icon, size: 30, color: themeColor),
              ),
              const SizedBox(width: 15),
              // Textos informativos
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                    Text(subtitle, style: TextStyle(color: themeColor, fontWeight: FontWeight.w600, fontSize: 13)),
                    const SizedBox(height: 5),
                    Text(desc, style: const TextStyle(color: Colors.grey, fontSize: 11), maxLines: 2, overflow: TextOverflow.ellipsis),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: Colors.grey[600]), // Flecha indicadora de acción
            ],
          ),
        ),
      ),
    );
  }
}