import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:race_connect/models/participante-campeonato.dart';
import 'package:race_connect/models/campeonato.dart';
import 'package:race_connect/services/participacion_service.dart';
import 'package:race_connect/models/participacion-carrera.dart';

class ParticipanteCampeonatoService {
  static const _baseUrl = 'https://raceconect-tfg-backend.onrender.com/api';

  
  static Future<void> crearParticipanteCampeonato({
    required ParticipanteCampeonato participanteCampeonato,
  }) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/participantes-campeonatos/crear'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'campeonatoId': participanteCampeonato.campeonatoId,
        'jugadorId': participanteCampeonato.jugadorId,
        'posicionCampeonato': participanteCampeonato.posicionCampeonato,
        'puntos': participanteCampeonato.puntos,
      }),
    );
    print('Response status participante ${participanteCampeonato.jugadorId}: ${response.statusCode}');
    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception(
          'Error al guardar relación participante-campeonato (${response.statusCode})');
    }
  }

  static Future<void> eliminarPorCampeonato(int campeonatoId) async {
    final response = await http.delete(
      Uri.parse('$_baseUrl/participantes-campeonatos/eliminar/$campeonatoId'),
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

  
  static Future<List<ParticipanteCampeonato>> getByCampeonato(int campeonatoId) async {
    
    final response = await http.get(
      Uri.parse('$_baseUrl/participantes-campeonatos/campeonato/$campeonatoId'),
      headers: {'Content-Type': 'application/json'},
    );

    if (response.statusCode != 200) {
      throw Exception('Error al cargar participantes del campeonato (${response.statusCode})');
    }

    final data = jsonDecode(response.body) as List<dynamic>;
    return data.map((json) => ParticipanteCampeonato.fromJson(json)).toList();
  }

  
  
  
  
  
  
  static Future<List<ParticipanteCampeonato>> calcularPuntuacionesDesdeParticipaciones(
    Campeonato campeonato, {
    List<int>? puntosPorPosicion,
  }) async {
    final scoring = puntosPorPosicion ?? [25, 18, 15, 12, 10, 8, 6, 4, 2, 1];

    
    final Map<int, Map<int, dynamic>> mapaPuntos = {};

    
    final carreras = campeonato.listaCarreras;
    final futures = carreras.map((c) => ParticipacionService.getParticipaciones(c.id)).toList();
    final resultadosPorCarrera = await Future.wait(futures);

    for (var ci = 0; ci < resultadosPorCarrera.length; ci++) {
      final carreraIndex = ci + 1; 
      final participaciones = resultadosPorCarrera[ci];

      for (final p in participaciones) {
        final jId = p.jugador.id;
        mapaPuntos.putIfAbsent(jId, () => {});

        if (p.descalificado) {
          mapaPuntos[jId]![carreraIndex] = 'DSQ';
        } else {
          final pos = p.posicion;
          final puntos = (pos > 0 && pos <= scoring.length) ? scoring[pos - 1] : 0;
          mapaPuntos[jId]![carreraIndex] = puntos;
        }
      }
    }

    
    final List<ParticipanteCampeonato> lista = [];
    mapaPuntos.forEach((jugadorId, mapa) {
      int total = 0;
      mapa.forEach((k, v) {
        if (v is int) total += v;
      });

      lista.add(ParticipanteCampeonato(
        id: 0,
        campeonatoId: campeonato.id,
        jugadorId: jugadorId,
        posicionCampeonato: 0,
        puntos: total,
        puntuaciones: mapa,
      ));
    });

    
    lista.sort((a, b) => b.puntos.compareTo(a.puntos));
    for (var i = 0; i < lista.length; i++) {
      lista[i].posicionCampeonato = i + 1;
    }

    return lista;
  }

}