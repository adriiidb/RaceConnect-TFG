import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:race_connect/models/circuito.dart';

class CircuitosService {
  static const _baseUrl = 'https://raceconect-tfg-backend.onrender.com/api';

  static Future<List<Circuito>> getCircuitosClub(int clubId) async {
    final response = await http.get(Uri.parse('$_baseUrl/circuitos/clubId/$clubId'));
    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => Circuito.fromJson(json)).toList();
    }
    throw Exception('Error al cargar circuitos (${response.statusCode})');
  }

  static Future<Circuito> createCircuito({
    required Circuito circuito
  }) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/circuitos/crear'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'clubId': circuito.clubId,
        'nombre': circuito.nombre,
        'descripcion': circuito.descripcion,
        'numCarriles': circuito.carriles,
        'longitudMetros': circuito.longitud,
        'dificultad': circuito.dificultad,
        'activo': circuito.activo,
      }),
    );
    if (response.statusCode == 200 || response.statusCode == 201) {
      return Circuito.fromJson(jsonDecode(response.body));
    }
    throw Exception('Error al crear circuito (${response.statusCode})');
  }

  static Future<Circuito> updateCircuito({
    required Circuito circuito
  }) async {
    final response = await http.put(
      Uri.parse('$_baseUrl/circuitos/actualizar/${circuito.id}'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'clubId': circuito.clubId,
        'nombre': circuito.nombre,
        'descripcion': circuito.descripcion,
        'numCarriles': circuito.carriles,
        'longitudMetros': circuito.longitud,
        'dificultad': circuito.dificultad,
        'activo': circuito.activo,
      }),
    );
    if (response.statusCode == 200) {
      return Circuito.fromJson(jsonDecode(response.body));
    }
    throw Exception('Error al actualizar circuito (${response.statusCode})');
  }

  static Future<void> deleteCircuito({
    required Circuito circuito
  }) async {
    final response = await http.delete(Uri.parse('$_baseUrl/circuitos/eliminar/${circuito.id}'));
    if (response.statusCode != 200 && response.statusCode != 204) {
      throw Exception('Error al eliminar circuito (${response.statusCode})');
    }
  }
}