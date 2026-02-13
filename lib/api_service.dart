import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_application_1/data.dart';

class ApiService {
  final String baseUrl = "http://127.0.0.1/BIO-SCAN"; 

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

  Future<Map<String, dynamic>> registerUser(String nombre, String email, String password, String dni, {String apellido1 = '-', String apellido2 = '-'}) async {
    try {
      final response = await http.post(Uri.parse("$baseUrl/save_user.php"), headers: {"Content-Type": "application/json"}, body: jsonEncode({"nombre": nombre, "apellido_1": apellido1, "apellido_2": apellido2, "email": email, "password": password, "dni": dni}));
      return jsonDecode(utf8.decode(response.bodyBytes));
    } catch (e) { return {"status": "error", "message": "$e"}; }
  }

  Future<Map<String, dynamic>> savePetProfile(Map<String, dynamic> petData, String species) async {
    String endpoint = "save_perro.php";
    if (species.toLowerCase() == 'gato') endpoint = "save_gato.php";
    if (species.toLowerCase() == 'huron') endpoint = "save_huron.php"; // Caso hurón añadido

    try {
      final response = await http.post(Uri.parse("$baseUrl/$endpoint"), headers: {"Content-Type": "application/json"}, body: jsonEncode(petData));
      return jsonDecode(utf8.decode(response.bodyBytes));
    } catch (e) { return {"status": "error", "message": "$e"}; }
  }

  Future<List<dynamic>> getPerrosPorUsuario(int idUser) async {
    try {
      final response = await http.get(Uri.parse("$baseUrl/get_perros_usuario.php?id_user=$idUser"));
      if (response.statusCode == 200) {
        final Map<String, dynamic> body = jsonDecode(utf8.decode(response.bodyBytes));
        return body['status'] == 'success' ? body['data'] : [];
      }
      return [];
    } catch (e) { return []; }
  }
}