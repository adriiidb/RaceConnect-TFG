import 'package:race_connect/models/carrera.dart';
import 'package:race_connect/models/jugador.dart';

class Campeonato {
  final int id;
  final int clubId;
  final String nombre;
  final DateTime fechaInicio;
  final DateTime fechaFin;
  final int totalCarreras;
  final int totalParticipantes;
  final List<Carrera> listaCarreras;
  final List<Jugador> listaParticipantes;
  final String estado; 

  const Campeonato({
    required this.id,
    required this.clubId,
    required this.nombre,
    required this.fechaInicio,
    required this.fechaFin,
    required this.totalCarreras,
    required this.totalParticipantes,
    required this.listaCarreras,
    required this.listaParticipantes,
    required this.estado,
  });

  factory Campeonato.fromJson(Map<String, dynamic> json) => Campeonato(
        id:                  json['id'],
        clubId:              json['clubId'] ?? 0,
        nombre:              json['nombre'] ?? '',
        fechaInicio:         DateTime.parse(json['fechaInicio']),
        fechaFin:            DateTime.parse(json['fechaFin']),
        totalCarreras:       (json['totalCarreras'] as num?)?.toInt() ?? 0,
        totalParticipantes:  (json['totalParticipantes'] as num?)?.toInt() ?? 0,
        listaCarreras:       (json['listaCarreras'] as List<dynamic>?)
                ?.map((e) => Carrera.fromJson(e))
                .toList() ??
            [],
        listaParticipantes:  (json['listaJugadores'] as List<dynamic>?)
                ?.map((e) => Jugador.fromJson(e))
                .toList() ??
            [],
        estado: json['estado'] ?? '',
      );

  

  String get estadoLabel {
    switch (estado) {
      case 'EN_CURSO':    return 'En Curso';
      case 'PLANIFICADO': return 'Planificado';
      case 'FINALIZADO':  return 'Finalizado';
      default:            return estado;
    }
  }

  String _fmtFecha(DateTime d) {
    const meses = ['', 'Ene', 'Feb', 'Mar', 'Abr', 'May', 'Jun', 'Jul', 'Ago', 'Sep', 'Oct', 'Nov', 'Dic'];
    return '${d.day} ${meses[d.month]} ${d.year}';
  }

  String get fechaInicioFormateada => _fmtFecha(fechaInicio);
  String get fechaFinFormateada    => _fmtFecha(fechaFin);
  String get rangoFechas =>
      '${fechaInicioFormateada} → ${fechaFinFormateada}';
}