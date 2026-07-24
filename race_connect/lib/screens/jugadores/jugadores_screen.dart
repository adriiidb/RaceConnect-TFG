import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:race_connect/models/club.dart';
import 'package:race_connect/models/jugador.dart';
import 'package:race_connect/providers/jugador_provider.dart';
import 'package:race_connect/widgets/widgets.dart';
import 'package:race_connect/screens/screens.dart';
import 'package:race_connect/widgets/widgets/delete_confirm_dialog.dart';
import 'package:ultimate_flutter_icons/ficon.dart';
import 'package:ultimate_flutter_icons/icons/bi.dart';
import 'package:ultimate_flutter_icons/icons/gi.dart';

class JugadoresScreen extends StatefulWidget {
  final Club? club;
  const JugadoresScreen({super.key, this.club});

  @override
  State<JugadoresScreen> createState() => _PlayersScreenState();
}

class _PlayersScreenState extends State<JugadoresScreen> {
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      context.read<JugadoresProvider>().loadPlayers();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  
  static const _columns = [
    RCColumn(label: 'Nombre', flex: 3),
    RCColumn(label: 'Email', flex: 3),
    RCColumn(label: 'Victorias', flex: 2, centered: true),
    RCColumn(label: 'Podios', flex: 2, centered: true),
    RCColumn(label: 'Mundiales', flex: 2, centered: true),
    RCColumn(label: 'Carreras', flex: 2, centered: true),
    RCColumn(label: 'Fecha Ingreso', flex: 3, centered: true),
  ];

  RCTableRow _buildRow(Jugador p, JugadoresProvider provider) {
    final avatarAsset = p.avatarUrl != null && p.avatarUrl!.isNotEmpty
        ? 'assets/avatars/${p.avatarUrl}.png'
        : 'assets/avatars/avatar_${(p.id % 8) + 1}.png';

    return RCTableRow(
      leading: ClipOval(
        child: Image.asset(
          avatarAsset,
          width: 34,
          height: 34,
          fit: BoxFit.fill,
          errorBuilder: (_, __, ___) => RCAvatar.fromName(p.nombre),
        ),
      ),
      cells: [
          Text(p.nombre,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                  color: RCColors.textPrimary,
                  fontSize: 14,
                  fontWeight: FontWeight.w600)),
          Text(p.email,
              overflow: TextOverflow.ellipsis,
              style:
                  const TextStyle(color: RCColors.textSecondary, fontSize: 13)),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.emoji_events_rounded,
                  color: RCColors.gold, size: 15),
              const SizedBox(width: 4),
              Text('${p.victorias}',
                  style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      color: RCColors.textPrimary)),
            ],
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const FIcon(GI.GiPodiumWinner, color: Color.fromARGB(255, 30, 166, 230), size: 15),
              const SizedBox(width: 4),
              Text('${p.podios}',
                  style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      color: RCColors.textPrimary)),
            ],
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const FIcon(BI.BiSolidMedal, color: Color.fromARGB(255, 255, 251, 29)),
              const SizedBox(width: 4),
              Text('${p.mundiales}',
                  style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      color: RCColors.textPrimary)),
            ],
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.flag_rounded, color: Color.fromARGB(255, 255, 255, 255), size: 16),
              const SizedBox(width: 4),
              Text('${p.carreras}',
                  style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      color: RCColors.textPrimary)),
            ],
          ),
          Text(p.fechaFormateada,
              style:
                  const TextStyle(color: RCColors.textSecondary, fontSize: 13)),
        ],
        trailing: RCActionButtons(
          onEdit: () => _onEdit(p),
          onDelete: () => _onDelete(p),
        ),
      );
  }

  void _onEdit(Jugador p) async {
    final saved = await showEditPlayerDialog(context, player: p);

    if (saved == true) {
      context.read<JugadoresProvider>().loadPlayers();
    }
  }

  void _onDelete(Jugador p) async {
    final confirm = await showDialog<bool>(
      context: context,
      barrierColor: Colors.black.withOpacity(0.7),
      builder: (_) => DeleteConfirmDialog.forEntity(
        entityName: 'jugador',
        itemDescription: p.nombre,
      ),
    );
    if (confirm == true) {
      try {
        
        await context.read<JugadoresProvider>().deletePlayer(jugador: p);
        context.read<JugadoresProvider>().loadPlayers();
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error al eliminar jugador: $e'),
              backgroundColor: RCColors.red,
            ),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<JugadoresProvider>();

    final items = provider.items;

    final players = items
        .where((p) =>
            p.nombre.toLowerCase().contains(_query.toLowerCase()) ||
            p.email.toLowerCase().contains(_query.toLowerCase()))
        .toList();

    final isLoading = provider.loading;
    final error = provider.error;

    return Scaffold(
      backgroundColor: RCColors.bg,
      appBar: RCAppBar(club: widget.club),
      drawer: RCDrawer(
        selectedIndex: 1,
        items: [
          RCNavItem(
            icon: Icons.home_rounded,
            label: 'Inicio',
            screen: const HomeScreen(),
          ),
          RCNavItem(
            icon: Icons.people_rounded,
            label: 'Jugadores',
            screen: JugadoresScreen(club: widget.club),
          ),
          RCNavItem(
            icon: Icons.flag_rounded,
            label: 'Carreras',
            screen: CarrerasScreen(club: widget.club),
          ),
          RCNavItem(
            icon: Icons.map_rounded,
            label: 'Circuitos',
            screen: CircuitosScreen(club: widget.club),
          ),
          RCNavItem(
            icon: Icons.emoji_events_rounded,
            label: 'Campeonatos',
            screen: CampeonatosScreen(club: widget.club),
          ),
          RCNavItem(
            icon: Icons.military_tech_rounded,
            label: 'Logros',
            screen: LogrosScreen(club: widget.club),
          ),
          RCNavItem(
            icon: Icons.directions_car_rounded,
            label: 'Coches',
            screen: CochesScreen(club: widget.club,),
          ),
          
        ],
      ),
      body: SafeArea(
        child: isLoading
            ? const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(color: RCColors.red),
                    Text("Cargando jugadores...")
                  ],
                ),
              )
            : error != null
                ? _buildError(provider)
                : _buildContent(players, provider),
      ),
    );
  }
  

  
  Widget _buildError(JugadoresProvider provider) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.wifi_off_rounded, color: RCColors.red, size: 48),
          const SizedBox(height: 12),
          const Text(
            'No se pudieron cargar los jugadores',
            style: TextStyle(
                color: RCColors.textPrimary,
                fontSize: 16,
                fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 6),
          Text(
            provider.error ?? '',
            style:
                const TextStyle(color: RCColors.textSecondary, fontSize: 13),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          RCAddButton(
            label: 'Reintentar',
            onTap: () => provider.loadPlayers(),
          ),
        ],
      ),
    );
  }

  
  Widget _buildContent(List<Jugador> players, JugadoresProvider provider) {
    return RefreshIndicator(
      color: RCColors.red,
      onRefresh: () => provider.loadPlayers(),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const RCSectionHeader(
              title: 'Gestión de Jugadores',
              subtitle: 'Administra los jugadores de tu club',
            ),
            const SizedBox(height: 24),

            
            Row(
              children: [
                Expanded(
                  child: RCStatCard(
                    label: 'Total Jugadores',
                    value: '${players.length}',
                    icon: Icons.people_alt_rounded,
                    accentColor: RCColors.iconBlue,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: RCStatCard(
                    label: 'Carreras Totales',
                    value: '${players.fold(0, (s, p) => s + p.carreras)}',
                    icon: Icons.flag_rounded,
                    accentColor: RCColors.green,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: RCStatCard(
                    label: 'Victorias Totales',
                    value: '${players.fold(0, (s, p) => s + p.victorias)}',
                    icon: Icons.emoji_events_rounded,
                    accentColor: RCColors.gold,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 22),

            
            Row(
              children: [
                Expanded(
                  child: RCSearchBar(
                    controller: _searchController,
                    hint: 'Buscar un jugador...',
                    onChanged: (v) => setState(() => _query = v),
                  ),
                ),
                const SizedBox(width: 12),
                RCAddButton(
                  label: 'Añadir Jugador',
                  onTap: () async {
                    final saved = await showPlayerFormDialog(context);
                    if (saved == true) {
                      provider.loadPlayers();
                    }
                  },
                ),
              ],
            ),

            const SizedBox(height: 18),

            RCDataTable(
              columns: _columns,
              rows: players.map((p) => _buildRow(p, provider)).toList(),
            ),

            const SizedBox(height: 14),

            RCTableFooter(
              total: players.length,
              itemLabel: 'jugador',
            ),
          ],
        ),
      ),
    );
  }
}
