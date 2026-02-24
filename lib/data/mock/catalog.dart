import 'package:flutter/material.dart';

import '../models/product.dart';

/// Catálogos mock (demo) que antes estaban en `data.dart`.
/// Si luego los traes del backend, este archivo se puede borrar sin dolor.
class Catalogs {
  static final List<Product> catalogoDiario = [
    const Product(
      id: 1,
      name: 'Pienso Premium (Diario)',
      price: 24.99,
      icon: Icons.pets,
      isPrescription: false,
    ),
    const Product(
      id: 2,
      name: 'Snack Dental',
      price: 7.50,
      icon: Icons.restaurant,
      isPrescription: false,
    ),
    const Product(
      id: 3,
      name: 'Suplemento Omega 3',
      price: 14.90,
      icon: Icons.science,
      isPrescription: false,
    ),
  ];

  static final List<Product> catalogoVet = [
    const Product(
      id: 101,
      name: 'Antiparasitario (Vet)',
      price: 19.95,
      icon: Icons.vaccines,
      isPrescription: true,
    ),
    const Product(
      id: 102,
      name: 'Medicamento Recetado',
      price: 12.30,
      icon: Icons.medication,
      isPrescription: true,
    ),
    const Product(
      id: 103,
      name: 'Producto Clínico',
      price: 9.80,
      icon: Icons.local_hospital,
      isPrescription: true,
    ),
  ];
}