import 'dart:async';
import 'package:flutter/material.dart';
import 'package:race_connect/models/carrera.dart';
import 'package:race_connect/models/jugador.dart';
import 'package:race_connect/models/coche.dart';
import 'package:race_connect/models/piloto_en_carrera.dart';
import 'package:race_connect/services/carreras_service.dart';
import 'package:race_connect/services/participacion_service.dart';

enum EstadoCarrera { corriendo, pausado, finalizada }

class CarreraEnCursoProvider extends ChangeNotifier {
  late final Carrera carrera;

  CarreraEnCursoProvider({required this.carrera});

  
  EstadoCarrera estado = EstadoCarrera.pausado;
  bool carreraIniciada = false;
  bool cuentaAtrasActiva = false;
  int segundosCuentaAtras = 10;

  
  bool dialogoFinMostrado = false;

  Duration tiempoCarrera = Duration.zero;
  Duration? recordCarrera;
  PilotoEnCarrera? recordHolder;
  int recordVueltaNum = 0;

  final List<PilotoEnCarrera> pilotos = [];

  Timer? _timer;
  Timer? _countdownTimer;
  DateTime? _inicioCronometro;
  Duration _tiempoAcumulado = Duration.zero;

  
  void iniciar(
    List<({Jugador jugador, Coche? coche, int carril})> participantes,
    {Map<int, bool>? sensores}
  ) {
    pilotos.clear();

    for (final p in participantes) {
      pilotos.add(
        PilotoEnCarrera(
          jugador: p.jugador,
          coche: p.coche,
          carril: p.carril,
        ),
      );
    }

    _actualizarPosiciones();

    estado = EstadoCarrera.pausado;
    carreraIniciada = false;
    cuentaAtrasActiva = false;
    segundosCuentaAtras = 10;

    
    dialogoFinMostrado = false;

    tiempoCarrera = Duration.zero;
    _tiempoAcumulado = Duration.zero;
    _inicioCronometro = null;
    
    if (sensores != null) {
      initialSensorStates = Map<int, bool>.from(sensores);
    } else {
      initialSensorStates = {};
    }
  }

  
  Map<int, bool> initialSensorStates = {};

  void iniciarCuentaAtras() {
    if (carreraIniciada || cuentaAtrasActiva) return;

    cuentaAtrasActiva = true;
    segundosCuentaAtras = 10;

    notifyListeners();

    _countdownTimer?.cancel();

    _countdownTimer = Timer.periodic(
      const Duration(seconds: 1),
      (timer) {
        if (segundosCuentaAtras <= 1) {
          timer.cancel();

          cuentaAtrasActiva = false;
          carreraIniciada = true;
          estado = EstadoCarrera.corriendo;

          _arrancarCronometro();

          notifyListeners();

          CarrerasService.updateEstadoCarrera(
            carreraId: carrera.id,
            estado: 'EN_CURSO',
          );

          return;
        }

        segundosCuentaAtras--;

        notifyListeners();
      },
    );
  }

  
  void _arrancarCronometro() {
    _inicioCronometro = DateTime.now();

    _timer = Timer.periodic(
      const Duration(milliseconds: 10),
      (_) {
        if (estado != EstadoCarrera.corriendo) return;

        tiempoCarrera = _tiempoAcumulado +
            DateTime.now().difference(_inicioCronometro!);

        notifyListeners();
      },
    );
  }

  
  void pausar() {
    if (estado != EstadoCarrera.corriendo) return;

    _tiempoAcumulado = tiempoCarrera;
    estado = EstadoCarrera.pausado;

    notifyListeners();
  }

  
  void reanudar() {
    if (estado != EstadoCarrera.pausado) return;

    _inicioCronometro = DateTime.now();

    estado = EstadoCarrera.corriendo;

    for (final p in pilotos) {
      if (p.inicioVueltaActual != null) {
        p.inicioVueltaActual = DateTime.now().subtract(
          p.tiempoTotal -
              (p.historialVueltas.isNotEmpty
                  ? p.historialVueltas.fold(
                      Duration.zero,
                      (a, v) => a + v.tiempo,
                    )
                  : Duration.zero),
        );
      }
    }

    notifyListeners();
  }

  
  void registrarVuelta(PilotoEnCarrera piloto) {
    if (estado != EstadoCarrera.corriendo) return;

    
    
    if (piloto.vueltasCompletadas >= carrera.numVueltas) {
      return;
    }

    final ahora = DateTime.now();

    Duration tiempoVuelta;

    if (piloto.inicioVueltaActual == null) {
      tiempoVuelta = tiempoCarrera;
    } else {
      tiempoVuelta =
          ahora.difference(piloto.inicioVueltaActual!);
    }

    piloto.inicioVueltaActual = ahora;

    piloto.registrarVuelta(tiempoVuelta);
    if (piloto.vueltasCompletadas >= carrera.numVueltas) {
      piloto.terminado = true;
    }
    
    if (recordCarrera == null ||
        tiempoVuelta < recordCarrera!) {
      recordCarrera = tiempoVuelta;
      recordHolder = piloto;
      recordVueltaNum = piloto.vueltasCompletadas;
    }

    _actualizarPosiciones();

    
    _comprobarFinCarrera();

    notifyListeners();
  }

  
  
  void _comprobarFinCarrera() {
    final todosHanTerminado = pilotos.every(
      (p) => p.vueltasCompletadas >= carrera.numVueltas,
    );

    if (todosHanTerminado) {
      finalizar();
    }
  }

  
  void _actualizarPosiciones() {
    final sorted = [...pilotos]
      ..sort((a, b) {
        if (b.vueltasCompletadas !=
            a.vueltasCompletadas) {
          return b.vueltasCompletadas.compareTo(
            a.vueltasCompletadas,
          );
        }

        return a.tiempoTotal.compareTo(
          b.tiempoTotal,
        );
      });

    for (int i = 0; i < sorted.length; i++) {
      sorted[i].posicion = i + 1;
    }
  }

  List<PilotoEnCarrera> get pilotosOrdenados {
    final sorted = [...pilotos];

    sorted.sort((a, b) {
      if (b.vueltasCompletadas !=
          a.vueltasCompletadas) {
        return b.vueltasCompletadas.compareTo(
          a.vueltasCompletadas,
        );
      }

      return a.tiempoTotal.compareTo(
        b.tiempoTotal,
      );
    });

    return sorted;
  }

  
  String diferenciaConLider(PilotoEnCarrera piloto) {
    final sorted = pilotosOrdenados;

    if (sorted.isEmpty || sorted.first == piloto) {
      return 'LÍDER';
    }

    final lider = sorted.first;

    final difVueltas =
        lider.vueltasCompletadas -
        piloto.vueltasCompletadas;

    if (difVueltas > 0) {
      return '+$difVueltas ${difVueltas == 1 ? "vuelta" : "vueltas"}';
    }

    final difTiempo =
        piloto.tiempoTotal - lider.tiempoTotal;

    return '+${PilotoEnCarrera.fmtDur(difTiempo)}';
  }

  
  Future<void> finalizar() async {

    
    if (estado == EstadoCarrera.finalizada) return;

    estado = EstadoCarrera.finalizada;

    _timer?.cancel();
    _countdownTimer?.cancel();

    notifyListeners();

    for (final piloto in pilotos) {
      try {
        await ParticipacionService.guardarParticipacion(
          carreraId: carrera.id,
          jugadorId: piloto.jugador.id,
          cocheId: piloto.coche?.id,
          posicion: piloto.posicion,
          tiempoTotal: piloto.tiempoTotal,
          mejorVuelta: piloto.mejorVuelta,
          vueltasCompletadas:
              piloto.vueltasCompletadas,
          descalificado: piloto.descalificado,
          notas: "",
        );
      } catch (e) {
        debugPrint(
          'Error guardando participación de ${piloto.jugador.nombre}: $e',
        );
      }
    }

    await CarrerasService.updateEstadoCarrera(
      carreraId: carrera.id,
      estado: 'FINALIZADA',
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    _countdownTimer?.cancel();

    super.dispose();
  }

  
  String get tiempoCarreraFormateado {
    final d = tiempoCarrera;

    final h = d.inHours.toString().padLeft(2, '0');

    final min = d.inMinutes
        .remainder(60)
        .toString()
        .padLeft(2, '0');

    final sec = d.inSeconds
        .remainder(60)
        .toString()
        .padLeft(2, '0');

    final ms = (d.inMilliseconds.remainder(1000) ~/ 10)
        .toString()
        .padLeft(2, '0');

    return d.inHours > 0
        ? '$h:$min:$sec.$ms'
        : '$min:$sec.$ms';
  }
}