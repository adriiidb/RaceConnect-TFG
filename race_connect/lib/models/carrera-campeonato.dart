class CarreraCampeonato{
  int id;
  int campeonatoId;
  int carreraId;
  int orden;

  CarreraCampeonato({
    required this.id,
    required this.campeonatoId,
    required this.carreraId,
    required this.orden,
  });


  factory CarreraCampeonato.fromJson(Map<String, dynamic> json) => CarreraCampeonato(
    id: json['id'],
    campeonatoId: json['campeonatoId'],
    carreraId: json['carreraId'],
    orden: json['orden'],
  );
}