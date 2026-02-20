import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_application_1/data.dart';

class ApiService {
  // Asegúrate de que esta IP es la correcta de tu máquina hoy
  final String baseUrl = "http://192.168.1.106/BIO-SCAN"; 

  // --- OBTENER INGREDIENTES PARA EL E-COMMERCE ---
  Future<List<Product>> getProductos() async {
    try {
      final response = await http.get(Uri.parse("$baseUrl/get_ingredientes.php"));
      if (response.statusCode == 200) {
        List<dynamic> body = jsonDecode(utf8.decode(response.bodyBytes));
        return body.map((dynamic item) => Product.fromJson(item)).toList();
      }
      return [];
    } catch (e) { return []; }
  }

  // --- OBTENER INGREDIENTES PARA CONSTRUCTOR BARF ---
  Future<List<dynamic>> getIngredientesBarf() async {
    try {
      final response = await http.get(Uri.parse("$baseUrl/get_ingredientes.php"));
      if (response.statusCode == 200) {
        return jsonDecode(utf8.decode(response.bodyBytes));
      }
      return [];
    } catch (e) { return []; }
  }

  // --- REGISTRO DE USUARIO ---
  Future<Map<String, dynamic>> registerUser(
      String nombre, String email, String password, String dni, 
      {String apellido1 = '-', String apellido2 = '-'}) async {
    try {
      final response = await http.post(
        Uri.parse("$baseUrl/save_user.php"),
        headers: {"Content-Type": "application/json; charset=UTF-8"},
        body: jsonEncode({
          "nombre": nombre, "email": email, "password": password, 
          "dni": dni, "apellido_1": apellido1, "apellido_2": apellido2
        }),
      );
      return jsonDecode(utf8.decode(response.bodyBytes));
    } catch (e) { 
      return {"status": "error", "message": "Error de conexión"}; 
    }
  }

  // --- RECUPERAR CONTRASEÑA ---
  Future<Map<String, dynamic>> recoverPassword(String email) async {
    try {
      final response = await http.post(
        Uri.parse("$baseUrl/recover_password.php"),
        headers: {"Content-Type": "application/json; charset=UTF-8"},
        body: jsonEncode({"email": email}),
      );
      return jsonDecode(utf8.decode(response.bodyBytes));
    } catch (e) {
      return {"status": "error", "message": "Error de conexión con el servidor"};
    }
  }

  // --- CAMBIAR CONTRASEÑA (DESDE CONFIGURACIÓN) ---
  Future<Map<String, dynamic>> changePassword(int userId, String currentPass, String newPass) async {
    try {
      final response = await http.post(
        Uri.parse("$baseUrl/change_password.php"),
        headers: {"Content-Type": "application/json; charset=UTF-8"},
        body: jsonEncode({
          "id_user": userId,
          "current_password": currentPass,
          "new_password": newPass
        }),
      );
      return jsonDecode(utf8.decode(response.bodyBytes));
    } catch (e) {
      return {"status": "error", "message": "Fallo de conexión al cambiar contraseña"};
    }
  }

  // --- GUARDAR PERFIL ---
  Future<Map<String, dynamic>> savePetProfile(Map<String, dynamic> petData, String species, int idUser) async {
    petData['id_user'] = idUser;
    petData['especie'] = species.toLowerCase(); 

    try {
      final response = await http.post(
        Uri.parse("$baseUrl/save_animal.php"), 
        headers: {"Content-Type": "application/json; charset=UTF-8"},
        body: jsonEncode(petData), 
      );
      return jsonDecode(utf8.decode(response.bodyBytes));
    } catch (e) { 
      return {"status": "error", "message": "Fallo al conectar con $baseUrl"}; 
    } 
  }

  // --- OBTENER PACIENTES ---
  Future<List<dynamic>> getPerrosPorUsuario(int idUser) async {
    try {
      final response = await http.get(Uri.parse("$baseUrl/get_animales.php?id_user=$idUser"));
      if (response.statusCode == 200) {
        final Map<String, dynamic> body = jsonDecode(utf8.decode(response.bodyBytes));
        return body['status'] == 'success' ? body['data'] : [];
      }
      return [];
    } catch (e) { return []; }
  }

  // --- GUARDAR DIETA BARF (CON NOMBRE DE DIETA) ---
  Future<Map<String, dynamic>> saveDietaBarf(int idAnimal, String nombreDieta, List<Map<String, dynamic>> items) async {
    try {
      final response = await http.post(
        Uri.parse("$baseUrl/save_dieta.php"),
        headers: {"Content-Type": "application/json; charset=UTF-8"},
        body: jsonEncode({
          "id_animal": idAnimal,
          "nombre": nombreDieta, // SE ENVÍA EL NOMBRE
          "items": items,
        }),
      );
      return jsonDecode(utf8.decode(response.bodyBytes));
    } catch (e) {
      return {"status": "error", "message": "Fallo de conexión al guardar dieta"};
    }
  }

  // --- LOGIN ---
  Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse("$baseUrl/login.php"),
        headers: {"Content-Type": "application/json; charset=UTF-8"},
        body: jsonEncode({"email": email, "password": password}),
      );
      return jsonDecode(utf8.decode(response.bodyBytes));
    } catch (e) {
      return {"status": "error", "message": "Error de conexión"};
    }
  }

  Future<List<Map<String, dynamic>>> getDietaAnimal(int idAnimal) async {
    try {
      final response = await http.get(Uri.parse("$baseUrl/get_dieta.php?id_animal=$idAnimal"));
      if (response.statusCode == 200) {
        final body = jsonDecode(utf8.decode(response.bodyBytes));
        if (body['status'] == 'success') {
          return List<Map<String, dynamic>>.from(body['data']);
        }
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  Future<Map<String, dynamic>> updatePetProfile(Map<String, dynamic> petData) async {
    try {
      final response = await http.post(
        Uri.parse("$baseUrl/update_animal.php"), 
        headers: {"Content-Type": "application/json; charset=UTF-8"},
        body: jsonEncode(petData), 
      );
      return jsonDecode(utf8.decode(response.bodyBytes));
    } catch (e) { 
      return {"status": "error", "message": "Fallo de conexión"}; 
    } 
  }

  // --- ELIMINAR MASCOTA ---
  Future<Map<String, dynamic>> deletePet(int idAnimal) async {
    try {
      final response = await http.post(
        Uri.parse("$baseUrl/delete_animal.php"), 
        headers: {"Content-Type": "application/json; charset=UTF-8"},
        body: jsonEncode({"id_animal": idAnimal}), 
      );
      return jsonDecode(utf8.decode(response.bodyBytes));
    } catch (e) { 
      return {"status": "error", "message": "Fallo de conexión al eliminar"}; 
    } 
  }
}