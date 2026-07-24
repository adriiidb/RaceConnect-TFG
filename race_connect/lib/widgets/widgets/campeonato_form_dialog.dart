import 'package:flutter/material.dart';
import 'package:race_connect/models/campeonato.dart';
import 'package:race_connect/models/carrera.dart';
import 'package:race_connect/models/jugador.dart';
import 'package:race_connect/services/carreras_service.dart';
import 'package:race_connect/services/campeonato_service.dart';
import 'package:race_connect/services/jugadores_service.dart';
import 'package:race_connect/services/storage_service.dart';
import 'package:race_connect/widgets/core/colors.dart';



Future<Campeonato?> showCampeonatoFormDialog(BuildContext context) {
  return showDialog<Campeonato>(
    context: context,
    barrierColor: Colors.black.withOpacity(0.7),
    builder: (_) => const CampeonatoFormDialog(),
  );
}

Future<Campeonato?> showEditCampeonatoDialog(
    BuildContext context, {required Campeonato campeonato}) {
  return showDialog<Campeonato>(
    context: context,
    barrierColor: Colors.black.withOpacity(0.7),
    builder: (_) => CampeonatoFormDialog(campeonato: campeonato),
  );
}



class CampeonatoFormDialog extends StatefulWidget {
  final Campeonato? campeonato;
  const CampeonatoFormDialog({super.key, this.campeonato});
  bool get isEditing => campeonato != null;

  @override
  State<CampeonatoFormDialog> createState() => _CampeonatoFormDialogState();
}

class _CampeonatoFormDialogState extends State<CampeonatoFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nombreCtrl;

  String _estado = 'PLANIFICADO';
  DateTime _fechaInicio = DateTime.now();
  DateTime _fechaFin = DateTime.now().add(const Duration(days: 180));
  bool _saving = false;

  List<Carrera> _carrerasDisponibles = [];
  List<Carrera> _selectedCarreras = [];
  bool _cargandoCarreras = false;
  String? _carrerasError;
  Set<int> _carrerasReservadas = {};

  List<Jugador> _selectedJugadores = [];

  
  
  Future<List<Jugador>>? _jugadoresFuture;

  @override
void initState() {
  super.initState();

  final c = widget.campeonato;

  _nombreCtrl = TextEditingController(text: c?.nombre ?? '');
  _estado = c?.estado ?? 'PLANIFICADO';
  _fechaInicio = c?.fechaInicio ?? DateTime.now();
  _fechaFin = c?.fechaFin ?? DateTime.now().add(const Duration(days: 180));
  _selectedCarreras = List.from(c?.listaCarreras ?? []);
  _loadCarreras();

  print(widget.campeonato?.listaParticipantes);

  _jugadoresFuture = _loadJugadores().then((jugadores) {
    final participanteIds = (c?.listaParticipantes ?? [])
        .map((p) => p.id)
        .toSet();
    _selectedJugadores = jugadores.where((j) {
      return participanteIds.contains(j.id);
    }).toList();
    return jugadores;
  });
}

  @override
  void dispose() {
    _nombreCtrl.dispose();
    super.dispose();
  }

  
  Future<void> _pickFechaInicio() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _fechaInicio,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
      builder: (ctx, child) => _dateTheme(ctx, child!),
    );
    if (picked != null) setState(() => _fechaInicio = picked);
  }

  Future<void> _pickFechaFin() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _fechaFin,
      firstDate: _fechaInicio,
      lastDate: DateTime(2035),
      builder: (ctx, child) => _dateTheme(ctx, child!),
    );
    if (picked != null) setState(() => _fechaFin = picked);
  }

  Future<void> _loadCarreras() async {
    setState(() {
      _cargandoCarreras = true;
      _carrerasError = null;
    });
    try {
      final idClubStr = await StorageService.read('idClub');
      final clubId = int.tryParse(idClubStr ?? '') ?? 0;
      final carreras = await CarrerasService.getCarrerasClub(clubId);
      final campeonatos = await CampeonatosService.getCampeonatosClub(clubId);
      final reservado = <int>{};
      for (final campeonato in campeonatos) {
        if (widget.campeonato != null && campeonato.id == widget.campeonato!.id) {
          continue;
        }
        for (final carrera in campeonato.listaCarreras) {
          reservado.add(carrera.id);
        }
      }
      if (!mounted) return;
      setState(() {
        
        _carrerasDisponibles = carreras
            .where((c) => c.estado.toUpperCase() == 'PENDIENTE')
            .toList();
        _carrerasReservadas = reservado;
        _cargandoCarreras = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _cargandoCarreras = false;
        _carrerasError = 'No se pudieron cargar las carreras';
      });
    }
  }

  Future<List<Jugador>> _loadJugadores() async {
    try {
      final idClubStr = await StorageService.read('idClub');
      final clubId = int.tryParse(idClubStr ?? '') ?? 0;
      return await JugadoresService.getPlayersClub(clubId);
    } catch (_) {
      throw 'Error al cargar jugadores';
    }
  }

  Widget _dateTheme(BuildContext ctx, Widget child) => Theme(
        data: ThemeData.dark().copyWith(
          colorScheme: const ColorScheme.dark(
            primary: RCColors.red,
            surface: RCColors.card,
          ),
        ),
        child: child,
      );

  String _fmtFecha(DateTime d) {
    const meses = ['', 'Ene', 'Feb', 'Mar', 'Abr', 'May', 'Jun',
                   'Jul', 'Ago', 'Sep', 'Oct', 'Nov', 'Dic'];
    return '${d.day} ${meses[d.month]} ${d.year}';
  }

  
  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) return;
    if (_fechaFin.isBefore(_fechaInicio)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('La fecha de fin debe ser posterior a la de inicio'),
          backgroundColor: RCColors.red,
        ),
      );
      return;
    }

    setState(() => _saving = true);
    try {
      final idClubStr = await StorageService.read('idClub');
      final clubId = int.tryParse(idClubStr ?? '') ?? 0;

      final campeonato = Campeonato(
        id: widget.isEditing ? widget.campeonato!.id : 0,
        clubId: clubId,
        nombre: _nombreCtrl.text.trim(),
        fechaInicio: _fechaInicio,
        fechaFin: _fechaFin,
        estado: _estado,
        listaCarreras: _selectedCarreras,
        totalCarreras: _selectedCarreras.length,
        totalParticipantes: _selectedJugadores.length,
        listaParticipantes: _selectedJugadores
            
      );

      
      
      
      
      
      
      
      
      
      
      
      
      
      
      
      
      
      
      

      if (mounted) Navigator.pop(context, campeonato);
    } catch (e) {
      setState(() => _saving = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: RCColors.red),
        );
      }
    }
  }

  
  void _showCarrerasDialog() {
    showDialog<void>(
      context: context,
      barrierColor: Colors.black.withOpacity(0.7),
      builder: (_) => StatefulBuilder(
        builder: (dialogCtx, setDialogState) {
          
          final disponibles = _carrerasDisponibles
              .where((c) => !_selectedCarreras.any((s) => s.id == c.id))
              .where((c) => !_carrerasReservadas.contains(c.id))
              .toList();

          
          Widget selectedCard(Carrera carrera, int position) {
            return GestureDetector(
              onTap: () {
                setDialogState(
                    () => _selectedCarreras.removeWhere((c) => c.id == carrera.id));
                setState(() {});
              },
              child: Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: RCColors.red.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: RCColors.red),
                ),
                child: Row(
                  children: [
                    
                    Container(
                      width: 26,
                      height: 26,
                      decoration: BoxDecoration(
                        color: RCColors.red,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Center(
                        child: Text(
                          '$position',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            carrera.nombre,
                            style: const TextStyle(
                              color: RCColors.textPrimary,
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            '${carrera.tipoLabel} · ${carrera.estadoLabel}',
                            style: const TextStyle(
                                color: RCColors.textSecondary, fontSize: 11),
                          ),
                        ],
                      ),
                    ),
                    
                    Container(
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        color: RCColors.red.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Icon(Icons.close_rounded,
                          size: 14, color: RCColors.red),
                    ),
                  ],
                ),
              ),
            );
          }

          
          Widget availableCard(Carrera carrera) {
            return GestureDetector(
              onTap: () {
                setDialogState(() => _selectedCarreras.add(carrera));
                setState(() {});
              },
              child: Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: RCColors.surface,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: RCColors.cardBorder),
                ),
                child: Row(
                  children: [
                    
                    Container(
                      width: 26,
                      height: 26,
                      decoration: BoxDecoration(
                        color: RCColors.card,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: RCColors.cardBorder),
                      ),
                      child: const Icon(Icons.add_rounded,
                          size: 14, color: RCColors.textSecondary),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            carrera.nombre,
                            style: const TextStyle(
                              color: RCColors.textPrimary,
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            '${carrera.tipoLabel} · ${carrera.estadoLabel}',
                            style: const TextStyle(
                                color: RCColors.textSecondary, fontSize: 11),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          return Dialog(
            backgroundColor: Colors.transparent,
            insetPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            child: Container(
              constraints:
                  const BoxConstraints(maxWidth: 600, maxHeight: 700),
              decoration: BoxDecoration(
                color: RCColors.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: RCColors.cardBorder),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 18, vertical: 16),
                    decoration: const BoxDecoration(
                      color: RCColors.card,
                      borderRadius:
                          BorderRadius.vertical(top: Radius.circular(16)),
                      border: Border(
                          bottom: BorderSide(color: RCColors.cardBorder)),
                    ),
                    child: Row(children: [
                      const Icon(Icons.flag_rounded,
                          color: RCColors.red, size: 24),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Seleccionar carreras',
                              style: TextStyle(
                                  color: RCColors.textPrimary,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800),
                            ),
                            Text(
                              '${_selectedCarreras.length} en el campeonato',
                              style: const TextStyle(
                                  color: RCColors.textSecondary, fontSize: 11),
                            ),
                          ],
                        ),
                      ),
                      GestureDetector(
                        onTap: () => Navigator.pop(dialogCtx),
                        child: Container(
                          width: 30,
                          height: 30,
                          decoration: BoxDecoration(
                            color: RCColors.card,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: RCColors.cardBorder),
                          ),
                          child: const Icon(Icons.close_rounded,
                              color: RCColors.textSecondary, size: 18),
                        ),
                      ),
                    ]),
                  ),

                  
                  Expanded(
                    child: _cargandoCarreras
                        ? const Center(
                            child: CircularProgressIndicator(
                                color: RCColors.red))
                        : _carrerasError != null
                            ? Center(
                                child: Text(_carrerasError!,
                                    style: const TextStyle(
                                        color: RCColors.red, fontSize: 13)))
                            : _carrerasDisponibles.isEmpty
                                ? const Center(
                                    child: Text('No hay carreras disponibles',
                                        style: TextStyle(
                                            color: RCColors.textSecondary,
                                            fontSize: 13)))
                                : SingleChildScrollView(
                                    padding: const EdgeInsets.all(16),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        
                                        if (_selectedCarreras.isNotEmpty) ...[
                                          _sectionLabel(
                                            'EN EL CAMPEONATO',
                                            '${_selectedCarreras.length}',
                                            RCColors.red,
                                          ),
                                          const SizedBox(height: 8),
                                          ...List.generate(
                                            _selectedCarreras.length,
                                            (i) => selectedCard(
                                                _selectedCarreras[i], i + 1),
                                          ),
                                          const SizedBox(height: 16),
                                          const Divider(
                                              color: RCColors.cardBorder,
                                              height: 1),
                                          const SizedBox(height: 16),
                                        ],

                                        
                                        _sectionLabel(
                                          'DISPONIBLES',
                                          '${disponibles.length}',
                                          RCColors.textSecondary,
                                        ),
                                        const SizedBox(height: 8),
                                        if (disponibles.isEmpty)
                                          const Padding(
                                            padding: EdgeInsets.symmetric(
                                                vertical: 12),
                                            child: Text(
                                              'Todas las carreras están añadidas',
                                              style: TextStyle(
                                                  color: RCColors.textSecondary,
                                                  fontSize: 12),
                                            ),
                                          )
                                        else
                                          ...disponibles
                                              .map(availableCard)
                                              .toList(),
                                      ],
                                    ),
                                  ),
                  ),

                  
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 18, vertical: 14),
                    decoration: const BoxDecoration(
                      border: Border(
                          top: BorderSide(color: RCColors.cardBorder)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        GestureDetector(
                          onTap: () => Navigator.pop(dialogCtx),
                          child: Container(
                            height: 38,
                            padding:
                                const EdgeInsets.symmetric(horizontal: 16),
                            decoration: BoxDecoration(
                              color: RCColors.card,
                              borderRadius: BorderRadius.circular(10),
                              border:
                                  Border.all(color: RCColors.cardBorder),
                            ),
                            child: const Center(
                              child: Text('Listo',
                                  style: TextStyle(
                                      color: RCColors.textSecondary,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700)),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  
  void _showJugadoresDialog() {
    showDialog<void>(
      context: context,
      barrierColor: Colors.black.withOpacity(0.7),
      builder: (_) => StatefulBuilder(
        builder: (dialogCtx, setDialogState) {
          return Dialog(
            backgroundColor: Colors.transparent,
            insetPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            child: Container(
              constraints:
                  const BoxConstraints(maxWidth: 600, maxHeight: 700),
              decoration: BoxDecoration(
                color: RCColors.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: RCColors.cardBorder),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 18, vertical: 16),
                    decoration: const BoxDecoration(
                      color: RCColors.card,
                      borderRadius:
                          BorderRadius.vertical(top: Radius.circular(16)),
                      border: Border(
                          bottom: BorderSide(color: RCColors.cardBorder)),
                    ),
                    child: Row(children: [
                      const Icon(Icons.people_rounded,
                          color: RCColors.iconBlue, size: 24),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Seleccionar jugadores',
                              style: TextStyle(
                                  color: RCColors.textPrimary,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800),
                            ),
                            Text(
                              '${_selectedJugadores.length} seleccionados',
                              style: const TextStyle(
                                  color: RCColors.textSecondary,
                                  fontSize: 11),
                            ),
                          ],
                        ),
                      ),
                      GestureDetector(
                        onTap: () => Navigator.pop(dialogCtx),
                        child: Container(
                          width: 30,
                          height: 30,
                          decoration: BoxDecoration(
                            color: RCColors.card,
                            borderRadius: BorderRadius.circular(8),
                            border:
                                Border.all(color: RCColors.cardBorder),
                          ),
                          child: const Icon(Icons.close_rounded,
                              color: RCColors.textSecondary, size: 18),
                        ),
                      ),
                    ]),
                  ),

                  
                  Expanded(
                    child: FutureBuilder<List<Jugador>>(
                      future: _jugadoresFuture,
                      builder: (ctx, snap) {
                        if (snap.connectionState == ConnectionState.waiting) {
                          return const Center(
                              child: CircularProgressIndicator(
                                  color: RCColors.red));
                        }
                        if (snap.hasError) {
                          return Center(
                              child: Text('Error: ${snap.error}',
                                  style: const TextStyle(
                                      color: RCColors.red, fontSize: 13)));
                        }
                        final jugadores = snap.data ?? [];
                        if (jugadores.isEmpty) {
                          return const Center(
                              child: Text('No hay jugadores disponibles',
                                  style: TextStyle(
                                      color: RCColors.textSecondary,
                                      fontSize: 13)));
                        }
                        return SingleChildScrollView(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: jugadores.map((jugador) {
                              final selected = _selectedJugadores
                                  .any((j) => j.id == jugador.id);

                              return GestureDetector(
                                onTap: () {
                                  setDialogState(() {
                                    if (selected) {
                                      _selectedJugadores.removeWhere(
                                          (j) => j.id == jugador.id);
                                    } else {
                                      _selectedJugadores.add(jugador);
                                    }
                                  });
                                  setState(() {});
                                },
                                child: Container(
                                  margin:
                                      const EdgeInsets.only(bottom: 8),
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: selected
                                        ? RCColors.red.withOpacity(0.08)
                                        : RCColors.surface,
                                    borderRadius:
                                        BorderRadius.circular(10),
                                    border: Border.all(
                                      color: selected
                                          ? RCColors.red
                                          : RCColors.cardBorder,
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      
                                      ClipRRect(
                                        borderRadius:
                                            BorderRadius.circular(8),
                                        child: (jugador.avatarUrl != null &&
                                                jugador.avatarUrl!.isNotEmpty)
                                            ? Image.asset(
                                                'assets/avatars/${jugador.avatarUrl}.png',
                                                width: 40,
                                                height: 40,
                                                fit: BoxFit.cover,
                                                errorBuilder: (_, __, ___) =>
                                                    _avatarFallback(jugador.nombre),
                                              )
                                            : _avatarFallback(jugador.nombre),
                                      ),
                                      const SizedBox(width: 10),
                                      
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              jugador.nombre,
                                              style: const TextStyle(
                                                color: RCColors.textPrimary,
                                                fontSize: 13,
                                                fontWeight: FontWeight.w700,
                                              ),
                                            ),
                                            const SizedBox(height: 3),
                                            Text(
                                              '${jugador.victorias} victorias',
                                              style: const TextStyle(
                                                  color:
                                                      RCColors.textSecondary,
                                                  fontSize: 11),
                                            ),
                                          ],
                                        ),
                                      ),
                                      
                                      Container(
                                        width: 20,
                                        height: 20,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                            color: selected
                                                ? RCColors.red
                                                : RCColors.cardBorder,
                                          ),
                                        ),
                                        child: selected
                                            ? const Icon(Icons.check_rounded,
                                                size: 14,
                                                color: RCColors.red)
                                            : null,
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        );
                      },
                    ),
                  ),

                  
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 18, vertical: 14),
                    decoration: const BoxDecoration(
                      border: Border(
                          top: BorderSide(color: RCColors.cardBorder)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        GestureDetector(
                          onTap: () => Navigator.pop(dialogCtx),
                          child: Container(
                            height: 38,
                            padding:
                                const EdgeInsets.symmetric(horizontal: 16),
                            decoration: BoxDecoration(
                              color: RCColors.card,
                              borderRadius: BorderRadius.circular(10),
                              border:
                                  Border.all(color: RCColors.cardBorder),
                            ),
                            child: const Center(
                              child: Text('Listo',
                                  style: TextStyle(
                                      color: RCColors.textSecondary,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700)),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 40),
      child: Container(
        width: 480,
        decoration: BoxDecoration(
          color: RCColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: RCColors.cardBorder),
        ),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                decoration: const BoxDecoration(
                  color: RCColors.card,
                  borderRadius:
                      BorderRadius.vertical(top: Radius.circular(16)),
                  border:
                      Border(bottom: BorderSide(color: RCColors.cardBorder)),
                ),
                child: Row(children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                        color: RCColors.red,
                        borderRadius: BorderRadius.circular(9)),
                    child: Icon(
                      widget.isEditing
                          ? Icons.edit_rounded
                          : Icons.emoji_events_rounded,
                      color: Colors.white,
                      size: 18,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.isEditing
                              ? 'Editar Campeonato'
                              : 'Nuevo Campeonato',
                          style: const TextStyle(
                              color: RCColors.textPrimary,
                              fontSize: 16,
                              fontWeight: FontWeight.w800),
                        ),
                        Text(
                          widget.isEditing
                              ? 'Modifica los datos del campeonato'
                              : 'Rellena los datos del nuevo campeonato',
                          style: const TextStyle(
                              color: RCColors.textSecondary, fontSize: 11),
                        ),
                      ],
                    ),
                  ),
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                          color: RCColors.card,
                          borderRadius: BorderRadius.circular(7),
                          border: Border.all(color: RCColors.cardBorder)),
                      child: const Icon(Icons.close_rounded,
                          color: RCColors.textSecondary, size: 15),
                    ),
                  ),
                ]),
              ),

              
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildFieldLabel('Nombre del campeonato'),
                      const SizedBox(height: 6),
                      TextFormField(
                        controller: _nombreCtrl,
                        validator: (v) =>
                            (v == null || v.trim().isEmpty)
                                ? 'El nombre es obligatorio'
                                : null,
                        style: const TextStyle(
                            color: RCColors.textPrimary, fontSize: 14),
                        decoration: _inputDecoration('Ej: Formula 1 2026'),
                      ),
                      const SizedBox(height: 16),

                      _buildFieldLabel('Contenido del Campeonato'),
                      const SizedBox(height: 8),
                      Row(children: [
                        Expanded(
                          child: GestureDetector(
                            onTap: _showCarrerasDialog,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  vertical: 12, horizontal: 16),
                              decoration: BoxDecoration(
                                color: RCColors.card,
                                borderRadius: BorderRadius.circular(10),
                                border:
                                    Border.all(color: RCColors.cardBorder),
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(Icons.flag_rounded,
                                      color: RCColors.red, size: 24),
                                  const SizedBox(height: 8),
                                  const Text('Añadir carreras',
                                      style: TextStyle(
                                          color: RCColors.textPrimary,
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700)),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${_selectedCarreras.length} seleccionadas',
                                    style: const TextStyle(
                                        color: RCColors.textSecondary,
                                        fontSize: 10),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: GestureDetector(
                            onTap: _showJugadoresDialog,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  vertical: 12, horizontal: 16),
                              decoration: BoxDecoration(
                                color: RCColors.card,
                                borderRadius: BorderRadius.circular(10),
                                border:
                                    Border.all(color: RCColors.cardBorder),
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(Icons.people_rounded,
                                      color: RCColors.iconBlue, size: 24),
                                  const SizedBox(height: 8),
                                  const Text('Añadir jugadores',
                                      style: TextStyle(
                                          color: RCColors.textPrimary,
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700)),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${_selectedJugadores.length} seleccionados',
                                    style: const TextStyle(
                                        color: RCColors.textSecondary,
                                        fontSize: 10),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ]),
                      const SizedBox(height: 16),

                      _buildFieldLabel('Fecha de inicio'),
                      const SizedBox(height: 8),
                      _buildDateButton(
                        icon: Icons.calendar_today_rounded,
                        label: _fmtFecha(_fechaInicio),
                        onTap: _pickFechaInicio,
                      ),
                      const SizedBox(height: 12),
                      _buildFieldLabel('Fecha de fin'),
                      const SizedBox(height: 8),
                      _buildDateButton(
                        icon: Icons.event_rounded,
                        label: _fmtFecha(_fechaFin),
                        onTap: _pickFechaFin,
                        accentColor: _fechaFin.isBefore(_fechaInicio)
                            ? RCColors.red
                            : null,
                      ),

                      if (_fechaFin.isBefore(_fechaInicio)) ...[
                        const SizedBox(height: 6),
                        const Text(
                          'La fecha de fin debe ser posterior a la de inicio',
                          style:
                              TextStyle(color: RCColors.red, fontSize: 11),
                        ),
                      ],

                      const SizedBox(height: 16),

                      if (!_fechaFin.isBefore(_fechaInicio))
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 10),
                          decoration: BoxDecoration(
                            color: RCColors.red.withOpacity(0.07),
                            borderRadius: BorderRadius.circular(9),
                            border: Border.all(
                                color: RCColors.red.withOpacity(0.2)),
                          ),
                          child: Row(children: [
                            const Icon(Icons.info_outline_rounded,
                                color: RCColors.red, size: 15),
                            const SizedBox(width: 8),
                            Text(
                              'Duración: ${_fechaFin.difference(_fechaInicio).inDays} días',
                              style: const TextStyle(
                                  color: RCColors.textSecondary,
                                  fontSize: 12),
                            ),
                          ]),
                        ),
                    ],
                  ),
                ),
              ),

              
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 18, vertical: 12),
                decoration: const BoxDecoration(
                  border:
                      Border(top: BorderSide(color: RCColors.cardBorder)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        height: 38,
                        padding:
                            const EdgeInsets.symmetric(horizontal: 16),
                        decoration: BoxDecoration(
                            color: RCColors.card,
                            borderRadius: BorderRadius.circular(8),
                            border:
                                Border.all(color: RCColors.cardBorder)),
                        child: const Center(
                          child: Text('Cancelar',
                              style: TextStyle(
                                  color: RCColors.textSecondary,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600)),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    GestureDetector(
                      onTap: _saving ? null : _guardar,
                      child: Container(
                        height: 38,
                        padding:
                            const EdgeInsets.symmetric(horizontal: 18),
                        decoration: BoxDecoration(
                          color: RCColors.red,
                          borderRadius: BorderRadius.circular(8),
                          boxShadow: const [
                            BoxShadow(
                                color: RCColors.redGlow, blurRadius: 10),
                          ],
                        ),
                        child: Center(
                          child: _saving
                              ? const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                      color: Colors.white, strokeWidth: 2))
                              : Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      widget.isEditing
                                          ? Icons.save_rounded
                                          : Icons.check_rounded,
                                      color: Colors.white,
                                      size: 15,
                                    ),
                                    const SizedBox(width: 5),
                                    Text(
                                      widget.isEditing
                                          ? 'Guardar Cambios'
                                          : 'Crear Campeonato',
                                      style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 13,
                                          fontWeight: FontWeight.w700),
                                    ),
                                  ],
                                ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  

  
  Widget _sectionLabel(String title, String count, Color color) {
    return Row(
      children: [
        Text(
          title,
          style: TextStyle(
            color: color,
            fontSize: 10,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.7,
          ),
        ),
        const SizedBox(width: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
          decoration: BoxDecoration(
            color: color.withOpacity(0.12),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(
            count,
            style: TextStyle(
              color: color,
              fontSize: 10,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ],
    );
  }

  
  Widget _avatarFallback(String nombre) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: RCColors.red.withOpacity(0.15),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Center(
        child: Text(
          nombre.isNotEmpty ? nombre[0].toUpperCase() : '?',
          style: const TextStyle(
            color: RCColors.red,
            fontSize: 16,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }

  Widget _buildFieldLabel(String text) => Text(
        text.toUpperCase(),
        style: const TextStyle(
            color: RCColors.textSecondary,
            fontSize: 11,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.6),
      );

  InputDecoration _inputDecoration(String hint) => InputDecoration(
        hintText: hint,
        hintStyle:
            const TextStyle(color: RCColors.textSecondary, fontSize: 14),
        filled: true,
        fillColor: RCColors.card,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: RCColors.cardBorder)),
        enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: RCColors.cardBorder)),
        focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: RCColors.red)),
        errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: RCColors.red)),
        focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: RCColors.red)),
        errorStyle: const TextStyle(color: RCColors.red, fontSize: 11),
      );

  Widget _buildDateButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    Color? accentColor,
  }) {
    final borderColor = accentColor ?? RCColors.cardBorder;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        decoration: BoxDecoration(
          color: RCColors.card,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: borderColor),
        ),
        child: Row(children: [
          Icon(icon, color: RCColors.textSecondary, size: 16),
          const SizedBox(width: 10),
          Text(label,
              style: const TextStyle(
                  color: RCColors.textPrimary, fontSize: 14)),
          const Spacer(),
          const Icon(Icons.keyboard_arrow_down_rounded,
              color: RCColors.textSecondary, size: 18),
        ]),
      ),
    );
  }
}