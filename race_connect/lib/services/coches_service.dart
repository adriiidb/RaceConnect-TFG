import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:race_connect/models/coche.dart';

class CochesService {
  static const _baseUrl = 'https://raceconect-tfg-backend.onrender.com/api';

  static Future<List<Coche>> getCochesClub(int clubId) async {
    final response = await http.get(Uri.parse('$_baseUrl/coches/clubId/$clubId'));
    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => Coche.fromJson(json)).toList();
    }
    throw Exception('Error al cargar coches (${response.statusCode})');
  }

  static Future<Coche> createCoche({
    required Coche coche,
  }) async {
    print('Creando coche: ${coche.marca} ${coche.modelo} (${coche.numero})');
    final response = await http.post(
      Uri.parse('$_baseUrl/coches/crear'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'clubId':         coche.clubId,
        'marca':           coche.marca,
        'modelo':          coche.modelo,
        'numero':          coche.numero,
        'color':           coche.color,
        'caracteristicas': coche.caracteristicas,
        'iconoUrl':         coche.iconoUrl,
      }),
    );
    if (response.statusCode == 200 || response.statusCode == 201) {
      return Coche.fromJson(jsonDecode(response.body));
    }
    throw Exception('Error al crear coche (${response.statusCode})');
  }

  static Future<Coche> updateCoche({
    required Coche coche,
  }) async {
    final response = await http.put(
      Uri.parse('$_baseUrl/coches/actualizar/${coche.id}'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'clubId':         coche.clubId,
        'marca':           coche.marca,
        'modelo':          coche.modelo,
        'numero':          coche.numero,
        'color':           coche.color,
        'caracteristicas': coche.caracteristicas,
        'iconoUrl':         coche.iconoUrl,
      }),
    );
    if (response.statusCode == 200) {
      return Coche.fromJson(jsonDecode(response.body));
    }
    throw Exception('Error al actualizar coche (${response.statusCode})');
  }

  static Future<void> deleteCoche({
    required Coche coche
  }) async {
    final response = await http.delete(Uri.parse('$_baseUrl/coches/eliminar/${coche.id}'));
    if (response.statusCode != 200 && response.statusCode != 204) {
      throw Exception('Error al eliminar coche (${response.statusCode})');
    }
  }
}