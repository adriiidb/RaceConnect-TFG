import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:race_connect/models/participacion-carrera.dart';

class ParticipacionService {
  static const _baseUrl = 'https://raceconect-tfg-backend.onrender.com/api';

  static String _fmtDur(Duration d) {
    final h = d.inHours.toString().padLeft(2, '0');
    final min = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final sec = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    final ms = (d.inMilliseconds.remainder(1000)).toString().padLeft(3, '0');
    print('Formateando duración: $d -> $h:$min:$sec.$ms');
    return '$h:$min:$sec.$ms';
  }

  
  static Future<void> guardarParticipacion({
    required int carreraId,
    required int jugadorId,
    required int? cocheId,
    required int posicion,
    required Duration tiempoTotal,
    required Duration? mejorVuelta,
    required int vueltasCompletadas,
    required bool descalificado,
    String notas = '',
  }) async {
    print('Guardando participación: carreraId=$carreraId, jugadorId=$jugadorId, cocheId=$cocheId, posicion=$posicion, tiempoTotal=$tiempoTotal, mejorVuelta=$mejorVuelta, vueltasCompletadas=$vueltasCompletadas, descalificado=$descalificado, notas="$notas"');
    final response = await http.post(
      Uri.parse('$_baseUrl/participacion-carreras/crear'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'carreraId':          carreraId,
        'jugadorId':          jugadorId,
        if (cocheId != null) 'cocheId': cocheId,
        'posicion':           posicion,
        'tiempoTotal':        _fmtDur(tiempoTotal).toString(),
        'mejorVuelta':        mejorVuelta != null ? _fmtDur(mejorVuelta).toString() : null,
        'vueltasCompletadas': vueltasCompletadas,
        'descalificado':      descalificado,
        'notas':              notas,
      }),
      );
      print('Respuesta del servidor: ${response.statusCode} - ${response.body}');
    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception(
          'Error al guardar participación (${response.statusCode})');
    }
  }

  
  static Future<List<ParticipacionCarrera>> getParticipaciones(int carreraId) async {
    final response = await http.get(
      Uri.parse('$_baseUrl/participacion-carreras/carrera/$carreraId'),
    );
    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => ParticipacionCarrera.fromJson(json)).toList();
    }
    throw Exception('Error al obtener participaciones (${response.statusCode})');
  }
}