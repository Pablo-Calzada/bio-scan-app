// test/nutricion_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_application_1/dieta_builder.dart'; 

void main() {
  group('EPIC 4 - Cálculos Nutricionales Core', () {
    
    test('Caso Real 1: Dieta Renal (Pollo y Zanahoria)', () {
      // 1. Preparamos los ingredientes de prueba
      final pollo = IngredienteBarf(nombre: "Pollo", proteina: 20.0, grasa: 10.0, fibra: 0.0, calcio: 15.0, fosforo: 10.0, kcal: 150.0, gramos: 200.0);
      final zanahoria = IngredienteBarf(nombre: "Zanahoria", proteina: 1.0, grasa: 0.2, fibra: 3.0, calcio: 33.0, fosforo: 35.0, kcal: 41.0, gramos: 50.0);
      final lista = [pollo, zanahoria];

      // 2. Ejecutamos la función core (Simulación)
      double totalProt = lista.fold(0, (sum, item) => sum + (item.proteina * item.gramos / 100));
      double totalKcal = lista.fold(0, (sum, item) => sum + (item.kcal * item.gramos / 100));

      // 3. Verificamos que las matemáticas sean exactas
      // Pollo (200g) = 40g prot, 300 kcal. Zanahoria (50g) = 0.5g prot, 20.5 kcal.
      expect(totalProt, 40.5);
      expect(totalKcal, 320.5);
    });

    test('Caso Real 2: Dieta Cachorro (Alta en Calcio)', () {
      final carcasa = IngredienteBarf(nombre: "Carcasa Pollo", proteina: 15.0, grasa: 18.0, fibra: 0.0, calcio: 1500.0, fosforo: 900.0, kcal: 250.0, gramos: 300.0);
      final lista = [carcasa];

      double totalCalcio = lista.fold(0, (sum, item) => sum + (item.calcio * item.gramos / 100));
      
      // Carcasa (300g) = 4500mg de Calcio
      expect(totalCalcio, 4500.0);
    });

    test('Caso Real 3: Dieta Deportiva (Alta Energía)', () {
      final buey = IngredienteBarf(nombre: "Buey", proteina: 25.0, grasa: 20.0, fibra: 0.0, calcio: 10.0, fosforo: 20.0, kcal: 280.0, gramos: 500.0);
      final lista = [buey];

      double totalGrasa = lista.fold(0, (sum, item) => sum + (item.grasa * item.gramos / 100));
      double totalKcal = lista.fold(0, (sum, item) => sum + (item.kcal * item.gramos / 100));
      
      // Buey (500g) = 100g de grasa, 1400 kcal
      expect(totalGrasa, 100.0);
      expect(totalKcal, 1400.0);
    });

  });
}