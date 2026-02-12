import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_application_1/data.dart';

class ApiService {
  final String baseUrl = "http://127.0.0.1/BIO-SCAN"; 

  // Obtener productos (Ingredientes)
  Future<List<Product>> getProductos() async {
    try {
      final response = await http.get(Uri.parse("$baseUrl/get_ingredientes.php"));

      if (response.statusCode == 200) {
        // Decodificamos la respuesta con UTF-8 para evitar errores en nombres de ingredientes
        List<dynamic> body = jsonDecode(utf8.decode(response.bodyBytes));
        return body.map((dynamic item) => Product.fromJson(item)).toList();
      } else {
        throw Exception('Error del servidor: ${response.statusCode}');
      }
    } catch (e) {
      print("Error obteniendo productos: $e");
      return []; 
    }
  }

  // Registrar usuario con soporte completo de UTF-8 y apellidos
  Future<Map<String, dynamic>> registerUser(
      String nombre, String email, String password, String dni, 
      {String apellido1 = '-', String apellido2 = '-'}) async {
    try {
      final response = await http.post(
        Uri.parse("$baseUrl/save_user.php"),
        headers: {
          // Indicamos que el contenido es UTF-8
          "Content-Type": "application/json; charset=UTF-8",
          "Accept": "application/json",
        },
        body: jsonEncode({
          "nombre": nombre,
          "apellido_1": apellido1,
          "apellido_2": apellido2,
          "email": email,
          "password": password,
          "dni": dni
        }),
      );

      // Decodificamos la respuesta también en UTF-8
      return jsonDecode(utf8.decode(response.bodyBytes));
    } catch (e) {
      return {"status": "error", "message": "Fallo de conexión: $e"};
    }
  }
}