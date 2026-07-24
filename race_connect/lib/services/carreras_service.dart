import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:race_connect/models/carrera.dart';

class CarrerasService {
  static const _baseUrl = 'https://raceconect-tfg-backend.onrender.com/api';

  static Future<List<Carrera>> getCarrerasClub(int clubId) async {
    final response = await http.get(
      Uri.parse('$_baseUrl/carreras/clubId/$clubId'),
    );
    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => Carrera.fromJson(json)).toList();
    }
    throw Exception('Error al cargar carreras (${response.statusCode})');
  }

  static Future<Carrera> createCarrera({
    required Carrera carrera,
  }) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/carreras/crear'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'clubId':     carrera.clubId,
        'nombre':     carrera.nombre,
        'fecha':      carrera.fecha.toIso8601String(),
        'tipo':       carrera.tipo,
        'estado':     carrera.estado,
        'numVueltas': carrera.numVueltas,
        'circuitoId':   carrera.circuito?.id,
      }),
    );
    if (response.statusCode == 200 || response.statusCode == 201) {
      return Carrera.fromJson(jsonDecode(response.body));
    }
    throw Exception('Error al crear carrera (${response.statusCode})');
  }

  static Future<Carrera> updateCarrera({
    required Carrera carrera,
  }) async {
    final response = await http.put(
      Uri.parse('$_baseUrl/carreras/actualizar/${carrera.id}'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'clubId':     carrera.clubId,
        'nombre':     carrera.nombre,
        'fecha':      carrera.fecha.toIso8601String(),
        'tipo':       carrera.tipo,
        'estado':     carrera.estado,
        'numVueltas': carrera.numVueltas,
        'circuitoId':   carrera.circuito?.id,
      }),
    );
    if (response.statusCode == 200) {
      return Carrera.fromJson(jsonDecode(response.body));
    }
    throw Exception('Error al actualizar carrera (${response.statusCode})');
  }

  static Future<Carrera> updateEstadoCarrera({
    required int carreraId,
    required String estado,
  }) async {
    final response = await http.put(
      Uri.parse('$_baseUrl/carreras/cambiar-estado/${carreraId}'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'estadoCarrera': estado,
      }),
    );
    if (response.statusCode == 200) {
      return Carrera.fromJson(jsonDecode(response.body));
    }
    throw Exception('Error al actualizar carrera (${response.statusCode})');
  }

  static Future<void> deleteCarrera(Carrera carrera) async {
    final response = await http.delete(
      Uri.parse('$_baseUrl/carreras/eliminar/${carrera.id}'),
    );
    if (response.statusCode != 200 && response.statusCode != 204) {
      throw Exception('Error al eliminar carrera (${response.statusCode})');
    }
  }
}