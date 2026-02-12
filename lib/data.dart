import 'package:flutter/material.dart';

// --- MODELO DE DATOS: PRODUCTO ---
// Define la estructura de un producto nutricional en la aplicación.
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

  // Constructor Factory para convertir el JSON recibido del backend (PHP/PostgreSQL) 
  // en un objeto de tipo Product que Flutter pueda entender.
  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      // Mapea los nombres de las columnas de la BBDD a las variables de Dart
      name: json['nombre'] ?? 'Sin nombre', 
      description: json['descripcion'] ?? '',
      // Asegura que el precio sea siempre un double, incluso si viene como string
      price: double.tryParse(json['precio'].toString()) ?? 0.0, 
      icon: Icons.pets, // Icono por defecto para productos de la BBDD
      // Convierte valores booleanos o enteros (0/1) a bool de Dart
      isPrescription: json['es_receta'] == true || json['es_receta'] == 1,
    );
  }
}

// --- VARIABLES GLOBALES ---
// Lista compartida en toda la aplicación para gestionar los artículos de la cesta.
List<Product> globalCart = []; 

// --- CATÁLOGOS LOCALES (MOCK DATA) ---
// Lista de productos de mantenimiento diario (Catálogo General).
final List<Product> catalogoDiario = [
  const Product(name: "Pollo & Arroz", description: "Proteína Premium.", price: 45.99, icon: Icons.rice_bowl),
  const Product(name: "Salmón Gold", description: "Omega 3 Superior.", price: 52.50, icon: Icons.set_meal),
  const Product(name: "Pavo Light", description: "Control de peso.", price: 48.00, icon: Icons.scale),
];

// Lista de productos médicos o preventivos (Prescripción Veterinaria).
final List<Product> catalogoVet = [
  const Product(name: "Gastro Intestinal", description: "Alta digestibilidad.", price: 65.00, icon: Icons.medical_services, isPrescription: true),
  const Product(name: "Renal Support", description: "Cuidado renal.", price: 68.50, icon: Icons.water_drop, isPrescription: true),
];

// --- MODELO DE DATOS: PERFIL DE MASCOTA ---
// Almacena toda la información clínica y biográfica necesaria para el análisis Bio-Scan.
class PetProfile {
  final String raza, apetito, heces, patologia, alergiaDetalle;
  final double peso;
  final bool esterilizado;
  // Edad desglosada para mayor precisión en la ración calórica
  final int anio, mes;
  PetProfile({
    required this.raza, 
    required this.anio, 
    required this.mes, 
    required this.peso, 
    required this.esterilizado, 
    required this.apetito, 
    required this.heces, 
    required this.patologia, 
    this.alergiaDetalle = ""
  });
}