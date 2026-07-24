import 'package:race_connect/models/coche.dart';
import 'package:race_connect/models/jugador.dart';

class ParticipacionCarrera {
  final int id;
  final int carreraId;
  final Jugador jugador;
  final Coche coche;
  final int posicion;
  final String tiempototal; 
  final String mejorVuelta; 
  final int vueltasCompletadas;
  final bool descalificado;

  const ParticipacionCarrera({
    required this.id,
    required this.carreraId,
    required this.jugador,
    required this.coche,
    required this.posicion,
    required this.tiempototal,
    required this.mejorVuelta,
    required this.vueltasCompletadas,
    required this.descalificado,
  });

  factory ParticipacionCarrera.fromJson(Map<String, dynamic> json) => ParticipacionCarrera(
    id: json['id'],
    carreraId: json['carreraId'],
    jugador: Jugador.fromJson(json['jugador']),
    coche: Coche.fromJson(json['coche']),
    posicion: json['posicion'],
    tiempototal: json['tiempototal'],
    mejorVuelta: json['mejorVuelta'],
    vueltasCompletadas: json['vueltasCompletadas'],
    descalificado: json['descalificado'],
  );
}
