import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_application_1/data.dart';

class ApiService {
  // ¡IP ACTUALIZADA! Apunta a tu ordenador en la red WiFi
  final String baseUrl = "http://192.168.1.104/BIO-SCAN"; 

  // --- OBTENER INGREDIENTES ---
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
    } catch (e) { return {"status": "error", "message": "Error de conexión: $e"}; }
  }

  // --- GUARDAR PERFIL (Perro, Gato o Hurón) ---
  Future<Map<String, dynamic>> savePetProfile(Map<String, dynamic> petData, String species, int idUser) async {
    String endpoint = "save_perro.php";
    if (species.toLowerCase() == 'gato') endpoint = "save_gato.php";
    if (species.toLowerCase() == 'huron') endpoint = "save_huron.php";

    // AÑADIMOS EL ID AL JSON QUE SE ENVÍA
    petData['id_user'] = idUser;

    try {
      final response = await http.post(
        Uri.parse("$baseUrl/$endpoint"),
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
}