import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:race_connect/models/campeonato.dart';
import 'package:race_connect/models/participante-campeonato.dart';
import 'package:race_connect/providers/jugador_provider.dart';
import 'package:race_connect/services/participante-campeonato_service.dart';
import 'package:race_connect/models/jugador.dart';
import 'package:race_connect/widgets/core/colors.dart';
import 'package:race_connect/widgets/widgets/rc_app_bar.dart';

class ResultadosCampeonatoScreen extends StatefulWidget {
  final Campeonato campeonato;

  const ResultadosCampeonatoScreen({super.key, required this.campeonato});

  @override
  State<ResultadosCampeonatoScreen> createState() =>
      _ResultadosCampeonatoScreenState();
}

class _ResultadosCampeonatoScreenState
    extends State<ResultadosCampeonatoScreen> {
  late Future<List<ParticipanteCampeonato>> _future;

  @override
  void initState() {
    super.initState();
    _future =
        ParticipanteCampeonatoService.getByCampeonato(widget.campeonato.id);
  }

  @override
  Widget build(BuildContext context) {
    final jugadores = context.watch<JugadoresProvider>().items;

    return Scaffold(
      appBar: RCAppBar(
        showBack: true,
        onBack: () => Navigator.of(context).pop(),
      ),
      backgroundColor: RCColors.bg,
      body: FutureBuilder<List<ParticipanteCampeonato>>(
        future: _future,
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snap.hasError) {
            return Center(child: Text('Error: ${snap.error}'));
          }
          final items = snap.data ?? [];
          if (items.isEmpty) {
            return const Center(
                child: Text('No hay resultados registrados.'));
          }

          items.sort((a, b) =>
              a.posicionCampeonato.compareTo(b.posicionCampeonato));

          return _ChampionshipTable(items: items, jugadores: jugadores);
        },
      ),
    );
  }
}




class _ChampionshipTable extends StatelessWidget {
  final List<ParticipanteCampeonato> items;
  final List<Jugador> jugadores;

  const _ChampionshipTable({
    required this.items,
    required this.jugadores,
  });

  String _driverName(int id) {
    try {
      return jugadores.firstWhere((j) => j.id == id).nombre;
    } catch (_) {
      return '#$id';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 14),
          child: Text(
            'CLASIFICACIÓN',
            style: TextStyle(
              color: Colors.white.withOpacity(0.9),
              fontSize: 13,
              fontWeight: FontWeight.w700,
              letterSpacing: 3,
            ),
          ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Column(
                  children: [
                    _TableHeader(),
                    ...items.asMap().entries.map((e) => _TableRow(
                          item: e.value,
                          driverName: _driverName(e.value.jugadorId),
                          index: e.key,
                        )),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}




class _TableHeader extends StatelessWidget {
  const _TableHeader();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 40,
      decoration: BoxDecoration(
        color: RCColors.tableHeader,
        border: Border(
          bottom: BorderSide(color: Colors.white.withOpacity(0.08)),
        ),
      ),
      child: Row(
        children: [
          _cell('POS', width: 56, center: true),
          _cell('PILOTO', width: null, flex: 1),
          _cell('PTS', width: 72, center: true, highlighted: true),
        ],
      ),
    );
  }

  Widget _cell(String text,
      {double? width, int? flex, bool center = false, bool highlighted = false}) {
    final content = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Text(
        text,
        textAlign: center ? TextAlign.center : TextAlign.left,
        style: TextStyle(
          color: highlighted
              ? RCColors.card
              : Colors.white.withOpacity(0.4),
          fontSize: 11,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.5,
        ),
      ),
    );

    if (flex != null) return Expanded(child: content);
    return SizedBox(width: width, child: content);
  }
}




class _TableRow extends StatelessWidget {
  final ParticipanteCampeonato item;
  final String driverName;
  final int index;

  const _TableRow({
    required this.item,
    required this.driverName,
    required this.index,
  });

  static const _podiumColors = [
    Color(0xFFFFD700), 
    Color(0xFFB8C5D0), 
    Color(0xFFBF8970), 
  ];

  bool get _isPodium => index < 3;
  Color get _accentColor =>
      _isPodium ? _podiumColors[index] : RCColors.card;

  @override
  Widget build(BuildContext context) {
    final bg = index.isEven
        ? RCColors.tableRow
        : RCColors.tableRowAlt;

    return Container(
      height: 56,
      decoration: BoxDecoration(
        color: bg,
        border: _isPodium
            ? Border(left: BorderSide(color: _accentColor, width: 3))
            : null,
      ),
      child: Row(
        children: [
          
          SizedBox(
            width: 56,
            child: Center(
              child: _isPodium
                  ? Container(
                      width: 30,
                      height: 30,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: _accentColor.withOpacity(0.12),
                        border: Border.all(
                            color: _accentColor.withOpacity(0.5), width: 1.5),
                      ),
                      child: Center(
                        child: Text(
                          '${item.posicionCampeonato}',
                          style: TextStyle(
                            color: _accentColor,
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    )
                  : Text(
                      '${item.posicionCampeonato}',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.4),
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
            ),
          ),

          
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                children: [
                  Container(
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                      color: _accentColor.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Center(
                      child: Text(
                        driverName.isNotEmpty
                            ? driverName[0].toUpperCase()
                            : '?',
                        style: TextStyle(
                          color: _accentColor,
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      driverName,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: _isPodium
                            ? Colors.white.withOpacity(0.95)
                            : Colors.white.withOpacity(0.7),
                        fontSize: 14,
                        fontWeight: _isPodium
                            ? FontWeight.w700
                            : FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          
          SizedBox(
            width: 72,
            child: Center(
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                decoration: BoxDecoration(
                  color: _accentColor.withOpacity(_isPodium ? 0.15 : 0.08),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '${item.puntos}',
                  style: TextStyle(
                    color: _accentColor,
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}