import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_application_1/data.dart';

class ApiService {
  final String baseUrl = "http://127.0.0.1/BIO-SCAN"; 

  // --- OBTENER INGREDIENTES ---
  Future<List<Product>> getProductos() async {
    try {
      final response = await http.get(Uri.parse("$baseUrl/get_ingredientes.php"));

      if (response.statusCode == 200) {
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

  // --- REGISTRO DE USUARIO (VETERINARIO) ---
  Future<Map<String, dynamic>> registerUser(
      String nombre, String email, String password, String dni, 
      {String apellido1 = '-', String apellido2 = '-'}) async {
    try {
      final response = await http.post(
        Uri.parse("$baseUrl/save_user.php"),
        headers: {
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

      return jsonDecode(utf8.decode(response.bodyBytes));
    } catch (e) {
      return {"status": "error", "message": "Fallo de conexión: $e"};
    }
  }

  // --- REGISTRO DE PERFIL DE MASCOTA (Perro, Gato o Hurón) ---
  Future<Map<String, dynamic>> savePetProfile(Map<String, dynamic> petData, String species) async {
    // Determinar el archivo PHP destino según la especie
    String endpoint;
    if (species.toLowerCase() == 'gato') {
      endpoint = "save_gato.php";
    } else if (species.toLowerCase() == 'huron') {
      endpoint = "save_huron.php";
    } else {
      endpoint = "save_perro.php";
    }

    try {
      final response = await http.post(
        Uri.parse("$baseUrl/$endpoint"),
        headers: {
          "Content-Type": "application/json; charset=UTF-8",
          "Accept": "application/json",
        },
        body: jsonEncode(petData), 
      );
      
      return jsonDecode(utf8.decode(response.bodyBytes));
    } catch (e) {
      return {"status": "error", "message": "Fallo al guardar $species: $e"};
    }
  }

  // --- OBTENER TODOS LOS PACIENTES DE UN VETERINARIO ---
  Future<List<dynamic>> getPerrosPorUsuario(int idUser) async {
    try {
      // Llamada GET pasando el id_user
      final response = await http.get(
        Uri.parse("$baseUrl/get_pacientes_usuario.php?id_user=$idUser"),
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> body = jsonDecode(utf8.decode(response.bodyBytes));
        
        if (body['status'] == 'success') {
          return body['data'];
        } else {
          print("Error del servidor: ${body['message']}");
          return [];
        }
      } else {
        throw Exception('Error HTTP: ${response.statusCode}');
      }
    } catch (e) {
      print("Error obteniendo pacientes: $e");
      return [];
    }
  }
}