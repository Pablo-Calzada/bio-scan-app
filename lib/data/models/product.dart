import 'package:flutter/material.dart';

class Product {
  final int id;
  final String name;
  final double price;
  final IconData icon;
  final bool isPrescription;

  const Product({
    required this.id,
    required this.name,
    required this.price,
    required this.icon,
    this.isPrescription = false,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: int.tryParse(json['id'].toString()) ?? 0,
      name: json['name'] ?? '',
      price: (json['price'] is num)
          ? (json['price'] as num).toDouble()
          : double.tryParse(json['price'].toString()) ?? 0.0,
      icon: _iconFromString(json['icon']),
      isPrescription: json['isPrescription'] == true ||
          json['isPrescription'] == 'true' ||
          json['isPrescription'] == 1,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'price': price,
      'isPrescription': isPrescription,
      // El icon no lo serializamos porque es UI
    };
  }

  // 🔹 Convertir string en icono
  static IconData _iconFromString(dynamic iconName) {
    switch (iconName) {
      case 'medication':
        return Icons.medication;
      case 'pets':
        return Icons.pets;
      case 'restaurant':
        return Icons.restaurant;
      case 'science':
        return Icons.science;
      case 'vaccines':
        return Icons.vaccines;
      case 'local_hospital':
        return Icons.local_hospital;
      default:
        return Icons.shopping_bag;
    }
  }
}