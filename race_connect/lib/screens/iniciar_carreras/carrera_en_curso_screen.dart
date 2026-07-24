import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:race_connect/models/carrera.dart';
import 'package:race_connect/models/jugador.dart';
import 'package:race_connect/models/coche.dart';
import 'package:race_connect/models/piloto_en_carrera.dart';
import 'package:race_connect/providers/carrera_en_curso_provider.dart';
import 'package:race_connect/services/bluetooth_service.dart';
import 'package:race_connect/widgets/core/colors.dart';
import 'package:race_connect/widgets/widgets/rc_avatar.dart';


const _posColors = [
  Color(0xFFD62828), 
  Color(0xFF22C55E), 
  Color(0xFF4A9EFF), 
  Color(0xFFFFB800), 
  Color(0xFFA855F7), 
  Color(0xFFFF6B35), 
];

Color _colorForIndex(int i) => _posColors[i % _posColors.length];





void iniciarCarreraEnCurso(
  BuildContext context, {
  required Carrera carrera,
  required List<({Jugador jugador, Coche? coche, int carril})> participantes,
  required Map<int, bool> sensores,
  MyBluetoothService? bluetoothService,
}) {
  
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);

  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => ChangeNotifierProvider(
        create: (_) {
          final provider = CarreraEnCursoProvider(carrera: carrera);
          provider.iniciar(participantes, sensores: sensores);
          return provider;
        },
        child: CarreraEnCursoScreen(
          initialBluetoothService: bluetoothService,
        ),
      ),
    ),
  ).then((_) {
    
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
  });
}

class CarreraEnCursoScreen extends StatefulWidget {
  final MyBluetoothService? initialBluetoothService;

  const CarreraEnCursoScreen({super.key, this.initialBluetoothService});

  @override
  State<CarreraEnCursoScreen> createState() => _CarreraEnCursoScreenState();
}

class _CarreraEnCursoScreenState extends State<CarreraEnCursoScreen> {
  late final MyBluetoothService _bluetoothService;
  StreamSubscription<Map<int, bool>>? _sensorSub;
  bool _ownsBluetoothService = false;
  final Map<int, DateTime> _lastSensorTrigger = {};

  @override
  void initState() {
    super.initState();
    
    if (widget.initialBluetoothService != null) {
      _bluetoothService = widget.initialBluetoothService!;
      _ownsBluetoothService = false;
      _subscribeToSensors();
    } else {
      _bluetoothService = MyBluetoothService();
      _ownsBluetoothService = true;
      _initAndSubscribe();
    }
  }

  Future<void> _initAndSubscribe() async {
    final ok = await _bluetoothService.initBluetooth();
    if (!ok) return;
    _subscribeToSensors();
    await _bluetoothService.startScan();
  }

  void _subscribeToSensors() {
    _sensorSub?.cancel();
    _sensorSub = _bluetoothService.sensorStream.listen((snapshot) {
      final provider = context.read<CarreraEnCursoProvider>();
      
      if (!provider.carreraIniciada || provider.cuentaAtrasActiva) return;

      final now = DateTime.now();

      
      snapshot.forEach((idx, active) {
        final carril = idx + 1;
        if (!active) return;

        final last = _lastSensorTrigger[carril];
        if (last != null && now.difference(last) < const Duration(seconds: 3)) {
          return; 
        }

        
        final pilotoIndex = provider.pilotos.indexWhere(
          (p) => p.carril == carril,
        );

        if (pilotoIndex == -1) return;

        final piloto = provider.pilotos[pilotoIndex];

        
        provider.registrarVuelta(piloto);
        _lastSensorTrigger[carril] = now;
      });
    });
  }

  @override
  void dispose() {
    _sensorSub?.cancel();
    if (_ownsBluetoothService) {
      _bluetoothService.dispose();
    }
    super.dispose();
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: RCColors.bg,
      body: SafeArea(
        child: Column(
          children: [
            const _TopBar(),
            Expanded(
              child: Row(
                children: [
                  
                  const Expanded(flex: 6, child: _TablaPositions()),
                  
                  const Expanded(flex: 4, child: _PanelVueltas()),
                ],
              ),
            ),
            
            const _HistorialVueltas(),
          ],
        ),
      ),
    );
  }
}



class _TopBar extends StatelessWidget {
  const _TopBar();

  @override
  Widget build(BuildContext context) {
    final p = context.watch<CarreraEnCursoProvider>();

    return Container(
      height: 52,
      color: RCColors.surface,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          
          _TopBlock(
            label: 'TIEMPO DE CARRERA',
            child: Text(
              p.tiempoCarreraFormateado,
              style: const TextStyle(
                fontFamily: 'monospace',
                fontSize: 18.5,
                fontWeight: FontWeight.w800,
                color: Colors.white,
                letterSpacing: 1,
              ),
            ),
          ),
          _vSep(),

          
          _TopBlock(
            label: 'VUELTAS LÍDER',
            child: Text(
              p.pilotosOrdenados.isEmpty
                  ? '0 / ${p.carrera.numVueltasLabel}'
                  : '${p.pilotosOrdenados.first.vueltasCompletadas} / ${p.carrera.numVueltasLabel}',
              style: const TextStyle(
                fontFamily: 'monospace',
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: RCColors.gold,
              ),
            ),
          ),
          _vSep(),

          
          Expanded(
            child: _TopBlock(
              label: 'RÉCORD DE CARRERA',
              child: p.recordCarrera == null
                  ? const Text('--:--.--',
                      style: TextStyle(
                          fontFamily: 'monospace',
                          fontSize: 16,
                          color: RCColors.textSecondary))
                  : Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          PilotoEnCarrera.fmtDur(p.recordCarrera!),
                          style: const TextStyle(
                              fontFamily: 'monospace',
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: RCColors.gold),
                        ),
                        Text(
                          '${p.recordHolder?.jugador.nombre ?? ''} · V${p.recordVueltaNum}',
                          style: const TextStyle(
                              color: RCColors.textSecondary, fontSize: 10),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
            ),
          ),
          _vSep(),

          
          _TopBlock(
            label: 'ESTADO',
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _StatusDot(estado: p.estado),
                const SizedBox(width: 6),
                Text(
                  p.cuentaAtrasActiva
                      ? 'CUENTA ATRÁS ${p.segundosCuentaAtras}s'
                      : !p.carreraIniciada
                          ? 'LISTO'
                          : _estadoLabel(p.estado),
                  style: TextStyle(
                    color: p.cuentaAtrasActiva
                        ? RCColors.gold
                        : !p.carreraIniciada
                            ? RCColors.textSecondary
                            : _estadoColor(p.estado),
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
          _vSep(),

          
          if (p.estado != EstadoCarrera.finalizada) ...[
            const SizedBox(width: 8),
            if (!p.carreraIniciada) ...[
              _BarBtn(
                label: p.cuentaAtrasActiva
                    ? '⏳  ${p.segundosCuentaAtras}s'
                    : '▶  INICIAR',
                color: RCColors.green,
                textColor: Colors.white,
                onTap: p.cuentaAtrasActiva ? () {} : () => p.iniciarCuentaAtras(),
              ),
            ] else ...[
              _BarBtn(
                label: p.estado == EstadoCarrera.pausado
                    ? '▶  REANUDAR'
                    : '⏸  PAUSAR',
                color: p.estado == EstadoCarrera.pausado
                    ? RCColors.green
                    : RCColors.gold,
                textColor: p.estado == EstadoCarrera.pausado
                    ? Colors.white
                    : Colors.black,
                onTap: () => p.estado == EstadoCarrera.pausado
                    ? p.reanudar()
                    : p.pausar(),
              ),
              const SizedBox(width: 8),
              _BarBtn(
                label: '🏁  FINALIZAR',
                color: RCColors.red,
                textColor: Colors.white,
                onTap: () => _confirmarFinalizar(context, p),
              ),
            ],
          ] else ...[
            const SizedBox(width: 8),
            _BarBtn(
              label: '✅  GUARDADO',
              color: RCColors.green,
              textColor: Colors.white,
              onTap: () => Navigator.of(context).popUntil((route) => route.isFirst),
            ),
          ],
        ],
      ),
    );
  }

  Widget _vSep() => Container(
        width: 1, height: 36, color: RCColors.cardBorder,
        margin: const EdgeInsets.symmetric(horizontal: 12));

  String _estadoLabel(EstadoCarrera e) {
    switch (e) {
      case EstadoCarrera.corriendo:  return 'EN CURSO';
      case EstadoCarrera.pausado:    return 'PAUSADO';
      case EstadoCarrera.finalizada: return 'FINALIZADA';
    }
  }

  Color _estadoColor(EstadoCarrera e) {
    switch (e) {
      case EstadoCarrera.corriendo:  return RCColors.green;
      case EstadoCarrera.pausado:    return RCColors.gold;
      case EstadoCarrera.finalizada: return RCColors.textSecondary;
    }
  }

  Future<void> _confirmarFinalizar(
      BuildContext context, CarreraEnCursoProvider p) async {
    final confirm = await showDialog<bool>(
      context: context,
      barrierColor: Colors.black.withOpacity(0.7),
      builder: (_) => _FinalizarDialog(),
    );
    if (confirm == true) await p.finalizar();
  }
}

class _TopBlock extends StatelessWidget {
  final String label;
  final Widget child;
  const _TopBlock({required this.label, required this.child});

  @override
  Widget build(BuildContext context) => Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(label,
              style: const TextStyle(
                  color: RCColors.textSecondary,
                  fontSize: 8,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.6)),
          const SizedBox(height: 2),
          child,
        ],
      );
}

class _StatusDot extends StatelessWidget {
  final EstadoCarrera estado;
  const _StatusDot({required this.estado});

  @override
  Widget build(BuildContext context) {
    final color = estado == EstadoCarrera.corriendo
        ? RCColors.green
        : estado == EstadoCarrera.pausado
            ? RCColors.gold
            : RCColors.textSecondary;
    return Container(
      width: 10, height: 10,
      decoration: BoxDecoration(
        color: color, shape: BoxShape.circle,
        boxShadow: estado == EstadoCarrera.corriendo
            ? [BoxShadow(color: color.withOpacity(0.6), blurRadius: 6)]
            : null,
      ),
    );
  }
}

class _BarBtn extends StatelessWidget {
  final String label;
  final Color color;
  final Color textColor;
  final VoidCallback onTap;
  const _BarBtn({required this.label, required this.color,
      required this.textColor, required this.onTap});

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Container(
          height: 34,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
              color: color, borderRadius: BorderRadius.circular(8)),
          child: Center(
            child: Text(label,
                style: TextStyle(
                    color: textColor,
                    fontSize: 12,
                    fontWeight: FontWeight.w800)),
          ),
        ),
      );
}



class _TablaPositions extends StatelessWidget {
  const _TablaPositions();

  @override
  Widget build(BuildContext context) {
    final p = context.watch<CarreraEnCursoProvider>();
    final pilotos = p.pilotosOrdenados;

    return Column(
      children: [
        
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          color: RCColors.tableHeader,
          child: const Row(
            children: [
              SizedBox(width: 48, child: _ColHead('POS.')),
              Expanded(flex: 3, child: _ColHead('PILOTO')),
              Expanded(flex: 2, child: _ColHead('VUELTA', centered: true)),
              Expanded(flex: 2, child: _ColHead('T. VUELTA', centered: true)),
              Expanded(flex: 2, child: _ColHead('DIFERENCIA', centered: true)),
              Expanded(flex: 2, child: _ColHead('MEJOR VUELTA', centered: true)),
            ],
          ),
        ),
        
        Expanded(
          child: ListView.builder(
            itemCount: pilotos.length,
            itemBuilder: (_, i) => _PilotoRow(
              piloto: pilotos[i],
              color: _colorForIndex(i),
              isLider: i == 0,
              diferencia: p.diferenciaConLider(pilotos[i]),
              isAlt: i % 2 == 1,
            ),
          ),
        ),
      ],
    );
  }
}

class _ColHead extends StatelessWidget {
  final String text;
  final bool centered;
  const _ColHead(this.text, {this.centered = false});

  @override
  Widget build(BuildContext context) => Text(
        text,
        textAlign: centered ? TextAlign.center : TextAlign.start,
        style: const TextStyle(
            color: RCColors.textSecondary,
            fontSize: 9,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.7),
      );
}

class _PilotoRow extends StatelessWidget {
  final PilotoEnCarrera piloto;
  final Color color;
  final bool isLider;
  final String diferencia;
  final bool isAlt;

  const _PilotoRow({
    required this.piloto,
    required this.color,
    required this.isLider,
    required this.diferencia,
    required this.isAlt,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: isAlt ? RCColors.tableRowAlt : RCColors.tableRow,
        border: const Border(
            bottom: BorderSide(color: RCColors.cardBorder, width: 0.5)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        children: [
          
          SizedBox(
            width: 48,
            child: Row(children: [
              Container(
                  width: 3, height: 28,
                  color: color,
                  margin: const EdgeInsets.only(right: 8)),
              Text('${piloto.posicion}',
                  style: TextStyle(
                      color: color,
                      fontSize: 18,
                      fontWeight: FontWeight.w800)),
            ]),
          ),
          
          Expanded(
            flex: 3,
            child: Row(children: [
              piloto.jugador.avatarUrl != null &&
                      piloto.jugador.avatarUrl!.isNotEmpty
                  ? ClipOval(
                      child: Image.asset(
                        'assets/avatars/${piloto.jugador.avatarUrl}.png',
                        width: 28, height: 28, fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) =>
                            RCAvatar.fromName(piloto.jugador.nombre, size: 28),
                      ),
                    )
                  : RCAvatar.fromName(piloto.jugador.nombre, size: 28),
              const SizedBox(width: 8),
              Expanded(child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(piloto.jugador.nombre,
                      style: const TextStyle(
                          color: RCColors.textPrimary,
                          fontSize: 12,
                          fontWeight: FontWeight.w700),
                      overflow: TextOverflow.ellipsis),
                  Text('Carril ${piloto.carril}',
                      style: const TextStyle(
                          color: RCColors.textSecondary, fontSize: 10)),
                ],
              )),
            ]),
          ),
          
          Expanded(
            flex: 2,
            child: Column(children: [
              Text('${piloto.vueltasCompletadas}',
                  style: const TextStyle(
                      color: RCColors.textPrimary,
                      fontSize: 14,
                      fontWeight: FontWeight.w800),
                  textAlign: TextAlign.center),
              Text('de ${context.read<CarreraEnCursoProvider>().carrera.numVueltasLabel}',
                  style: const TextStyle(
                      color: RCColors.textSecondary, fontSize: 9),
                  textAlign: TextAlign.center),
            ]),
          ),
          
          Expanded(
            flex: 2,
            child: Column(children: [
              Text(piloto.tiempoUltimaVueltaFmt,
                  style: const TextStyle(
                      fontFamily: 'monospace',
                      color: RCColors.red,
                      fontSize: 12,
                      fontWeight: FontWeight.w700),
                  textAlign: TextAlign.center),
              Text('Total: ${piloto.tiempoTotalFormateado}',
                  style: const TextStyle(
                      fontFamily: 'monospace',
                      color: RCColors.textSecondary,
                      fontSize: 9),
                  textAlign: TextAlign.center),
            ]),
          ),
          
          Expanded(
            flex: 2,
            child: Text(
              diferencia,
              style: TextStyle(
                  color: isLider ? RCColors.green : RCColors.textSecondary,
                  fontSize: 11,
                  fontWeight: isLider ? FontWeight.w800 : FontWeight.w500,
                  fontFamily: 'monospace'),
              textAlign: TextAlign.center,
            ),
          ),
          
          Expanded(
            flex: 2,
            child: Column(children: [
              Text(piloto.mejorVueltaFormateada,
                  style: const TextStyle(
                      fontFamily: 'monospace',
                      color: RCColors.gold,
                      fontSize: 12,
                      fontWeight: FontWeight.w700),
                  textAlign: TextAlign.center),
              if (piloto.mejorVueltaNumero > 0)
                Text('Vuelta ${piloto.mejorVueltaNumero}',
                    style: const TextStyle(
                        color: RCColors.textSecondary, fontSize: 9),
                    textAlign: TextAlign.center),
            ]),
          ),
        ],
      ),
    );
  }
}



class _PanelVueltas extends StatelessWidget {
  const _PanelVueltas();

  @override
  Widget build(BuildContext context) {
    final p = context.watch<CarreraEnCursoProvider>();
    final pilotos = p.pilotosOrdenados;

    return Container(
      decoration: const BoxDecoration(
        border: Border(left: BorderSide(color: RCColors.cardBorder)),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            color: RCColors.tableHeader,
            child: const Row(children: [
              Icon(Icons.touch_app_rounded,
                  color: RCColors.textSecondary, size: 14),
              SizedBox(width: 6),
              Text('REGISTRAR VUELTA',
                  style: TextStyle(
                      color: RCColors.textSecondary,
                      fontSize: 9,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.7)),
            ]),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(8),
              itemCount: pilotos.length,
              itemBuilder: (_, i) {
                final piloto = pilotos[i];
                final color = _colorForIndex(piloto.posicion - 1);
                final canPress = p.estado == EstadoCarrera.corriendo &&
                    !piloto.descalificado &&
                    !piloto.terminado;

                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: GestureDetector(
                    onTap: canPress
                        ? () => p.registrarVuelta(piloto)
                        : null,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 120),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: canPress
                            ? color.withOpacity(0.12)
                            : RCColors.surface,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: canPress ? color : RCColors.cardBorder,
                          width: canPress ? 1.5 : 1,
                        ),
                      ),
                      child: Row(children: [
                        
                        piloto.jugador.avatarUrl != null &&
                                piloto.jugador.avatarUrl!.isNotEmpty
                            ? ClipOval(
                                child: Image.asset(
                                  'assets/avatars/${piloto.jugador.avatarUrl}.png',
                                  width: 32, height: 32, fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) =>
                                      RCAvatar.fromName(
                                          piloto.jugador.nombre, size: 32),
                                ),
                              )
                            : RCAvatar.fromName(piloto.jugador.nombre, size: 32),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                piloto.jugador.nombre,
                                style: const TextStyle(
                                  color: RCColors.textPrimary,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                              Text(
                                piloto.terminado
                                    ? 'FINALIZADO'
                                    : 'Vuelta ${piloto.vueltasCompletadas + 1} · Carril ${piloto.carril}',
                                style: TextStyle(
                                  color: piloto.terminado
                                      ? RCColors.green
                                      : RCColors.textSecondary,
                                  fontSize: 10,
                                  fontWeight: piloto.terminado
                                      ? FontWeight.w700
                                      : FontWeight.normal,
                                ),
                              ),
                            ],
                          ),
                        ),
                        
                        Container(
                          width: 44, height: 44,
                          decoration: BoxDecoration(
                            color: canPress ? color : RCColors.cardBorder,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            piloto.terminado
                                ? Icons.check_rounded
                                : Icons.flag_rounded,
                            color: canPress
                                ? Colors.white
                                : piloto.terminado
                                    ? RCColors.green
                                    : RCColors.textSecondary,
                            size: 22,
                          ),
                        ),
                      ]),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}



class _HistorialVueltas extends StatelessWidget {
  const _HistorialVueltas();

  @override
  Widget build(BuildContext context) {
    final p = context.watch<CarreraEnCursoProvider>();
    final pilotos = p.pilotosOrdenados;

    return Container(
      height: 160,
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: RCColors.cardBorder)),
      ),
      child: Row(
        children: pilotos.asMap().entries.map((entry) {
          final i      = entry.key;
          final piloto = entry.value;
          final color  = _colorForIndex(i);
          final vueltas = piloto.historialVueltas.reversed.take(5).toList();

          return Expanded(
            child: Container(
              decoration: BoxDecoration(
                border: Border(
                  right: i < pilotos.length - 1
                      ? const BorderSide(color: RCColors.cardBorder)
                      : BorderSide.none,
                ),
              ),
              child: Column(children: [
                
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 10, vertical: 5),
                  color: color,
                  child: Row(children: [
                    Expanded(
                      child: Text(piloto.jugador.nombre,
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.w800),
                          overflow: TextOverflow.ellipsis),
                    ),
                    Text('V${piloto.vueltasCompletadas}',
                        style: const TextStyle(
                            color: Colors.white70, fontSize: 10)),
                  ]),
                ),
                
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 8, vertical: 3),
                  color: RCColors.tableHeader,
                  child: const Row(children: [
                    Expanded(child: Text('VUELTA',
                        style: TextStyle(color: RCColors.textSecondary,
                            fontSize: 8, fontWeight: FontWeight.w700))),
                    Expanded(child: Text('TIEMPO',
                        style: TextStyle(color: RCColors.textSecondary,
                            fontSize: 8, fontWeight: FontWeight.w700),
                        textAlign: TextAlign.center)),
                    Expanded(child: Text('MEJOR',
                        style: TextStyle(color: RCColors.textSecondary,
                            fontSize: 8, fontWeight: FontWeight.w700),
                        textAlign: TextAlign.right)),
                  ]),
                ),
                
                Expanded(
                  child: vueltas.isEmpty
                      ? const Center(
                          child: Text('Sin vueltas',
                              style: TextStyle(
                                  color: RCColors.textSecondary,
                                  fontSize: 11)))
                      : ListView.builder(
                          padding: EdgeInsets.zero,
                          itemCount: vueltas.length,
                          itemBuilder: (_, j) {
                            final v = vueltas[j];
                            final isBest =
                                piloto.mejorVuelta == v.tiempo;
                            return Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: j % 2 == 1
                                    ? RCColors.tableRowAlt
                                    : RCColors.tableRow,
                                border: const Border(
                                    bottom: BorderSide(
                                        color: RCColors.cardBorder,
                                        width: 0.5)),
                              ),
                              child: Row(children: [
                                Expanded(child: Text(
                                    '${v.numeroVuelta}',
                                    style: const TextStyle(
                                        color: RCColors.textSecondary,
                                        fontSize: 11))),
                                Expanded(child: Text(
                                    v.tiempoFormateado,
                                    style: TextStyle(
                                        fontFamily: 'monospace',
                                        color: isBest
                                            ? RCColors.gold
                                            : RCColors.red,
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700),
                                    textAlign: TextAlign.center)),
                                Expanded(child: Text(
                                    isBest ? '⭐ MEJOR' : '',
                                    style: const TextStyle(
                                        color: RCColors.gold,
                                        fontSize: 9,
                                        fontWeight: FontWeight.w700),
                                    textAlign: TextAlign.right)),
                              ]),
                            );
                          },
                        ),
                ),
              ]),
            ),
          );
        }).toList(),
      ),
    );
  }
}



class _FinalizarDialog extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Dialog(
        backgroundColor: Colors.transparent,
        child: Container(
          width: 340,
          decoration: BoxDecoration(
            color: RCColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: RCColors.cardBorder),
          ),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Padding(
              padding: const EdgeInsets.all(24),
              child: Column(children: [
                Container(
                  width: 56, height: 56,
                  decoration: BoxDecoration(
                    color: RCColors.red.withOpacity(0.12),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.flag_rounded,
                      color: RCColors.red, size: 28),
                ),
                const SizedBox(height: 14),
                const Text('¿Finalizar la carrera?',
                    style: TextStyle(
                        color: RCColors.textPrimary,
                        fontSize: 17,
                        fontWeight: FontWeight.w800)),
                const SizedBox(height: 8),
                const Text(
                  'Los resultados se guardarán en la base de datos. Esta acción no se puede deshacer.',
                  style: TextStyle(
                      color: RCColors.textSecondary,
                      fontSize: 13,
                      height: 1.5),
                  textAlign: TextAlign.center,
                ),
              ]),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Row(children: [
                Expanded(child: GestureDetector(
                  onTap: () => Navigator.pop(context, false),
                  child: Container(
                    height: 42,
                    decoration: BoxDecoration(
                        color: RCColors.card,
                        borderRadius: BorderRadius.circular(9),
                        border: Border.all(color: RCColors.cardBorder)),
                    child: const Center(child: Text('Cancelar',
                        style: TextStyle(color: RCColors.textSecondary,
                            fontSize: 13, fontWeight: FontWeight.w600))),
                  ),
                )),
                const SizedBox(width: 10),
                Expanded(child: GestureDetector(
                  onTap: () => Navigator.pop(context, true),
                  child: Container(
                    height: 42,
                    decoration: BoxDecoration(
                        color: RCColors.red,
                        borderRadius: BorderRadius.circular(9)),
                    child: const Center(child: Text('🏁  Finalizar',
                        style: TextStyle(color: Colors.white,
                            fontSize: 13, fontWeight: FontWeight.w800))),
                  ),
                )),
              ]),
            ),
          ]),
        ),
      );
}