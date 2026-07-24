import 'package:race_connect/models/circuito.dart';

class Carrera {
  final int id;
  final int clubId;
  final String nombre;
  final DateTime fecha;
  final String tipo;   
  final String estado; 
  final int numVueltas;
  final Circuito? circuito;

  const Carrera({
    required this.id,
    required this.clubId,
    required this.nombre,
    required this.fecha,
    required this.tipo,
    required this.estado,
    required this.numVueltas,
    required this.circuito,
  });

  factory Carrera.fromJson(Map<String, dynamic> json) => Carrera(
        id:         json['id'],
        clubId:     json['clubId'] ?? 0,
        nombre:     json['nombre'] ?? '',
        fecha:      DateTime.parse(json['fecha']),
        tipo:       json['tipo'] ?? '',
        estado:     json['estado'] ?? '',
        numVueltas: (json['numVueltas'] as num?)?.toInt() ?? 0,
        circuito:   Circuito.fromJson(json['circuito']),
      );

  

  String get fechaFormateada {
    const meses = ['', 'Ene', 'Feb', 'Mar', 'Abr', 'May', 'Jun', 'Jul', 'Ago', 'Sep', 'Oct', 'Nov', 'Dic'];
    final h = fecha.hour.toString().padLeft(2, '0');
    final m = fecha.minute.toString().padLeft(2, '0');
    return '${fecha.day} ${meses[fecha.month]} ${fecha.year} · $h:$m';
  }

  String get tipoLabel {
    switch (tipo) {
      case 'FINAL':         return 'Final';
      case 'CLASIFICACION': return 'Clasificación';
      case 'INDIVIDUAL':    return 'Individual';
      default:              return tipo;
    }
  }

  String get numVueltasLabel => numVueltas == -8 ? '∞' : numVueltas.toString();

  String get estadoLabel {
    switch (estado) {
      case 'EN_CURSO':   return 'En Curso';
      case 'PENDIENTE':  return 'Pendiente';
      case 'FINALIZADA': return 'Finalizada';
      default:           return estado;
    }
  }
}