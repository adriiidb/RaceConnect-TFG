class ParticipanteCampeonato {
  int id;
  int jugadorId;
  int campeonatoId;
  int posicionCampeonato;
  int puntos;
  
  final Map<int, dynamic> puntuaciones;

  ParticipanteCampeonato({
    required this.id,
    required this.campeonatoId,
    required this.jugadorId,
    required this.posicionCampeonato,
    required this.puntos,
    Map<int, dynamic>? puntuaciones,
  }) : puntuaciones = puntuaciones ?? const {};

  factory ParticipanteCampeonato.fromJson(Map<String, dynamic> json) {
    int parseInt(dynamic v) {
      if (v == null) return 0;
      if (v is int) return v;
      if (v is double) return v.toInt();
      if (v is String) return int.tryParse(v) ?? 0;
      return 0;
    }

    
    final Map<int, dynamic> parsedPuntos = {};
    final rawP = json['puntuaciones'] ?? json['puntuaciones_por_carrera'] ?? json['scores'];
    if (rawP != null) {
      if (rawP is Map) {
        rawP.forEach((k, v) {
          final key = parseInt(k);
          if (key > 0) parsedPuntos[key] = v;
        });
      } else if (rawP is List) {
        for (var i = 0; i < rawP.length; i++) {
          parsedPuntos[i + 1] = rawP[i];
        }
      }
    }

    return ParticipanteCampeonato(
      id: parseInt(json['id']),
      campeonatoId: parseInt(json['campeonatoId'] ?? json['campeonato_id']),
      jugadorId: parseInt(json['jugadorId'] ?? json['jugador_id']),
      posicionCampeonato: parseInt(json['posicionCampeonato'] ?? json['posicion_campeonato']),
      puntos: parseInt(json['puntos']),
      puntuaciones: parsedPuntos,
    );
  }
}