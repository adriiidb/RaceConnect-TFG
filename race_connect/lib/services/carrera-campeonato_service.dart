import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:race_connect/models/carrera-campeonato.dart';

class CarreraCampeonatoService {
  static const _baseUrl = 'https://raceconect-tfg-backend.onrender.com/api';

  
  static Future<void> crearCarreraCampeonato({
    required CarreraCampeonato carreraCampeonato,
  }) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/carreras-campeonatos/crear'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'campeonatoId': carreraCampeonato.campeonatoId,
        'carreraId': carreraCampeonato.carreraId,
        'orden': carreraCampeonato.orden,
      }),
    );
    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception(
          'Error al guardar relación carrera-campeonato (${response.statusCode})');
    }
  }

  static Future<void> eliminarPorCampeonato(int campeonatoId) async {
    final response = await http.delete(
      Uri.parse('$_baseUrl/carreras-campeonatos/eliminar/$campeonatoId'),
    );

    if (response.statusCode == 404) {
      return;
    }

    if (response.statusCode != 200 && response.statusCode != 204) {
      throw Exception(
        'Error al eliminar relaciones del campeonato (${response.statusCode})',
      );
    }
  }

}