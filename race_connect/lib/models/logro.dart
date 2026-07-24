class Logro {
  final int id;
  final int jugadorId;
  final String tipoLogro;
  final String titulo;
  final String descripcion;
  final DateTime? fechaObtencion; 

  const Logro({
    required this.id,
    required this.jugadorId,
    required this.tipoLogro,
    required this.titulo,
    required this.descripcion,
    this.fechaObtencion,
  });

  factory Logro.fromJson(Map<String, dynamic> json) => Logro(
        id:             json['id'],
        jugadorId:      json['jugadorId'],
        tipoLogro:      json['tipoLogro'] ?? '',
        titulo:         json['titulo'] ?? '',
        descripcion:    json['descripcion'] ?? '',
        fechaObtencion: (json['fechaObtencion'] != null &&
                json['fechaObtencion'].toString().isNotEmpty)
            ? DateTime.tryParse(json['fechaObtencion'])
            : null,
      );

  
  bool get isUnlocked => fechaObtencion != null;

  
  String get fechaFormateada {
    if (fechaObtencion == null) return '';
    const meses = ['', 'Ene', 'Feb', 'Mar', 'Abr', 'May', 'Jun', 'Jul', 'Ago', 'Sep', 'Oct', 'Nov', 'Dic'];
    return '${fechaObtencion!.day} ${meses[fechaObtencion!.month]} ${fechaObtencion!.year}';
  }

  
  String get emoji {
    switch (tipoLogro) {
      case 'PRIMERA_VICTORIA': return '🏆';
      case 'CAMPEON':          return '👑';
      case 'MASTER_CIRCUITO':  return '🗺️';
      case 'HAT_TRICK':        return '🎯';
      case 'VELOCISTA':        return '⚡';
      case 'RESISTENCIA':      return '🛡️';
      case 'PODIO':            return '🥇';
      default:                 return '🎖️';
    }
  }

  
  String get tipoLabel =>
      tipoLogro.replaceAll('_', ' ');
}