class Coche {
  final int id;
  final int clubId;
  final String marca;
  final String modelo;
  final int numero;
  final String color;
  final Map<String, String> caracteristicas;
  final String iconoUrl;

  const Coche({
    required this.id,
    required this.clubId,
    required this.marca,
    required this.modelo,
    required this.numero,
    required this.color,
    required this.caracteristicas,
    required this.iconoUrl
  });

  
  static Map<String, String> _parseCaracteristicas(String? raw) {
    if (raw == null || raw.trim().isEmpty) return {};
    try {
      final clean = raw.trim().replaceAll('{', '').replaceAll('}', '');
      final result = <String, String>{};
      for (final part in clean.split(',')) {
        final kv = part.trim().split('=');
        if (kv.length >= 2) {
          final key   = kv[0].trim();
          final value = kv.sublist(1).join('=').trim();
          if (key.isNotEmpty) result[key] = value;
        }
      }
      return result;
    } catch (_) {
      return {};
    }
  }

  factory Coche.fromJson(Map<String, dynamic> json) => Coche(
        id:              json['id'],
        clubId:          json['clubId'] ?? 0,
        marca:           json['marca'] ?? '',
        modelo:          json['modelo'] ?? '',
        numero:          (json['numero'] as num?)?.toInt() ?? 0,
        color:           json['color'] ?? '',
        caracteristicas: _parseCaracteristicas(json['caracteristicas']),
        iconoUrl: json['iconoUrl'] ?? '',
      );

  
  String get peso       => caracteristicas['peso'] != null       ? '${caracteristicas['peso']}kg' : '—';
  String get potencia   => caracteristicas['potencia'] != null   ? '${caracteristicas['potencia']}cv' : '—';
  String get neumaticos => caracteristicas['neumaticos']         ?? '—';
  String get tipoMotor  => caracteristicas['tipo_motor']         ?? caracteristicas['motor'] ?? '—';

  bool get tieneCaracteristicas => caracteristicas.isNotEmpty;

  
  String get caracteristicasString {
    if (caracteristicas.isEmpty) return '';
    final entries = caracteristicas.entries
        .map((e) => '${e.key}=${e.value}')
        .join(', ');
    return '{$entries}';
  }
}