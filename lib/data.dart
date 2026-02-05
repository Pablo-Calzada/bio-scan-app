import 'package:flutter/material.dart';

// --- MODELO DE DATOS ---
class Product {
  final String name, description;
  final double price;
  final IconData icon;
  final bool isPrescription;
  
  const Product({
    required this.name, 
    required this.description, 
    required this.price, 
    required this.icon, 
    this.isPrescription = false
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      name: json['nombre'] ?? 'Sin nombre', 
      description: json['descripcion'] ?? '',
      price: double.tryParse(json['precio'].toString()) ?? 0.0, 
      icon: Icons.pets, // Icono por defecto (porque la BD no envía iconos)
      isPrescription: json['es_receta'] == true || json['es_receta'] == 1,
    );
  }
}

// --- VARIABLES GLOBALES ---
List<Product> globalCart = []; 

// --- CATÁLOGOS LOCALES
final List<Product> catalogoDiario = [
  const Product(name: "Pollo & Arroz", description: "Proteína Premium.", price: 45.99, icon: Icons.rice_bowl),
  const Product(name: "Salmón Gold", description: "Omega 3 Superior.", price: 52.50, icon: Icons.set_meal),
  const Product(name: "Pavo Light", description: "Control de peso.", price: 48.00, icon: Icons.scale),
];

final List<Product> catalogoVet = [
  const Product(name: "Gastro Intestinal", description: "Alta digestibilidad.", price: 65.00, icon: Icons.medical_services, isPrescription: true),
  const Product(name: "Renal Support", description: "Cuidado renal.", price: 68.50, icon: Icons.water_drop, isPrescription: true),
];