class Club {
  final int id;
  final String nombre;
  final String descripcion;
  final String logoUrl;
  final String firebaseUid;
  final Map<String, Object> configuracionJson;
  final DateTime fechaCreacion;

  Club({
    required this.id,
    required this.nombre,
    required this.descripcion,
    required this.logoUrl,
    required this.firebaseUid,
    required this.configuracionJson,
    required this.fechaCreacion,
  });

  factory Club.fromJson(Map<String, dynamic> json) => Club(
        id:                json['id'] ?? 0,
        nombre:            json['nombre'] ?? '',
        descripcion:       json['descripcion'] ?? '',
        logoUrl:           json['logoUrl'] ?? '',
        firebaseUid:       json['firebaseUid'] ?? '',
        configuracionJson: json['configuracionJson'] != null ? Map<String, Object>.from(json['configuracionJson']) : {},
        fechaCreacion:     DateTime.parse(json['fechaCreacion'] ?? DateTime.now().toIso8601String()),
      );
}
