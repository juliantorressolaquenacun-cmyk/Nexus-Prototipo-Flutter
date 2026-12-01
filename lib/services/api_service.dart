import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/conexion.dart';
import '../models/datos_app.dart';
import '../models/elemento.dart';
import '../models/rutina.dart';

class ApiService {
  // Si usas Emulador Android cambia 127.0.0.1 por 10.0.2.2
  static const String baseUrl = 'http://127.0.0.1:8000/api';

  String? token;
  String? nombreUsuario;
  String? correoUsuario;

  Map<String, String> get _headers => {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      };

  Future<String?> login(String email, String password) async {
    try {
      final res = await http.post(
        Uri.parse('$baseUrl/login'),
        headers: _headers,
        body: jsonEncode({'email': email, 'password': password}),
      );
      final data = jsonDecode(res.body);
      if (res.statusCode == 200) {
        token = data['token'];
        nombreUsuario = data['usuario']['name'];
        correoUsuario = data['usuario']['email'];
        return null;
      }
      return data['mensaje'] ?? 'No se pudo iniciar sesión';
    } catch (_) {
      return 'No hay conexión con el servidor Laravel';
    }
  }

  Future<String?> registrar(String name, String email, String password) async {
    try {
      final res = await http.post(
        Uri.parse('$baseUrl/register'),
        headers: _headers,
        body: jsonEncode({'name': name, 'email': email, 'password': password}),
      );
      final data = jsonDecode(res.body);
      if (res.statusCode == 201 || res.statusCode == 200) {
        token = data['token'];
        nombreUsuario = data['usuario']['name'];
        correoUsuario = data['usuario']['email'];
        return null;
      }
      return data['message'] ?? data['mensaje'] ?? 'Error al registrar';
    } catch (_) {
      return 'No hay conexión con el servidor Laravel';
    }
  }

  Future<String?> enviarCodigoCorreo(String email) async {
    try {
      final res = await http.post(
        Uri.parse('$baseUrl/forgot-password'),
        headers: _headers,
        body: jsonEncode({'email': email}),
      );
      final data = jsonDecode(res.body);
      if (res.statusCode == 200) return null;
      return data['mensaje'] ?? 'Error al enviar el código';
    } catch (_) {
      return 'No hay conexión con el servidor Laravel';
    }
  }

  Future<String?> restablecerContrasena(
    String email,
    String codigo,
    String password,
  ) async {
    try {
      final res = await http.post(
        Uri.parse('$baseUrl/reset-password'),
        headers: _headers,
        body: jsonEncode({
          'email': email,
          'codigo': codigo,
          'password': password,
        }),
      );
      final data = jsonDecode(res.body);
      if (res.statusCode == 200) return null;
      return data['mensaje'] ?? 'Código inválido';
    } catch (_) {
      return 'No hay conexión con el servidor Laravel';
    }
  }

  Future<void> cargarMapa(DatosApp datos) async {
    final res = await http.get(Uri.parse('$baseUrl/mapa'), headers: _headers);
    if (res.statusCode != 200) return;

    final data = jsonDecode(res.body);
    datos.elementos
      ..clear()
      ..addAll(
        (data['elementos'] as List).map((e) => ElementoMapa.fromJson(e)),
      );
    datos.conexiones
      ..clear()
      ..addAll(
        (data['conexiones'] as List).map((c) => ConexionMapa.fromJson(c)),
      );
    datos.rutinas
      ..clear()
      ..addAll(
        (data['rutinas'] as List).map((r) => Rutina.fromJson(r)),
      );
  }

  Future<ElementoMapa?> crearElemento(ElementoMapa elemento) async {
    final res = await http.post(
      Uri.parse('$baseUrl/elementos'),
      headers: _headers,
      body: jsonEncode(elemento.toJson()),
    );
    if (res.statusCode == 201 || res.statusCode == 200) {
      return ElementoMapa.fromJson(jsonDecode(res.body));
    }
    return null;
  }

  Future<void> actualizarElemento(ElementoMapa elemento) async {
    await http.put(
      Uri.parse('$baseUrl/elementos/${elemento.id}'),
      headers: _headers,
      body: jsonEncode(elemento.toJson()),
    );
  }

  Future<void> eliminarElemento(String id) async {
    await http.delete(Uri.parse('$baseUrl/elementos/$id'), headers: _headers);
  }

  Future<void> limpiarMapa() async {
    await http.delete(Uri.parse('$baseUrl/mapa/limpiar'), headers: _headers);
  }

  Future<ConexionMapa?> crearConexion(String desdeId, String hastaId) async {
    final res = await http.post(
      Uri.parse('$baseUrl/conexiones'),
      headers: _headers,
      body: jsonEncode({'desde_id': desdeId, 'hasta_id': hastaId}),
    );
    if (res.statusCode == 201 || res.statusCode == 200) {
      return ConexionMapa.fromJson(jsonDecode(res.body));
    }
    return null;
  }

  Future<void> eliminarConexion(String id) async {
    await http.delete(Uri.parse('$baseUrl/conexiones/$id'), headers: _headers);
  }

  Future<Rutina?> crearRutina(Rutina rutina) async {
    final res = await http.post(
      Uri.parse('$baseUrl/rutinas'),
      headers: _headers,
      body: jsonEncode(rutina.toJson()),
    );
    if (res.statusCode == 201 || res.statusCode == 200) {
      return Rutina.fromJson(jsonDecode(res.body));
    }
    return null;
  }

  Future<void> actualizarRutina(Rutina rutina) async {
    await http.put(
      Uri.parse('$baseUrl/rutinas/${rutina.id}'),
      headers: _headers,
      body: jsonEncode(rutina.toJson()),
    );
  }

  Future<void> eliminarRutina(String id) async {
    await http.delete(Uri.parse('$baseUrl/rutinas/$id'), headers: _headers);
  }

  void cerrarSesion(DatosApp datos) {
    token = null;
    nombreUsuario = null;
    correoUsuario = null;
    datos.elementos.clear();
    datos.conexiones.clear();
    datos.rutinas.clear();
  }
}