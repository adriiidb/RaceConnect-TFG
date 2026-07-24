import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:race_connect/models/logro.dart';


class LogrosService {
  static const _baseUrl = 'https://raceconect-tfg-backend.onrender.com/api';

  
  static Future<List<Logro>> getLogrosByJugador(int jugadorId) async {
    final response = await http.get(
      Uri.parse('$_baseUrl/logros/jugadorId/$jugadorId'),
    );
    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => Logro.fromJson(json)).toList();
    }
    throw Exception('Error al cargar logros (${response.statusCode})');
  }

  
  static Future<List<Logro>> getAllLogros() async {
    final response = await http.get(Uri.parse('$_baseUrl/logros'));
    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => Logro.fromJson(json)).toList();
    }
    throw Exception('Error al cargar logros (${response.statusCode})');
  }
}