import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:race_connect/models/jugador.dart';

class JugadoresService {
  static const _baseUrl = 'https://raceconect-tfg-backend.onrender.com/api';
  
  
  static Future<List<Jugador>> getPlayersClub(int clubId) async {
    final response = await http.get(Uri.parse('$_baseUrl/jugadores/clubId/$clubId'));
    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => Jugador.fromJson(json)).toList();
    }
    throw Exception('Error al cargar jugadores (${response.statusCode})');
  }

  
  static Future<Jugador> createPlayer({
    required Jugador jugador
    
  }) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/jugadores/crear'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'clubId': jugador.clubId, 
        'nombre': jugador.nombre,
        'email': jugador.email,
        'avatarUrl': jugador.avatarUrl
      }),
    );
    if (response.statusCode == 200 || response.statusCode == 201) {
      return Jugador.fromJson(jsonDecode(response.body));
    }
    throw Exception('Error al crear jugador (${response.statusCode})');
  }

  
  static Future<Jugador> updatePlayer({
    required Jugador jugador
  }) async {
    final response = await http.put(
      Uri.parse('$_baseUrl/jugadores/actualizar/${jugador.id}'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'clubId': jugador.clubId,
        'nombre': jugador.nombre,
        'email': jugador.email,
        'avatarUrl': jugador.avatarUrl
      }),
    );
    if (response.statusCode == 200) {
      return Jugador.fromJson(jsonDecode(response.body));
    }
    throw Exception('Error al actualizar jugador (${response.statusCode})');
  }


  
  static Future<bool> deletePlayer({
    required Jugador jugador
  }) async {
    final response = await http.delete(
      Uri.parse('$_baseUrl/jugadores/eliminar/${jugador.id}'),
      headers: {'Content-Type': 'application/json'},
    );
    if (response.statusCode == 200) {
      return true;
    }
    throw Exception('Error al eliminar. jugador (${response.statusCode})');
  }
}