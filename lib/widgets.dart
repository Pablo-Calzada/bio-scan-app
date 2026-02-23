import 'package:flutter/material.dart';
import 'package:flutter_application_1/screens.dart';
import 'package:flutter_application_1/main.dart'; // Para limpiar la mascota activa
import 'package:shared_preferences/shared_preferences.dart'; // Para el cierre de sesión

// --- CONSTANTES DE DISEÑO ---
const kGold = Color(0xFFD4AF37); // Dorado corporativo
const kCardBg = Color(0xFF1E1E1E); // Fondo gris oscuro para tarjetas y contenedores

// --- WIDGETS ESTRUCTURALES ---
class BioScanAppBar extends StatelessWidget implements PreferredSizeWidget {
  final bool showSearch;
  final bool showBack;
  final int userId;      
  final String userName;  

  const BioScanAppBar({
    super.key, 
    this.showSearch = false, 
    this.showBack = false,
    required this.userId, 
    required this.userName
  });
  
  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
  
  @override
  Widget build(BuildContext context) {
    return AppBar(
      leadingWidth: showBack ? 100 : 56,
      leading: showBack 
        ? Row(
            mainAxisAlignment: MainAxisAlignment.start, 
            children: [
              // 1. MENÚ HAMBURGUESA (Primero, pegado al borde)
              Builder(
                builder: (context) => IconButton(
                  icon: const Icon(Icons.menu, color: kGold), 
                  onPressed: () => Scaffold.of(context).openDrawer()
                )
              ),
              // 2. FLECHA DE RETROCESO (Después)
              IconButton(
                icon: const Icon(Icons.arrow_back, color: kGold), 
                onPressed: () {
                  activePetNotifier.value = null; 
                  Navigator.pop(context);
                }
              ),
            ],
          )
        : null, 
        
      title: GestureDetector(
        onTap: () {
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (context) => HomePage(userId: userId, userName: userName)), 
            (route) => false,
          );
        },
        child: const Text('BIO-SCAN', style: TextStyle(color: kGold, fontWeight: FontWeight.bold, letterSpacing: 1)),
      ),
      centerTitle: true,
      iconTheme: const IconThemeData(color: kGold),
      backgroundColor: Colors.black,
      actions: showSearch 
        ? [IconButton(icon: const Icon(Icons.search), onPressed: () {})] 
        : null,
    );
  }
}

class BioScanDrawer extends StatelessWidget {
  final int userId;      
  final String userName;

  const BioScanDrawer({super.key, required this.userId, required this.userName});
  
  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: const Color(0xFF121212),
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          UserAccountsDrawerHeader(
            decoration: const BoxDecoration(color: Colors.black),
            accountName: Text(userName, style: const TextStyle(color: kGold, fontWeight: FontWeight.bold)), 
            accountEmail: Text("ID: $userId • En línea", style: const TextStyle(color: Colors.grey)), 
            currentAccountPicture: const CircleAvatar(
              backgroundColor: kGold, 
              child: Icon(Icons.person, color: Colors.black)
            ),
          ),
          _item(context, Icons.pets, "Mis Mascotas", () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (c) => HomePage(userId: userId, userName: userName)))),
          _item(context, Icons.add_circle_outline, "Añadir Mascota", () => Navigator.push(context, MaterialPageRoute(builder: (c) => AnalisisVetPage(idUsuario: userId, userName: userName)))),
          _item(context, Icons.calculate, "Calculadora General", () => Navigator.push(context, MaterialPageRoute(builder: (c) => FormularioPage(userId: userId, userName: userName)))),
          const Divider(color: Colors.grey),
          _item(context, Icons.settings, "Configuración", () => Navigator.push(context, MaterialPageRoute(builder: (c) => SettingsPage(userId: userId)))),
          _item(context, Icons.headset_mic, "Soporte", () => Navigator.push(context, MaterialPageRoute(builder: (c) => const SupportPage()))),
          const Divider(color: Colors.grey),
          
          // --- LÓGICA DE CIERRE DE SESIÓN ACTUALIZADA ---
          _item(context, Icons.logout, "Cerrar Sesión", () async {
            final prefs = await SharedPreferences.getInstance();
            await prefs.clear(); // Borra los datos guardados de sesión
            activePetNotifier.value = null; // Limpia la mascota activa
            
            // Navega al login eliminando el historial para no poder volver atrás
            Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (c) => const LoginPage()), (route) => false);
          }),
        ],
      ),
    );
  }

  Widget _item(BuildContext ctx, IconData icon, String text, VoidCallback tap) => 
      ListTile(
        leading: Icon(icon, color: kGold), 
        title: Text(text, style: const TextStyle(color: Colors.white)), 
        onTap: tap
      );
}

// --- COMPONENTES DE INTERFAZ (CARDS) ---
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
          FittedBox(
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
          color: kGold, 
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

class HistoryItem extends StatelessWidget {
  final String title, date, fileType;
  final bool isGood; 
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

class MenuOptionCard extends StatelessWidget {
  final String title, subtitle, desc;
  final IconData icon;
  final bool isWide; 
  final bool isMedical; 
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
              color: isMedical ? Colors.redAccent.withOpacity(0.5) : kGold.withOpacity(0.3),
              width: isMedical ? 2 : 1
            ),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: themeColor.withOpacity(0.1), borderRadius: BorderRadius.circular(15)),
                child: Icon(icon, size: 30, color: themeColor),
              ),
              const SizedBox(width: 15),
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
              Icon(Icons.chevron_right, color: Colors.grey[600]), 
            ],
          ),
        ),
      ),
    );
  }
}