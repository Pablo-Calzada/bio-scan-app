import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  final String baseUrl = const String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://127.0.0.1:8000/api/v1',
  );

  static const Duration _timeout = Duration(seconds: 20);

  // =====================================================
  // AUTH
  // =====================================================

  Future<Map<String, dynamic>> login(String email, String password) async {
    return _postJson(
      'login',
      body: {
        'email': email.trim(),
        'password': password,
      },
    );
  }

  /// ✅ Registro REAL (Laravel): POST /api/v1/register
  /// IMPORTANTE: En tu BD 'usuarios', apellido_1 y apellido_2 son NOT NULL,
  /// así que aquí los hacemos obligatorios y los enviamos siempre.
  Future<Map<String, dynamic>> register({
    required String dni,
    required String nombre,
    required String apellido1,
    required String apellido2,
    required String email,
    required String password,
  }) async {
    return _postJson(
      'register',
      body: {
        'dni': dni.trim(),
        'nombre': nombre.trim(),
        'apellido_1': apellido1.trim(),
        'apellido_2': apellido2.trim(),
        'email': email.trim(),
        'password': password,
      },
    );
  }

  /// (Aún no implementado en tu API)
  Future<Map<String, dynamic>> recoverPassword(String email) async {
    return {
      'status': 'error',
      'message': 'Recuperación de contraseña no implementada en la API Laravel.',
    };
  }

  // =====================================================
  // ANIMALES
  // =====================================================

  Future<Map<String, dynamic>> getMyPets({required dynamic userId}) async {
    final res = await _get('animales', query: {'id_user': '$userId'});

    if ((res['status'] ?? '') == 'success' && res['animales'] is List) {
      return {'status': 'success', 'data': res['animales']};
    }
    return res;
  }

  Future<Map<String, dynamic>> createPet({
    required dynamic userId,
    required String name,
    required String species,
    String? breed,
    String? age,
    String? weight,
  }) async {
    final body = <String, dynamic>{
      'id_user': int.tryParse('$userId') ?? userId,
      'nombre': name,
      'especie': species,
    };

    if (breed != null && breed.trim().isNotEmpty) {
      body['raza'] = breed.trim();
    }

    final w = double.tryParse((weight ?? '').replaceAll(',', '.'));
    if (w != null) {
      body['peso_kg'] = w;
    }

    return _postJson('animales', body: body);
  }

  // =====================================================
  // DIETAS (si las usas)
  // =====================================================

  Future<Map<String, dynamic>> getDietas({required dynamic animalId}) async {
    return _get('dietas', query: {'id_animal': '$animalId'});
  }

  Future<Map<String, dynamic>> createDieta({
    required dynamic animalId,
    required String nombre,
    String? descripcion,
  }) async {
    final body = <String, dynamic>{
      'id_animal': int.tryParse('$animalId') ?? animalId,
      'nombre': nombre,
    };
    if (descripcion != null && descripcion.trim().isNotEmpty) {
      body['descripcion'] = descripcion.trim();
    }
    return _postJson('dietas', body: body);
  }

  Future<Map<String, dynamic>> addDietaItem({
    required dynamic dietaId,
    required String ingrediente,
    required num gramos,
  }) async {
    return _postJson(
      'dietas/$dietaId/items',
      body: {
        'ingrediente': ingrediente,
        'gramos': gramos,
      },
    );
  }

  // =====================================================
  // HTTP helpers
  // =====================================================

  Uri _uri(String path, {Map<String, String>? query}) {
    final cleanedBase =
        baseUrl.endsWith('/') ? baseUrl.substring(0, baseUrl.length - 1) : baseUrl;
    final cleanedPath = path.startsWith('/') ? path.substring(1) : path;
    final full = '$cleanedBase/$cleanedPath';
    return Uri.parse(full).replace(queryParameters: query);
  }

  Future<Map<String, dynamic>> _get(
    String path, {
    Map<String, String>? query,
  }) async {
    try {
      final res = await http.get(_uri(path, query: query)).timeout(_timeout);
      return _decodeResponse(res);
    } catch (e) {
      return _error('Error de red (GET): $e');
    }
  }

  Future<Map<String, dynamic>> _postJson(
    String path, {
    required Map<String, dynamic> body,
    Map<String, String>? headers,
  }) async {
    try {
      final res = await http
          .post(
            _uri(path),
            headers: {
              'Content-Type': 'application/json; charset=UTF-8',
              ...(headers ?? {}),
            },
            body: jsonEncode(body),
          )
          .timeout(_timeout);

      return _decodeResponse(res);
    } catch (e) {
      return _error('Error de red (POST): $e');
    }
  }

  Map<String, dynamic> _decodeResponse(http.Response res) {
    final raw = res.body.trim();

    if (res.statusCode < 200 || res.statusCode >= 300) {
      final parsed = _tryParseJson(raw);
      if (parsed != null) {
        return _normalize(parsed, fallbackMessage: 'Error HTTP ${res.statusCode}');
      }
      return _error('Error HTTP ${res.statusCode}: ${_short(raw)}');
    }

    final parsed = _tryParseJson(raw);
    if (parsed == null) {
      return _error('Respuesta no válida del servidor: ${_short(raw)}');
    }

    return _normalize(parsed);
  }

  Map<String, dynamic> _normalize(
    Map<String, dynamic> data, {
    String? fallbackMessage,
  }) {
    if (!data.containsKey('status')) {
      data['status'] = 'success';
    }

    final status = (data['status'] ?? '').toString();
    if (status != 'success' && !data.containsKey('message')) {
      data['message'] = fallbackMessage ?? 'Error desconocido';
    }

    return data;
  }

  Map<String, dynamic>? _tryParseJson(String raw) {
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) return decoded;
      if (decoded is List) return {'status': 'success', 'data': decoded};
      return null;
    } catch (_) {
      return null;
    }
  }

  Map<String, dynamic> _error(String message) {
    return {
      'status': 'error',
      'message': message,
    };
  }

  String _short(String s) {
    if (s.length <= 180) return s;
    return '${s.substring(0, 180)}...';
  }
}