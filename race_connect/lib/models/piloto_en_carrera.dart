import 'package:race_connect/models/jugador.dart';
import 'package:race_connect/models/coche.dart';

class VueltaRegistrada {
  final int numeroVuelta;
  final Duration tiempo;
  final DateTime timestamp;

  const VueltaRegistrada({
    required this.numeroVuelta,
    required this.tiempo,
    required this.timestamp,
  });

  String get tiempoFormateado => _fmt(tiempo);

  static String _fmt(Duration d) {
    final min  = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final sec  = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    final mili = (d.inMilliseconds.remainder(1000) ~/ 10).toString().padLeft(2, '0');
    return '$min:$sec.$mili';
  }
}

class PilotoEnCarrera {
  final Jugador jugador;
  final Coche?  coche;
  final int     carril; 

  int      posicion           = 0;
  int      vueltasCompletadas = 0;
  Duration tiempoTotal        = Duration.zero;
  Duration tiempoUltimaVuelta = Duration.zero;
  Duration? mejorVuelta;
  int       mejorVueltaNumero = 0;
  bool      descalificado     = false;
  bool terminado = false;

  
  final List<VueltaRegistrada> historialVueltas = [];

  
  DateTime? inicioVueltaActual;

  PilotoEnCarrera({
    required this.jugador,
    required this.coche,
    required this.carril,
  });

  
  void registrarVuelta(Duration tiempoVuelta) {
    vueltasCompletadas++;
    tiempoTotal += tiempoVuelta;
    tiempoUltimaVuelta = tiempoVuelta;

    if (mejorVuelta == null || tiempoVuelta < mejorVuelta!) {
      mejorVuelta        = tiempoVuelta;
      mejorVueltaNumero  = vueltasCompletadas;
    }

    historialVueltas.add(VueltaRegistrada(
      numeroVuelta: vueltasCompletadas,
      tiempo:       tiempoVuelta,
      timestamp:    DateTime.now(),
    ));
  }

  String get tiempoTotalFormateado    => fmtDur(tiempoTotal);
  String get tiempoUltimaVueltaFmt   => fmtDur(tiempoUltimaVuelta);
  String get mejorVueltaFormateada   => mejorVuelta != null ? fmtDur(mejorVuelta!) : '--:--.--';

  static String fmtDur(Duration d) {
    final h    = d.inHours.toString().padLeft(2, '0');
    final min  = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final sec  = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    final mili = (d.inMilliseconds.remainder(1000) ~/ 10).toString().padLeft(2, '0');
    return d.inHours > 0 ? '$h:$min:$sec.$mili' : '$min:$sec.$mili';
  }
}