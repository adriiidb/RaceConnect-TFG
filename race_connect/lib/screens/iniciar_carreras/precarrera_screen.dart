import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:race_connect/models/carrera.dart';
import 'package:race_connect/models/club.dart';
import 'package:race_connect/models/jugador.dart';
import 'package:race_connect/models/coche.dart';
import 'package:race_connect/providers/carreras_provider.dart';
import 'package:race_connect/providers/jugador_provider.dart';
import 'package:race_connect/providers/coches_provider.dart';
import 'package:race_connect/screens/screens.dart';
import 'package:race_connect/widgets/core/colors.dart';
import 'package:race_connect/widgets/widgets/rc_app_bar.dart';
import 'package:race_connect/widgets/widgets/rc_avatar.dart';
import 'package:race_connect/widgets/widgets/rc_drawer.dart';
import 'package:race_connect/widgets/widgets/rc_section_header.dart';
import 'carrera_en_curso_screen.dart';
import 'package:race_connect/services/bluetooth_service.dart';



const _carrilColors = [
  Color(0xFFD62828),
  Color(0xFF22C55E),
  Color(0xFF4A9EFF),
  Color(0xFFFFB800),
  Color(0xFFA855F7),
  Color(0xFFFF6B35),
];

Color _colorCarril(int carril) =>
    _carrilColors[(carril - 1) % _carrilColors.length];



class _ParticipanteConfig {
  final Jugador jugador;
  Coche? coche;
  int carril;

  _ParticipanteConfig({
    required this.jugador,
    required this.carril,
  });
}



class PreCarreraScreen extends StatefulWidget {
  final Club? club;
  const PreCarreraScreen({super.key, this.club});

  @override
  State<PreCarreraScreen> createState() => _PreCarreraScreenState();
}

class _PreCarreraScreenState extends State<PreCarreraScreen> {
  Carrera? _carreraSeleccionada;
  final List<_ParticipanteConfig> _participantes = [];

  
  late final MyBluetoothService _bluetoothService;
  StreamSubscription<Map<int, bool>>? _sensorSub;
  StreamSubscription<BleStatus>? _statusSub;
  StreamSubscription<String>? _errorSub;

  Map<int, bool> _sensorStates = {};
  Map<int, bool> _sensorDetectedStates = {};
  bool _sensorsReady = false;
  BleStatus _bleStatus = BleStatus.idle;
  String? _bleError;

  

  @override
  void initState() {
    super.initState();
    _bluetoothService = MyBluetoothService();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final cp = context.read<CarrerasProvider>();
      final jp = context.read<JugadoresProvider>();
      final cochesP = context.read<CochesProvider>();
      if (cp.items.isEmpty) await cp.loadCarreras();
      if (jp.items.isEmpty) await jp.loadPlayers();
      if (cochesP.items.isEmpty) await cochesP.loadCoches();
    });
  }

  @override
  void dispose() {
    _sensorSub?.cancel();
    _statusSub?.cancel();
    _errorSub?.cancel();
    _bluetoothService.dispose();
    super.dispose();
  }

  

  bool _isSelected(Jugador j) =>
      _participantes.any((p) => p.jugador.id == j.id);

  void _toggleJugador(Jugador j) {
    if (_carreraSeleccionada == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: RCColors.red,
          content: Text('Primero selecciona una carrera'),
        ),
      );
      return;
    }

    final maxCarriles = _carreraSeleccionada!.circuito!.carriles;

    if (!_isSelected(j) && _participantes.length >= maxCarriles) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: RCColors.red,
          content: Text('Solo puedes añadir $maxCarriles participantes'),
        ),
      );
      return;
    }

    setState(() {
      if (_isSelected(j)) {
        _participantes.removeWhere((p) => p.jugador.id == j.id);
        _recalcularCarriles();
      } else {
        _participantes.add(_ParticipanteConfig(
          jugador: j,
          carril: _participantes.length + 1,
        ));
      }
    });
  }

  void _recalcularCarriles() {
    for (int i = 0; i < _participantes.length; i++) {
      _participantes[i].carril = i + 1;
    }
  }

  bool get _canStart =>
      _carreraSeleccionada != null &&
      _participantes.length == _carreraSeleccionada!.circuito!.carriles &&
      _participantes.isNotEmpty &&
      _participantes.every((p) => p.coche != null) &&
      _sensorsReady;

  

  void _iniciarCarrera() {
    if (!_canStart) return;
    iniciarCarreraEnCurso(
      context,
      carrera: _carreraSeleccionada!,
      participantes: _participantes
          .map((p) => (jugador: p.jugador, coche: p.coche, carril: p.carril))
          .toList(),
      sensores: _sensorDetectedStates,
      bluetoothService: _bluetoothService,
    );
  }

  

  void _onCarreraSelected(Carrera? c) {
    _stopSensorDetection();
    _bluetoothService.disconnectDevice();
    setState(() {
      _carreraSeleccionada = c;
      _participantes.clear();
      _recalcularCarriles();
    });
  }

  

  Future<void> _onScanPressed() async {
    if (_carreraSeleccionada == null) return;

    
    _sensorSub?.cancel();
    _statusSub?.cancel();
    _errorSub?.cancel();
    _sensorSub = _statusSub = _errorSub = null;
    _bluetoothService.stopScan();

    
    _bluetoothService.resetSensorStates();
    setState(() {
      _sensorStates.clear();
      _sensorDetectedStates.clear();
      _sensorsReady = false;
      _bleError = null;
    });

    await _startSensorDetection(_carreraSeleccionada!.circuito!.carriles);
  }

  Future<void> _startSensorDetection(int carriles) async {
    final ok = await _bluetoothService.initBluetooth();
    if (!ok) return;

    
    _statusSub = _bluetoothService.statusStream.listen((status) {
      if (!mounted) return;
      setState(() {
        _bleStatus = status;
        
        if (status == BleStatus.connected || status == BleStatus.scanning) {
          _bleError = null;
        }
      });
    });

    
    _errorSub = _bluetoothService.errorStream.listen((msg) {
      if (!mounted) return;
      setState(() => _bleError = msg);
    });

    
    
    _sensorSub = _bluetoothService.sensorStream.listen((snapshot) {
      if (!mounted) return;
      setState(() {
        _sensorStates = {
          for (final e in snapshot.entries) e.key + 1: e.value,
        };

        
        for (final e in _sensorStates.entries) {
          if (e.value) _sensorDetectedStates[e.key] = true;
        }

        _sensorsReady = List.generate(
          carriles,
          (i) => _sensorDetectedStates[i + 1] ?? false,
        ).every((v) => v);
      });
    });

    await _bluetoothService.startScan();
  }

  void _stopSensorDetection() {
    _sensorSub?.cancel();
    _statusSub?.cancel();
    _errorSub?.cancel();
    _sensorSub = _statusSub = _errorSub = null;
    _bluetoothService.stopScan();
    setState(() {
      _sensorStates.clear();
      _sensorDetectedStates.clear();
      _sensorsReady = false;
      _bleStatus = BleStatus.idle;
      _bleError = null;
    });
  }

  

  @override
  Widget build(BuildContext context) {
    final carreras = context.watch<CarrerasProvider>().items;
    final jugadores = context.watch<JugadoresProvider>().items;
    final coches = context.watch<CochesProvider>().items;

    return Scaffold(
      backgroundColor: RCColors.bg,
      appBar: RCAppBar(club: widget.club),
      drawer: RCDrawer(
        selectedIndex: 0,
        items: [
          RCNavItem(icon: Icons.home_rounded,           label: 'Inicio',        screen: const HomeScreen()),
          RCNavItem(icon: Icons.people_rounded,          label: 'Jugadores',     screen: JugadoresScreen(club: widget.club)),
          RCNavItem(icon: Icons.flag_rounded,            label: 'Carreras',      screen: CarrerasScreen(club: widget.club)),
          RCNavItem(icon: Icons.map_rounded,             label: 'Circuitos',     screen: CircuitosScreen(club: widget.club)),
          RCNavItem(icon: Icons.emoji_events_rounded,    label: 'Campeonatos',   screen: CampeonatosScreen(club: widget.club)),
          RCNavItem(icon: Icons.military_tech_rounded,   label: 'Logros',        screen: LogrosScreen(club: widget.club)),
          RCNavItem(icon: Icons.directions_car_rounded,  label: 'Coches',        screen: CochesScreen(club: widget.club)),
          RCNavItem(icon: Icons.bar_chart_rounded,       label: 'Estadísticas',  screen: const Placeholder()),
          RCNavItem(icon: Icons.settings_rounded,        label: 'Ajustes',       screen: const Placeholder()),
          RCNavItem(icon: Icons.help_outline_rounded,    label: 'Ayuda',         screen: const Placeholder()),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const RCSectionHeader(
                title: 'Configurar Carrera',
                subtitle: 'Selecciona la carrera y los participantes',
              ),
              const SizedBox(height: 22),

              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  
                  Expanded(
                    child: Column(
                      children: [
                        _SectionCard(
                          icon: Icons.flag_rounded,
                          title: 'Seleccionar Carrera',
                          subtitle: 'Elige la carrera a disputar',
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const _FieldLabel('Carrera'),
                              _CarreraDropdown(
                                carreras: carreras,
                                selected: _carreraSeleccionada,
                                onChanged: _onCarreraSelected,
                              ),
                              if (_carreraSeleccionada != null) ...[
                                const SizedBox(height: 10),
                                _CarreraPreview(carrera: _carreraSeleccionada!),
                                const SizedBox(height: 12),

                                _SensorPanel(
                                  carriles: _carreraSeleccionada!.circuito!.carriles,
                                  sensorStates: _sensorDetectedStates,
                                  bleStatus: _bleStatus,
                                  sensorsReady: _sensorsReady,
                                  bleError: _bleError,
                                  onScan: _onScanPressed,
                                ),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),

                        _SectionCard(
                          icon: Icons.people_rounded,
                          title: 'Jugadores del Club',
                          subtitle: 'Toca para seleccionar participantes',
                          child: jugadores.isEmpty
                              ? const _LoadingState('Cargando jugadores...')
                              : Column(
                                  children: jugadores
                                      .map((j) => _JugadorItem(
                                            jugador: j,
                                            isSelected: _isSelected(j),
                                            onTap: () => _toggleJugador(j),
                                          ))
                                      .toList(),
                                ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(width: 16),

                  
                  Expanded(
                    child: _SectionCard(
                      icon: Icons.settings_rounded,
                      title: 'Configurar Participantes',
                      subtitle: 'Asigna coche y carril a cada piloto',
                      child: _participantes.isEmpty
                          ? const _EmptyParticipantes()
                          : Column(
                              children: _participantes
                                  .map((p) => _ParticipanteCard(
                                        participante: p,
                                        coches: coches,
                                        onCocheChanged: (c) =>
                                            setState(() => p.coche = c),
                                        onCarrilChanged: (carril) =>
                                            setState(() => p.carril = carril),
                                        onRemove: () =>
                                            _toggleJugador(p.jugador),
                                      ))
                                  .toList(),
                            ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              _BottomBar(
                participantes: _participantes.length,
                canStart: _canStart,
                onStart: _iniciarCarrera,
              ),
            ],
          ),
        ),
      ),
    );
  }
}



class _SensorPanel extends StatelessWidget {
  final int carriles;
  final Map<int, bool> sensorStates;
  final BleStatus bleStatus;
  final bool sensorsReady;
  final String? bleError;
  final VoidCallback onScan;

  const _SensorPanel({
    required this.carriles,
    required this.sensorStates,
    required this.bleStatus,
    required this.sensorsReady,
    this.bleError,
    required this.onScan,
  });

  bool get _isScanning   => bleStatus == BleStatus.scanning;
  bool get _isConnecting => bleStatus == BleStatus.connecting;
  bool get _isBusy       => _isScanning || _isConnecting;
  bool get _hasError     => bleStatus == BleStatus.error || bleError != null;

  Color get _pillColor {
    if (sensorsReady)   return const Color(0xFF22C55E);
    if (_isConnecting)  return const Color(0xFFFF6B35);
    if (_isScanning)    return const Color(0xFFFFB800);
    if (_hasError)      return RCColors.red;
    final n = sensorStates.values.where((v) => v).length;
    if (n > 0)          return const Color(0xFF4A9EFF);
    return RCColors.textSecondary;
  }

  String get _pillText {
    if (sensorsReady)   return 'Todos listos';
    if (_isConnecting)  return 'Conectando...';
    if (_isScanning)    return 'Escaneando BLE...';
    if (_hasError)      return 'Error BLE';
    final n = sensorStates.values.where((v) => v).length.clamp(0, carriles);
    if (n > 0)          return '$n / $carriles detectados';
    return 'Sin conexión';
  }

  @override
  Widget build(BuildContext context) {
    final borderColor = sensorsReady
        ? const Color(0xFF22C55E).withOpacity(0.4)
        : (_hasError ? RCColors.red.withOpacity(0.3) : RCColors.cardBorder);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      decoration: BoxDecoration(
        color: RCColors.card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(children: [
              const Icon(Icons.sensors_rounded,
                  color: RCColors.textSecondary, size: 15),
              const SizedBox(width: 6),
              const Text(
                'SENSORES BLE',
                style: TextStyle(
                  color: RCColors.textSecondary,
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.8,
                ),
              ),
              const Spacer(),
              _StatusPill(
                color: _pillColor,
                text: _pillText,
                animated: _isBusy,
              ),
            ]),
          ),

          const Divider(height: 1, color: RCColors.cardBorder),

          
          if (_hasError && bleError != null)
            Container(
              width: double.infinity,
              margin: const EdgeInsets.fromLTRB(12, 10, 12, 0),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
              decoration: BoxDecoration(
                color: RCColors.red.withOpacity(0.08),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: RCColors.red.withOpacity(0.25)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(top: 1),
                    child: Icon(Icons.error_outline_rounded,
                        color: RCColors.red, size: 14),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      bleError!,
                      style: const TextStyle(
                          color: RCColors.red, fontSize: 11, height: 1.4),
                    ),
                  ),
                ],
              ),
            ),

          
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: List.generate(carriles, (i) {
                    final carril = i + 1;
                    return SensorCard(
                      carril: carril,
                      detected: sensorStates[carril] ?? false,
                      scanning: _isBusy,
                    );
                  }),
                ),

                
                if (!sensorsReady && _isBusy) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 8),
                    decoration: BoxDecoration(
                      color: RCColors.surface,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: _isConnecting
                            ? const Color(0xFFFF6B35).withOpacity(0.2)
                            : const Color(0xFFFFB800).withOpacity(0.2),
                      ),
                    ),
                    child: Row(children: [
                      Icon(
                        _isConnecting
                            ? Icons.bluetooth_connected_rounded
                            : Icons.info_outline_rounded,
                        color: _isConnecting
                            ? const Color(0xFFFF6B35)
                            : const Color(0xFFFFB800),
                        size: 14,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _isConnecting
                              ? 'Estableciendo conexión con el Arduino...'
                              : 'Escaneando en busca de sensores BLE...',
                          style: TextStyle(
                            color: _isConnecting
                                ? const Color(0xFFFF6B35)
                                : const Color(0xFFFFB800),
                            fontSize: 10,
                            height: 1.3,
                          ),
                        ),
                      ),
                    ]),
                  ),
                ],
              ],
            ),
          ),

          
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
            child: _ScanButton(
              bleStatus: bleStatus,
              sensorsReady: sensorsReady,
              onPressed: onScan,
            ),
          ),
        ],
      ),
    );
  }
}



class _StatusPill extends StatefulWidget {
  final Color color;
  final String text;
  final bool animated;

  const _StatusPill({
    required this.color,
    required this.text,
    required this.animated,
  });

  @override
  State<_StatusPill> createState() => _StatusPillState();
}

class _StatusPillState extends State<_StatusPill>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _blink;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _blink = Tween<double>(begin: 0.3, end: 1.0).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut),
    );
    _syncAnimation();
  }

  @override
  void didUpdateWidget(_StatusPill old) {
    super.didUpdateWidget(old);
    if (old.animated != widget.animated) _syncAnimation();
  }

  void _syncAnimation() {
    if (widget.animated) {
      _ctrl.repeat(reverse: true);
    } else {
      _ctrl
        ..stop()
        ..value = 1.0;
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: widget.color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: widget.color.withOpacity(0.3)),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        AnimatedBuilder(
          animation: _blink,
          builder: (_, __) => Opacity(
            opacity: widget.animated ? _blink.value : 1.0,
            child: Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(
                  shape: BoxShape.circle, color: widget.color),
            ),
          ),
        ),
        const SizedBox(width: 5),
        Text(
          widget.text,
          style: TextStyle(
            color: widget.color,
            fontSize: 10,
            fontWeight: FontWeight.w700,
          ),
        ),
      ]),
    );
  }
}



class SensorCard extends StatefulWidget {
  final int carril;
  final bool detected;
  final bool scanning;

  const SensorCard({
    super.key,
    required this.carril,
    required this.detected,
    required this.scanning,
  });

  @override
  State<SensorCard> createState() => _SensorCardState();
}

class _SensorCardState extends State<SensorCard> with TickerProviderStateMixin {
  late final AnimationController _pulseCtrl;
  late final Animation<double> _pulseAnim;

  late final AnimationController _detectCtrl;
  late final Animation<double> _scaleAnim;

  late final AnimationController _rippleCtrl;
  late final Animation<double> _rippleAnim;

  @override
  void initState() {
    super.initState();

    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    );
    _pulseAnim = Tween<double>(begin: 0.25, end: 0.85).animate(
      CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut),
    );

    _detectCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 350),
    );
    _scaleAnim = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.12), weight: 40),
      TweenSequenceItem(tween: Tween(begin: 1.12, end: 1.0), weight: 60),
    ]).animate(CurvedAnimation(parent: _detectCtrl, curve: Curves.easeOut));

    _rippleCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _rippleAnim = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _rippleCtrl, curve: Curves.easeOut),
    );

    if (widget.scanning && !widget.detected) {
      _pulseCtrl.repeat(reverse: true);
    }
  }

  @override
  void didUpdateWidget(SensorCard old) {
    super.didUpdateWidget(old);

    
    if (widget.detected && !old.detected) {
      _pulseCtrl.stop();
      _detectCtrl.forward(from: 0);
      _rippleCtrl.forward(from: 0);
    }

    
    if (!widget.detected) {
      if (widget.scanning && !_pulseCtrl.isAnimating) {
        _pulseCtrl.repeat(reverse: true);
      } else if (!widget.scanning) {
        _pulseCtrl.stop();
        _pulseCtrl.value = 0;
      }
    }
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    _detectCtrl.dispose();
    _rippleCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = _colorCarril(widget.carril);

    return ScaleTransition(
      scale: _scaleAnim,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        width: 80,
        height: 90,
        decoration: BoxDecoration(
          color: widget.detected ? color.withOpacity(0.12) : RCColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: widget.detected
                ? color
                : (widget.scanning
                    ? color.withOpacity(0.3)
                    : RCColors.cardBorder),
            width: widget.detected ? 2 : 1,
          ),
          boxShadow: widget.detected
              ? [BoxShadow(color: color.withOpacity(0.25), blurRadius: 14, spreadRadius: 1)]
              : null,
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            
            AnimatedBuilder(
              animation: _rippleAnim,
              builder: (_, __) {
                final r = _rippleAnim.value;
                if (r == 0) return const SizedBox.shrink();
                return Opacity(
                  opacity: (1 - r) * 0.6,
                  child: Container(
                    width: 80 * r,
                    height: 90 * r,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: color, width: 2),
                    ),
                  ),
                );
              },
            ),
            
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: widget.detected
                        ? color
                        : (widget.scanning
                            ? color.withOpacity(0.15)
                            : RCColors.card),
                    border: Border.all(
                      color: widget.detected
                          ? color
                          : (widget.scanning
                              ? color.withOpacity(0.5)
                              : RCColors.cardBorder),
                      width: 1.5,
                    ),
                  ),
                  child: Center(
                    child: Text(
                      '${widget.carril}',
                      style: TextStyle(
                        color: widget.detected
                            ? Colors.white
                            : (widget.scanning ? color : RCColors.textSecondary),
                        fontWeight: FontWeight.w800,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                _SensorIcon(
                  color: color,
                  detected: widget.detected,
                  scanning: widget.scanning,
                  pulseAnim: _pulseAnim,
                ),
                const SizedBox(height: 4),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  child: Text(
                    widget.detected
                        ? 'LISTO'
                        : (widget.scanning ? 'BUSCANDO' : 'OFFLINE'),
                    key: ValueKey(
                        widget.detected ? 'r' : (widget.scanning ? 's' : 'o')),
                    style: TextStyle(
                      color: widget.detected
                          ? color
                          : (widget.scanning
                              ? color.withOpacity(0.7)
                              : RCColors.textSecondary),
                      fontSize: 8,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}



class _SensorIcon extends StatelessWidget {
  final Color color;
  final bool detected;
  final bool scanning;
  final Animation<double> pulseAnim;

  const _SensorIcon({
    required this.color,
    required this.detected,
    required this.scanning,
    required this.pulseAnim,
  });

  @override
  Widget build(BuildContext context) {
    if (detected) {
      return Icon(Icons.sensors_rounded, color: color, size: 18);
    }
    if (scanning) {
      return AnimatedBuilder(
        animation: pulseAnim,
        builder: (_, __) => Opacity(
          opacity: pulseAnim.value,
          child: Icon(Icons.sensors_rounded,
              color: color.withOpacity(0.8), size: 18),
        ),
      );
    }
    return Icon(Icons.sensors_off_rounded,
        color: RCColors.textSecondary.withOpacity(0.4), size: 18);
  }
}



class _ScanButton extends StatelessWidget {
  final BleStatus bleStatus;
  final bool sensorsReady;
  final VoidCallback onPressed;

  const _ScanButton({
    required this.bleStatus,
    required this.sensorsReady,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final bool isScanning   = bleStatus == BleStatus.scanning;
    final bool isConnecting = bleStatus == BleStatus.connecting;
    final bool busy         = isScanning || isConnecting;
    final bool hasError     = bleStatus == BleStatus.error;

    final Color bgColor;
    final Color textColor;
    final IconData icon;
    final String label;

    if (sensorsReady) {
      bgColor   = const Color(0xFF22C55E).withOpacity(0.12);
      textColor = const Color(0xFF22C55E);
      icon      = Icons.check_circle_rounded;
      label     = 'Sensores verificados';
    } else if (isConnecting) {
      bgColor   = const Color(0xFFFF6B35).withOpacity(0.10);
      textColor = const Color(0xFFFF6B35);
      icon      = Icons.bluetooth_connected_rounded;
      label     = 'Conectando al Arduino...';
    } else if (isScanning) {
      bgColor   = RCColors.surface;
      textColor = RCColors.textSecondary;
      icon      = Icons.radar_rounded;
      label     = 'Escaneando...';
    } else if (hasError) {
      bgColor   = RCColors.red.withOpacity(0.10);
      textColor = RCColors.red;
      icon      = Icons.refresh_rounded;
      label     = 'Reintentar escaneo';
    } else {
      bgColor   = RCColors.red.withOpacity(0.10);
      textColor = RCColors.red;
      icon      = Icons.bluetooth_searching_rounded;
      label     = 'Escanear Sensores';
    }

    final Color borderColor = sensorsReady
        ? const Color(0xFF22C55E).withOpacity(0.3)
        : (busy
            ? RCColors.cardBorder
            : RCColors.red.withOpacity(hasError ? 0.4 : 0.3));

    return GestureDetector(
      onTap: (!busy && !sensorsReady) ? onPressed : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        height: 40,
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: borderColor),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (busy)
              SizedBox(
                width: 14,
                height: 14,
                child: CircularProgressIndicator(
                    strokeWidth: 2, color: textColor),
              )
            else
              Icon(icon, color: textColor, size: 16),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                  color: textColor,
                  fontSize: 12,
                  fontWeight: FontWeight.w700),
            ),
          ],
        ),
      ),
    );
  }
}



class _SectionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Widget child;

  const _SectionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: RCColors.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: RCColors.cardBorder),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              color: RCColors.tableHeader,
              child: Row(children: [
                Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    color: RCColors.red,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(icon, color: Colors.white, size: 16),
                ),
                const SizedBox(width: 10),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        style: const TextStyle(
                            color: RCColors.textPrimary,
                            fontSize: 13,
                            fontWeight: FontWeight.w700)),
                    Text(subtitle,
                        style: const TextStyle(
                            color: RCColors.textSecondary, fontSize: 11)),
                  ],
                ),
              ]),
            ),
            Padding(
              padding: const EdgeInsets.all(14),
              child: child,
            ),
          ],
        ),
      ),
    );
  }
}



class _CarreraDropdown extends StatelessWidget {
  final List<Carrera> carreras;
  final Carrera? selected;
  final ValueChanged<Carrera?> onChanged;

  const _CarreraDropdown({
    required this.carreras,
    required this.selected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final disponibles = carreras
        .where((c) => c.estado == 'PENDIENTE' || c.estado == 'EN_CURSO')
        .toList();

    return Container(
      decoration: BoxDecoration(
        color: RCColors.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
            color: selected != null ? RCColors.red : RCColors.cardBorder),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<Carrera>(
          value: disponibles.where((c) => c.id == selected?.id).firstOrNull,
          hint: const Padding(
            padding: EdgeInsets.symmetric(horizontal: 12),
            child: Text('Selecciona una carrera',
                style: TextStyle(
                    color: RCColors.textSecondary, fontSize: 13)),
          ),
          isExpanded: true,
          dropdownColor: RCColors.card,
          borderRadius: BorderRadius.circular(10),
          padding: const EdgeInsets.symmetric(horizontal: 12),
          icon: const Icon(Icons.keyboard_arrow_down_rounded,
              color: RCColors.textSecondary),
          items: disponibles
              .map((c) => DropdownMenuItem<Carrera>(
                    value: c,
                    child: Text(c.nombre,
                        style: const TextStyle(
                            color: RCColors.textPrimary, fontSize: 13),
                        overflow: TextOverflow.ellipsis),
                  ))
              .toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }
}



class _CarreraPreview extends StatelessWidget {
  final Carrera carrera;
  const _CarreraPreview({required this.carrera});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: RCColors.surface,
        borderRadius: BorderRadius.circular(9),
        border: Border.all(color: RCColors.cardBorder),
      ),
      child: Column(children: [
        _PreviewRow('Circuito', carrera.circuito!.nombre),
        _PreviewRow('Vueltas', carrera.numVueltasLabel),
        _PreviewRow('Tipo', carrera.tipoLabel),
        _PreviewRow('Carriles', '${carrera.circuito!.carriles}'),
      ]),
    );
  }
}

class _PreviewRow extends StatelessWidget {
  final String label;
  final String value;
  const _PreviewRow(this.label, this.value);

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label,
                style: const TextStyle(
                    color: RCColors.textSecondary, fontSize: 11)),
            Text(value,
                style: const TextStyle(
                    color: RCColors.textPrimary,
                    fontSize: 11,
                    fontWeight: FontWeight.w700)),
          ],
        ),
      );
}



class _JugadorItem extends StatelessWidget {
  final Jugador jugador;
  final bool isSelected;
  final VoidCallback onTap;

  const _JugadorItem({
    required this.jugador,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        margin: const EdgeInsets.only(bottom: 6),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? RCColors.red.withOpacity(0.08) : RCColors.surface,
          borderRadius: BorderRadius.circular(9),
          border: Border.all(
            color: isSelected ? RCColors.red : RCColors.cardBorder,
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Row(children: [
          (jugador.avatarUrl != null && jugador.avatarUrl!.isNotEmpty)
              ? ClipOval(
                  child: Image.asset(
                    'assets/avatars/${jugador.avatarUrl}.png',
                    width: 30,
                    height: 30,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) =>
                        RCAvatar.fromName(jugador.nombre, size: 30),
                  ),
                )
              : RCAvatar.fromName(jugador.nombre, size: 30),
          const SizedBox(width: 10),
          Expanded(
            child: Text(jugador.nombre,
                style: const TextStyle(
                    color: RCColors.textPrimary,
                    fontSize: 13,
                    fontWeight: FontWeight.w600),
                overflow: TextOverflow.ellipsis),
          ),
          AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            width: 20,
            height: 20,
            decoration: BoxDecoration(
              color: isSelected ? RCColors.red : Colors.transparent,
              borderRadius: BorderRadius.circular(5),
              border: Border.all(
                  color: isSelected ? RCColors.red : RCColors.cardBorder),
            ),
            child: isSelected
                ? const Icon(Icons.check_rounded, color: Colors.white, size: 13)
                : null,
          ),
        ]),
      ),
    );
  }
}



class _ParticipanteCard extends StatelessWidget {
  final _ParticipanteConfig participante;
  final List<Coche> coches;
  final ValueChanged<Coche?> onCocheChanged;
  final ValueChanged<int> onCarrilChanged;
  final VoidCallback onRemove;

  const _ParticipanteCard({
    required this.participante,
    required this.coches,
    required this.onCocheChanged,
    required this.onCarrilChanged,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final color = _colorCarril(participante.carril);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: RCColors.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: RCColors.cardBorder),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                border:
                    Border(bottom: BorderSide(color: color.withOpacity(0.2))),
              ),
              child: Row(children: [
                Container(
                  width: 26,
                  height: 26,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: color.withOpacity(0.15),
                    border: Border.all(color: color, width: 1.5),
                  ),
                  child: Center(
                    child: Text('${participante.carril}',
                        style: TextStyle(
                            color: color,
                            fontSize: 11,
                            fontWeight: FontWeight.w800)),
                  ),
                ),
                const SizedBox(width: 8),
                (participante.jugador.avatarUrl != null &&
                        participante.jugador.avatarUrl!.isNotEmpty)
                    ? ClipOval(
                        child: Image.asset(
                          'assets/avatars/${participante.jugador.avatarUrl}.png',
                          width: 26,
                          height: 26,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => RCAvatar.fromName(
                              participante.jugador.nombre,
                              size: 26),
                        ),
                      )
                    : RCAvatar.fromName(participante.jugador.nombre, size: 26),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(participante.jugador.nombre,
                      style: const TextStyle(
                          color: RCColors.textPrimary,
                          fontSize: 12,
                          fontWeight: FontWeight.w700),
                      overflow: TextOverflow.ellipsis),
                ),
                GestureDetector(
                  onTap: onRemove,
                  child: Container(
                    width: 22,
                    height: 22,
                    decoration: BoxDecoration(
                      color: RCColors.red.withOpacity(0.12),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.close_rounded,
                        color: RCColors.red, size: 12),
                  ),
                ),
              ]),
            ),
            Padding(
              padding: const EdgeInsets.all(10),
              child: Row(children: [
                Expanded(
                  flex: 3,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const _FieldLabel('Coche'),
                      const SizedBox(height: 4),
                      coches.isEmpty
                          ? const Text('Sin coches',
                              style: TextStyle(
                                  color: RCColors.textSecondary, fontSize: 11))
                          : _StyledDropdown<Coche>(
                              value: coches
                                  .where((c) => c.id == participante.coche?.id)
                                  .firstOrNull,
                              hint: 'Sin coche',
                              items: coches
                                  .map((c) => DropdownMenuItem<Coche>(
                                        value: c,
                                        child: Text(
                                          '${c.marca} ${c.modelo} #${c.numero}',
                                          style: const TextStyle(
                                              color: RCColors.textPrimary,
                                              fontSize: 12),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ))
                                  .toList(),
                              onChanged: onCocheChanged,
                            ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                SizedBox(
                  width: 80,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const _FieldLabel('Carril'),
                      const SizedBox(height: 4),
                      _StyledDropdown<int>(
                        value: participante.carril,
                        hint: '1',
                        items: List.generate(4, (i) => i + 1)
                            .map((n) => DropdownMenuItem<int>(
                                  value: n,
                                  child: Text('$n',
                                      style: const TextStyle(
                                          color: RCColors.textPrimary,
                                          fontSize: 12)),
                                ))
                            .toList(),
                        onChanged: null,
                      ),
                    ],
                  ),
                ),
              ]),
            ),
          ],
        ),
      ),
    );
  }
}



class _StyledDropdown<T> extends StatelessWidget {
  final T? value;
  final String hint;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?>? onChanged;

  const _StyledDropdown({
    required this.value,
    required this.hint,
    required this.items,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 36,
      decoration: BoxDecoration(
        color: RCColors.card,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: RCColors.cardBorder),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T>(
          value: value,
          hint: Text(hint,
              style: const TextStyle(
                  color: RCColors.textSecondary, fontSize: 12)),
          isExpanded: true,
          dropdownColor: RCColors.card,
          borderRadius: BorderRadius.circular(8),
          padding: const EdgeInsets.symmetric(horizontal: 10),
          icon: const Icon(Icons.keyboard_arrow_down_rounded,
              color: RCColors.textSecondary, size: 16),
          items: items,
          onChanged: onChanged,
        ),
      ),
    );
  }
}



class _BottomBar extends StatelessWidget {
  final int participantes;
  final bool canStart;
  final VoidCallback onStart;

  const _BottomBar({
    required this.participantes,
    required this.canStart,
    required this.onStart,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            participantes == 0
                ? 'Selecciona una carrera y al menos un jugador'
                : '$participantes piloto${participantes != 1 ? 's' : ''} '
                    'listo${participantes != 1 ? 's' : ''} para correr',
            style: const TextStyle(
                color: RCColors.textSecondary, fontSize: 13),
          ),
        ),
        GestureDetector(
          onTap: canStart ? onStart : null,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            height: 48,
            padding: const EdgeInsets.symmetric(horizontal: 24),
            decoration: BoxDecoration(
              color: canStart ? RCColors.red : RCColors.redDark,
              borderRadius: BorderRadius.circular(12),
              boxShadow: canStart
                  ? const [
                      BoxShadow(
                          color: RCColors.redGlow,
                          blurRadius: 14,
                          offset: Offset(0, 4))
                    ]
                  : null,
            ),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Icon(Icons.flag_rounded,
                  color: canStart ? Colors.white : Colors.white38, size: 20),
              const SizedBox(width: 8),
              Text('Iniciar Carrera',
                  style: TextStyle(
                    color: canStart ? Colors.white : Colors.white38,
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  )),
            ]),
          ),
        ),
      ],
    );
  }
}



class _FieldLabel extends StatelessWidget {
  final String text;
  const _FieldLabel(this.text);

  @override
  Widget build(BuildContext context) => Text(
        text.toUpperCase(),
        style: const TextStyle(
            color: RCColors.textSecondary,
            fontSize: 10,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.6),
      );
}

class _EmptyParticipantes extends StatelessWidget {
  const _EmptyParticipantes();

  @override
  Widget build(BuildContext context) => const Padding(
        padding: EdgeInsets.symmetric(vertical: 32),
        child: Center(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Icon(Icons.person_add_outlined,
                color: RCColors.textSecondary, size: 40),
            SizedBox(height: 10),
            Text('Selecciona jugadores para configurarlos',
                style: TextStyle(
                    color: RCColors.textSecondary, fontSize: 12),
                textAlign: TextAlign.center),
          ]),
        ),
      );
}

class _LoadingState extends StatelessWidget {
  final String text;
  const _LoadingState(this.text);

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.all(20),
        child: Center(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const CircularProgressIndicator(
                color: RCColors.red, strokeWidth: 2),
            const SizedBox(height: 10),
            Text(text,
                style: const TextStyle(
                    color: RCColors.textSecondary, fontSize: 13)),
          ]),
        ),
      );
}