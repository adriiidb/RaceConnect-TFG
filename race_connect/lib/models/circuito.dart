class Circuito {
  final int id;
  final int clubId;
  final String nombre;
  final String descripcion;
  final int carriles;
  final int longitud;
  final String dificultad; 
  final bool activo;

  const Circuito({
    required this.id,
    required this.clubId,
    required this.nombre,
    required this.descripcion,
    required this.carriles,
    required this.longitud,
    required this.dificultad,
    required this.activo,
  });

  factory Circuito.fromJson(Map<String, dynamic> json) => Circuito(
        id: json['id'],
        clubId: json['clubId'],
        nombre: json['nombre'],
        descripcion: json['descripcion'] ?? '',
        carriles: (json['numCarriles'] as num?)?.toInt() ?? 0,
        longitud: (json['longitudMetros'] as num?)?.toInt() ?? 0,
        dificultad: json['dificultad'] ?? '',
        activo: json['activo'] ?? false,
      );

  String get longitudFormateada => '${longitud}m';
  String get carrilesFormateado => '$carriles Carriles';
}