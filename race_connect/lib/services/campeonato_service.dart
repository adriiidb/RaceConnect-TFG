import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:race_connect/models/campeonato.dart';

class CampeonatosService {
  static const _baseUrl = 'https://raceconect-tfg-backend.onrender.com/api';

  
  
  
  static Future<List<Campeonato>> getCampeonatosClub(int clubId) async {
    final response = await http.get(
      Uri.parse('$_baseUrl/campeonatos/clubId/$clubId'),
    );
    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => Campeonato.fromJson(json)).toList();
    }
    throw Exception('Error al cargar campeonatos (${response.statusCode})');
  }

  
  
  
  static Future<Campeonato> createCampeonato({
    required Campeonato campeonato,
  }) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/campeonatos/crear'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'clubId':      campeonato.clubId,
        'nombre':      campeonato.nombre,
        'fechaInicio': _formatDate(campeonato.fechaInicio),
        'fechaFin':    _formatDate(campeonato.fechaFin),
        'estado':      campeonato.estado,
      }),
    );
    if (response.statusCode == 200 || response.statusCode == 201) {
      return Campeonato.fromJson(jsonDecode(response.body));
    }
    throw Exception('Error al crear campeonato (${response.statusCode})');
  }

  
  
  
  static Future<Campeonato> updateCampeonato({
    required Campeonato campeonato,
  }) async {
    final response = await http.put(
      Uri.parse('$_baseUrl/campeonatos/actualizar/${campeonato.id}'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'clubId':      campeonato.clubId,
        'nombre':      campeonato.nombre,
        'fechaInicio': _formatDate(campeonato.fechaInicio),
        'fechaFin':    _formatDate(campeonato.fechaFin),
        'estado':      campeonato.estado,
      }),
    );
    if (response.statusCode == 200) {
      return Campeonato.fromJson(jsonDecode(response.body));
    }
    throw Exception('Error al actualizar campeonato (${response.statusCode})');
  }

  
  
  
  static Future<void> deleteCampeonato(Campeonato campeonato) async {
    final response = await http.delete(
      Uri.parse('$_baseUrl/campeonatos/eliminar/${campeonato.id}'),
    );
    if (response.statusCode != 200 && response.statusCode != 204) {
      throw Exception('Error al eliminar campeonato (${response.statusCode})');
    }
  }

  
  static String _formatDate(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }
}