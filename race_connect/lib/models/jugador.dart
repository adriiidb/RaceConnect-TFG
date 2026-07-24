class Jugador {
  final int id;
  final int clubId;
  final String nombre;
  final String email;
  final String? avatarUrl;
  final int victorias;
  final int carreras;
  final int podios;
  final int mundiales;
  final DateTime fechaRegistro;

  const Jugador({
    required this.id,
    required this.clubId,
    required this.nombre,
    required this.email,
    this.avatarUrl,
    required this.victorias,
    required this.carreras,
    required this.podios,
    required this.mundiales,
    required this.fechaRegistro, 
  });

  factory Jugador.fromJson(Map<String, dynamic> json) => Jugador(
    id: json['id'],
    clubId: json['clubId'],
    nombre: json['nombre'],
    email: json['email'],
    avatarUrl: json['avatarUrl'],
    victorias: json['victorias'],
    carreras: json['carreras'],
    podios: json['podios'],
    mundiales: json['mundiales'],
    fechaRegistro: DateTime.parse(json['fechaRegistro']),
  );

  
  String get fechaFormateada {
    const meses = [
      '',
      'Ene',
      'Feb',
      'Mar',
      'Abr',
      'May',
      'Jun',
      'Jul',
      'Ago',
      'Sep',
      'Oct',
      'Nov',
      'Dic',
    ];
    return '${fechaRegistro.day} ${meses[fechaRegistro.month]} ${fechaRegistro.year}';
  }
}
