import 'package:flutter/material.dart';
import 'package:race_connect/models/participante-campeonato.dart';
import 'package:race_connect/models/jugador.dart';
import 'package:race_connect/widgets/core/colors.dart';

class ResultadosCarreraTable extends StatelessWidget {
  final List<ParticipanteCampeonato> items;
  final List<Jugador> jugadores;
  final int nCarreras;

  const ResultadosCarreraTable({
    Key? key,
    required this.items,
    required this.jugadores,
    required this.nCarreras,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final sortedItems = List<ParticipanteCampeonato>.from(items);
    sortedItems.sort((a, b) => b.puntos.compareTo(a.puntos));

    final columns = <DataColumn>[
      DataColumn(
        label: Text(
          'Posición',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
      ),
      DataColumn(
        label: Text(
          'Piloto',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
      ),
      DataColumn(
        label: Text(
          'Puntos Totales',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        numeric: true,
      ),
    ];

    final rows = sortedItems.asMap().entries.map((entry) {
      final index = entry.key;
      final participante = entry.value;

      final jugador = jugadores.firstWhere(
        (j) => j.id == participante.jugadorId,
        orElse: () => Jugador(
          id: participante.jugadorId,
          clubId: 0,
          nombre: 'Piloto ${participante.jugadorId}',
          email: '',
          avatarUrl: null,
          victorias: 0,
          carreras: 0,
          podios: 0,
          mundiales: 0,
          fechaRegistro: DateTime.now(),
        ),
      );

      final avatarKey = jugador.avatarUrl;
      final hasAvatar = avatarKey != null && avatarKey.isNotEmpty;
      final avatarImage = hasAvatar
          ? Image.asset('assets/avatars/$avatarKey.png')
          : null;

      return DataRow(cells: [
        DataCell(
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            child: Text('${index + 1}'),
          ),
        ),
        DataCell(
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 18,
                  backgroundColor: RCColors.card,
                  backgroundImage: Image.asset(
                    hasAvatar
                        ? 'assets/avatars/$avatarKey.png'
                        : 'assets/avatars/default.png',
                  ).image,
                  child: avatarImage == null
                      ? Text(
                          jugador.nombre.isNotEmpty
                              ? jugador.nombre[0].toUpperCase()
                              : '?',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        )
                      : null,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    jugador.nombre,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          ),
        ),
        DataCell(
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            child: Text(
              '${participante.puntos}',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ),
      ]);
    }).toList();

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: RCColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: RCColors.cardBorder),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          columns: columns,
          rows: rows,
          headingRowColor: MaterialStateProperty.all(const Color.fromARGB(255, 202, 63, 63)),
          headingRowHeight: 56,
          dataRowHeight: 64,
          columnSpacing: 24,
          border: TableBorder.symmetric(
            inside: BorderSide(color: RCColors.cardBorder),
          ),
        ),
      ),
    );
  }
}
