import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:race_connect/models/club.dart';

class ClubService {
  static const _baseUrl = 'https://raceconect-tfg-backend.onrender.com/api';

  
  static Future<List<Club>> getClubs() async {
    final response = await http.get(Uri.parse('$_baseUrl/clubes'));
    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => Club.fromJson(json)).toList();
    }
    throw Exception('Error al cargar clubes (${response.statusCode})');
  }

  static Future<Club> getClubByUid(String uid) async {
    final response = await http.get(Uri.parse('$_baseUrl/clubes/firebaseUid/$uid'));
    if (response.statusCode == 200) {
      return Club.fromJson(jsonDecode(response.body));
    }
    throw Exception('Error al cargar el club');
  }

  
  static Future<Club> createClub({required Club club}) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/clubes/crear'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        
        'nombre': club.nombre,
        'descripcion': club.descripcion,
        'logoUrl': club.logoUrl,
        'firebaseUid': club.firebaseUid,
        'configuracionJson': club.configuracionJson,
      }),
    );
    print(
      'Creando club: ${club.nombre}, ${club.logoUrl}, firebaseUid: ${club.firebaseUid}, configuracionJson: ${club.configuracionJson}',
    );
    if (response.statusCode == 200 || response.statusCode == 201) {
      return Club.fromJson(jsonDecode(response.body));
    }
    throw Exception('Error al crear club (${response.statusCode})');
  }

  static Future<Club> updateClub({
    required Club club
  }) async {
    final response = await http.put(
      Uri.parse('$_baseUrl/clubes/actualizar/${club.id}'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'nombre': club.nombre,
        'descripcion': club.descripcion,
        'logoUrl': club.logoUrl,
        'firebaseUid': club.firebaseUid,
        'configuracionJson': club.configuracionJson,
      }),
    );
    if (response.statusCode == 200 || response.statusCode == 201) {
      return Club.fromJson(jsonDecode(response.body));
    }
    throw Exception('Error al actualizar el club (${response.statusCode})');
  }
}
