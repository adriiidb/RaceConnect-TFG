import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:race_connect/models/circuito.dart';
import 'package:race_connect/models/club.dart';
import 'package:race_connect/providers/circuitos_provider.dart';
import 'package:race_connect/widgets/widgets.dart';
import 'package:race_connect/screens/screens.dart';
import 'package:race_connect/widgets/widgets/delete_confirm_dialog.dart';



Color _colorDificultad(String d) {
  switch (d.toUpperCase()) {
    case 'FACIL':
      return RCColors.green;
    case 'MEDIO':
      return RCColors.gold;
    case 'DIFICIL':
      return RCColors.red;
    default:
      return RCColors.textSecondary;
  }
}

String _labelDificultad(String d) {
  switch (d.toUpperCase()) {
    case 'FACIL':
      return 'Fácil';
    case 'MEDIO':
      return 'Medio';
    case 'DIFICIL':
      return 'Difícil';
    default:
      return d;
  }
}



class _DificultadBadge extends StatelessWidget {
  final String dificultad;
  const _DificultadBadge(this.dificultad);

  @override
  Widget build(BuildContext context) {
    final color = _colorDificultad(dificultad);
    final label = _labelDificultad(dificultad);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}



class CircuitosScreen extends StatefulWidget {
  final Club? club;
  const CircuitosScreen({super.key, this.club});

  @override
  State<CircuitosScreen> createState() => _CircuitosScreenState();
}

class _CircuitosScreenState extends State<CircuitosScreen> {
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      context.read<CircuitosProvider>().loadCircuitos();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  
  static const _columns = [
    RCColumn(label: 'Nombre', flex: 3),
    RCColumn(label: 'Carriles', flex: 2, centered: true),
    RCColumn(label: 'Longitud', flex: 2, centered: true),
    RCColumn(label: 'Dificultad', flex: 2, centered: true),
    RCColumn(label: 'Estado', flex: 2, centered: true),
  ];

  Widget _circuitIcon() => Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          color: RCColors.red,
          borderRadius: BorderRadius.circular(8),
        ),
        child: const Icon(Icons.map_rounded, color: Colors.white, size: 18),
      );

  RCTableRow _buildRow(Circuito c, CircuitosProvider provider) =>
      RCTableRow(
        leading: _circuitIcon(),
        cells: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                c.nombre,
                style: const TextStyle(
                  color: RCColors.textPrimary,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
                overflow: TextOverflow.ellipsis,
              ),
              Text(
                c.descripcion,
                style: const TextStyle(
                  color: RCColors.textSecondary,
                  fontSize: 11,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
          Text(
            c.carrilesFormateado,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: RCColors.textPrimary,
              fontSize: 13,
            ),
          ),
          Text(
            c.longitudFormateada,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: RCColors.textPrimary,
              fontSize: 13,
            ),
          ),
          _DificultadBadge(c.dificultad),
          RCStatusBadge(
            status: c.activo ? RCStatus.active : RCStatus.inactive,
          ),
        ],
        trailing: RCActionButtons(
          onEdit: () => _onEdit(c),
          onDelete: () => _onDelete(c),
        ),
      );

  

  Future<void> _onEdit(Circuito c) async {
    final saved = await showEditCircuitoDialog(
      context,
      circuito: c,
    );

    if (saved == true) {
      context.read<CircuitosProvider>().loadCircuitos();
    }
  }

Future<void> _onDelete(Circuito c) async {
  final confirm = await showDialog<bool>(
    context: context,
    barrierColor: Colors.black.withOpacity(0.7),
    builder: (_) => DeleteConfirmDialog.forEntity(
      entityName: 'circuito',
      itemDescription: c.nombre,
    ),
  );


  if (confirm == true) {
    try {
      await context.read<CircuitosProvider>().deleteCircuito(circuito: c);
      context.read<CircuitosProvider>().loadCircuitos();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al eliminar circuito: $e'),
            backgroundColor: RCColors.red,
          ),
        );
      }
    }
  }
}

  

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CircuitosProvider>();

    final circuitos = provider.items;

    final filtered = circuitos.where((c) {
      final q = _query.toLowerCase();
      return c.nombre.toLowerCase().contains(q) ||
          c.descripcion.toLowerCase().contains(q);
    }).toList();

    final activos = circuitos.where((c) => c.activo).length;

    final promLongitud = circuitos.isEmpty
        ? 0
        : (circuitos.fold<int>(0, (s, c) => s + c.longitud) /
                circuitos.length)
            .round();

    return Scaffold(
      backgroundColor: RCColors.bg,
      appBar: RCAppBar(club: widget.club,),
      drawer: RCDrawer(
        selectedIndex: 3,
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
        child: provider.loading
            ? const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(color: RCColors.red),
                    Text("Cargando circuitos...")
                  ],
                ),

              )
            : provider.error != null
                ? _buildError(provider)
                : _buildContent(
                    filtered,
                    circuitos,
                    activos,
                    promLongitud,
                    provider,
                  ),
      ),
    );
  }

  

  Widget _buildError(CircuitosProvider provider) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.wifi_off_rounded,
              color: RCColors.red, size: 48),
          const SizedBox(height: 12),
          const Text(
            'No se pudieron cargar los circuitos',
            style: TextStyle(
              color: RCColors.textPrimary,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            provider.error ?? '',
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: RCColors.textSecondary,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 20),
          RCAddButton(
            label: 'Reintentar',
            onTap: () => provider.loadCircuitos(),
          ),
        ],
      ),
    );
  }

  

  Widget _buildContent(
    List<Circuito> filtered,
    List<Circuito> all,
    int activos,
    int promLongitud,
    CircuitosProvider provider,
  ) {
    return RefreshIndicator(
      color: RCColors.red,
      backgroundColor: RCColors.card,
      onRefresh: () => provider.loadCircuitos(),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const RCSectionHeader(
              title: 'Gestión de Circuitos',
              subtitle: 'Administra los circuitos de tu club',
            ),
            const SizedBox(height: 24),

            Row(
              children: [
                Expanded(
                  child: RCStatCard(
                    label: 'Total Circuitos',
                    value: '${all.length}',
                    icon: Icons.map_rounded,
                    accentColor: RCColors.red,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: RCStatCard(
                    label: 'Circuitos Activos',
                    value: '$activos',
                    icon: Icons.check_circle_outline_rounded,
                    accentColor: RCColors.green,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: RCStatCard(
                    label: 'Longitud Promedio',
                    value: '${promLongitud}m',
                    icon: Icons.straighten_rounded,
                    accentColor: RCColors.iconBlue,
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
                    hint: 'Buscar un circuito...',
                    onChanged: (v) => setState(() => _query = v),
                  ),
                ),
                const SizedBox(width: 12),
                RCAddButton(
                  label: 'Añadir Circuito',
                  onTap: () async {
                    final saved =
                        await showCircuitoFormDialog(context);
                    if (saved == true) {
                      provider.loadCircuitos();
                    }
                  },
                ),
              ],
            ),

            const SizedBox(height: 18),

            RCDataTable(
              columns: _columns,
              rows: filtered
                  .map((c) => _buildRow(c, provider))
                  .toList(),
            ),

            const SizedBox(height: 14),

            RCTableFooter(
              total: filtered.length,
              itemLabel: 'circuito',
            ),
          ],
        ),
      ),
    );
  }
}