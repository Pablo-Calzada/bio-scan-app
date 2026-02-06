import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_application_1/data.dart';
// Para detectar si es Web

class ApiService {
  
  // Esta lógica elige la URL correcta automáticamente
  String get baseUrl {
  // Usamos tu IP real para que el móvil encuentre al ordenador
  return "http://192.168.1.106/api_bioscan/productos.php";
}

  Future<List<Product>> getProductos() async {
    try {
      print("🔌 Conectando a: $baseUrl"); // Esto saldrá en la consola para confirmar
      
      final response = await http.get(Uri.parse(baseUrl));

      if (response.statusCode == 200) {
        // La API nos ha respondido "OK"
        List<dynamic> body = jsonDecode(response.body);
        
        // Convertimos el JSON a objetos Product
        return body.map((dynamic item) => Product.fromJson(item)).toList();
      } else {
        throw Exception('Error del servidor: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error de conexión: $e');
    }
  }
}