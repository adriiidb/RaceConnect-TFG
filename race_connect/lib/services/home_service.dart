import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:race_connect/models/club.dart';

import 'package:race_connect/services/storage_service.dart';

class HomeService {
  static const _baseUrl = 'https://raceconect-tfg-backend.onrender.com/api';

  
  static Future<void> getClubIdPorFirebaseUid() async {
    String? uid = await StorageService.read('uid');

    final response = await http.get(Uri.parse('$_baseUrl/clubes/firebaseUid/$uid'));
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final clubRecogido = Club.fromJson(data);
      StorageService.write('idClub', clubRecogido.id.toString());
      return;
    }
    throw Exception('Error al cargar el id del club: (${response.statusCode})');
  }
}