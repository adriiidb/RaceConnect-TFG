import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:race_connect/models/carrera.dart';
import 'package:race_connect/models/club.dart';
import 'package:race_connect/providers/carreras_provider.dart';
import 'package:race_connect/providers/circuitos_provider.dart';
import 'package:race_connect/screens/screens.dart';
import 'package:race_connect/widgets/core/colors.dart';
import 'package:race_connect/widgets/widgets/carrera_form_dialog.dart';
import 'package:race_connect/widgets/widgets/rc_add_button.dart';
import 'package:race_connect/widgets/widgets/rc_app_bar.dart';
import 'package:race_connect/widgets/widgets/rc_drawer.dart';
import 'package:race_connect/widgets/widgets/rc_search_bar.dart';
import 'package:race_connect/widgets/widgets/rc_section_header.dart';
import 'package:race_connect/widgets/widgets/rc_stat_card.dart';
import 'package:race_connect/widgets/widgets/rc_table_footer.dart';



Color _estadoColor(String estado) {
  switch (estado) {
    case 'EN_CURSO':
      return RCColors.green;
    case 'PENDIENTE':
      return RCColors.gold;
    case 'FINALIZADA':
      return RCColors.textSecondary;
    default:
      return RCColors.textSecondary;
  }
}

Color _tipoColor(String tipo) {
  switch (tipo) {
    case 'FINAL':
      return RCColors.red;
    case 'CLASIFICACION':
      return RCColors.iconBlue;
    case 'INDIVIDUAL':
      return const Color(0xFFA855F7);
    default:
      return RCColors.textSecondary;
  }
}

Color _dificultadColor(String d) {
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

IconData _tipoIcon(String tipo) {
  switch (tipo) {
    case 'FINAL':
      return Icons.emoji_events_rounded;
    case 'CLASIFICACION':
      return Icons.format_list_numbered_rounded;
    case 'INDIVIDUAL':
      return Icons.person_rounded;
    default:
      return Icons.flag_rounded;
  }
}



class CarrerasScreen extends StatefulWidget {
  final Club? club;
  const CarrerasScreen({super.key, this.club});

  @override
  State<CarrerasScreen> createState() => _CarrerasScreenState();
}

class _CarrerasScreenState extends State<CarrerasScreen> {
  
  final CarrerasProvider _carrerasProvider = CarrerasProvider();
  final CircuitosProvider _circuitosProvider = CircuitosProvider();

  final _searchController = TextEditingController();
  String _query = '';
  String _filterEstado = 'all';
  String _filterTipo = 'all';

  @override
  void initState() {
    super.initState();
    
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _carrerasProvider.loadCarreras();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    
    _carrerasProvider.dispose();
    _circuitosProvider.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: _carrerasProvider),
        ChangeNotifierProvider.value(value: _circuitosProvider),
      ],
      child: _CarrerasView(
        club: widget.club,
        query: _query,
        filterEstado: _filterEstado,
        filterTipo: _filterTipo,
        searchController: _searchController,
        onQueryChanged: (value) => setState(() => _query = value),
        onFilterEstado: (value) => setState(() => _filterEstado = value),
        onFilterTipo: (value) => setState(() => _filterTipo = value),
      ),
    );
  }
}



class _CarrerasView extends StatelessWidget {
  final String query;
  final String filterEstado;
  final String filterTipo;
  final TextEditingController searchController;
  final ValueChanged<String> onQueryChanged;
  final ValueChanged<String> onFilterEstado;
  final ValueChanged<String> onFilterTipo;
  final Club? club;

  const _CarrerasView({
    required this.club,
    required this.query,
    required this.filterEstado,
    required this.filterTipo,
    required this.searchController,
    required this.onQueryChanged,
    required this.onFilterEstado,
    required this.onFilterTipo,
  });

  
  Future<void> _refresh(BuildContext context) async {
    await context.read<CarrerasProvider>().loadCarreras();
  }

  Future<void> _addCarrera(BuildContext context) async {
    final saved = await showCarreraFormDialog(context);
    if (saved == true && context.mounted) {
      await context.read<CarrerasProvider>().loadCarreras();
    }
  }

  Future<void> _editCarrera(BuildContext context, Carrera carrera) async {
    final saved = await showEditCarreraDialog(context, carrera: carrera);
    if (saved == true && context.mounted) {
      await context.read<CarrerasProvider>().loadCarreras();
    }
  }

  Future<void> _deleteCarrera(BuildContext context, Carrera carrera) async {
    final confirm = await showDialog<bool>(
      context: context,
      barrierColor: Colors.black.withOpacity(0.7),
      builder: (_) => _DeleteConfirmDialog(nombre: carrera.nombre),
    );
    if (confirm == true) {
      try {
        await context.read<CarrerasProvider>().deleteCarrera(carrera);
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error al eliminar: $e'),
              backgroundColor: RCColors.red,
            ),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CarrerasProvider>();
    final carreras = provider.items;
    final loading = provider.loading;
    final error = provider.error;

    
    final enCurso = carreras.where((c) => c.estado == 'EN_CURSO').length;
    final pendientes = carreras.where((c) => c.estado == 'PENDIENTE').length;
    final finalizadas = carreras.where((c) => c.estado == 'FINALIZADA').length;

    
    final filtered = carreras.where((c) {
      final matchQuery = c.nombre.toLowerCase().contains(query.toLowerCase()) ||
          c.circuito!.nombre.toLowerCase().contains(query.toLowerCase());
      final matchEstado = filterEstado == 'all' || c.estado == filterEstado;
      final matchTipo = filterTipo == 'all' || c.tipo == filterTipo;
      return matchQuery && matchEstado && matchTipo;
    }).toList();

    return Scaffold(
      backgroundColor: RCColors.bg,
      appBar: RCAppBar(club: club,),
      drawer: RCDrawer(
        selectedIndex: 2,
        items: [
          RCNavItem(
            icon: Icons.home_rounded,
            label: 'Inicio',
            screen: const HomeScreen(),
          ),
          RCNavItem(
            icon: Icons.people_rounded,
            label: 'Jugadores',
            screen: JugadoresScreen(club: club),
          ),
          RCNavItem(
            icon: Icons.flag_rounded,
            label: 'Carreras',
            screen: CarrerasScreen(club: club),
          ),
          RCNavItem(
            icon: Icons.map_rounded,
            label: 'Circuitos',
            screen: CircuitosScreen(club: club),
          ),
          RCNavItem(
            icon: Icons.emoji_events_rounded,
            label: 'Campeonatos',
            screen: CampeonatosScreen(club: club),
          ),
          RCNavItem(
            icon: Icons.military_tech_rounded,
            label: 'Logros',
            screen: LogrosScreen(club: club),
          ),
          RCNavItem(
            icon: Icons.directions_car_rounded,
            label: 'Coches',
            screen: CochesScreen(club: club,),
          ),
          
        ],
      ),
      body: SafeArea(
        child: loading
            ? const Center(child: CircularProgressIndicator(color: RCColors.red))
            : error != null
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.error_outline, color: RCColors.red, size: 48),
                        const SizedBox(height: 12),
                        Text('Error: $error', style: const TextStyle(color: RCColors.textSecondary)),
                        const SizedBox(height: 16),
                        RCAddButton(label: 'Reintentar', onTap: () => _refresh(context)),
                      ],
                    ),
                  )
                : RefreshIndicator(
                    onRefresh: () => _refresh(context),
                    child: SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const RCSectionHeader(
                            title: 'Gestión de Carreras',
                            subtitle: 'Administra las carreras de tu club',
                          ),
                          const SizedBox(height: 24),

                          
                          Row(
                            children: [
                              Expanded(
                                child: RCStatCard(
                                  label: 'Total Carreras',
                                  value: '${carreras.length}',
                                  icon: Icons.flag_rounded,
                                  accentColor: RCColors.red,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: RCStatCard(
                                  label: 'En Curso',
                                  value: '$enCurso',
                                  icon: Icons.play_circle_outline_rounded,
                                  accentColor: RCColors.green,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: RCStatCard(
                                  label: 'Pendientes',
                                  value: '$pendientes',
                                  icon: Icons.schedule_rounded,
                                  accentColor: RCColors.gold,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: RCStatCard(
                                  label: 'Finalizadas',
                                  value: '$finalizadas',
                                  icon: Icons.check_circle_outline_rounded,
                                  accentColor: RCColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 22),

                          
                          Row(
                            children: [
                              Expanded(
                                child: RCSearchBar(
                                  controller: searchController,
                                  hint: 'Buscar carrera por nombre o circuito...',
                                  onChanged: onQueryChanged,
                                ),
                              ),
                              const SizedBox(width: 12),
                              RCAddButton(label: 'Añadir Carrera', onTap: () => _addCarrera(context)),
                            ],
                          ),
                          const SizedBox(height: 14),

                          
                          SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              children: [
                                _FilterChip(
                                  label: 'Todas',
                                  isActive: filterEstado == 'all',
                                  activeColor: RCColors.red,
                                  onTap: () => onFilterEstado('all'),
                                ),
                                const SizedBox(width: 8),
                                _FilterChip(
                                  label: '🟢 En Curso',
                                  isActive: filterEstado == 'EN_CURSO',
                                  activeColor: RCColors.green,
                                  onTap: () => onFilterEstado('EN_CURSO'),
                                ),
                                const SizedBox(width: 8),
                                _FilterChip(
                                  label: '⏳ Pendientes',
                                  isActive: filterEstado == 'PENDIENTE',
                                  activeColor: RCColors.gold,
                                  onTap: () => onFilterEstado('PENDIENTE'),
                                ),
                                const SizedBox(width: 8),
                                _FilterChip(
                                  label: '✅ Finalizadas',
                                  isActive: filterEstado == 'FINALIZADA',
                                  activeColor: RCColors.textSecondary,
                                  onTap: () => onFilterEstado('FINALIZADA'),
                                ),
                                const SizedBox(width: 14),
                                Container(width: 1, height: 24, color: RCColors.cardBorder),
                                const SizedBox(width: 14),
                                _FilterChip(
                                  label: 'Todos los tipos',
                                  isActive: filterTipo == 'all',
                                  activeColor: RCColors.red,
                                  onTap: () => onFilterTipo('all'),
                                ),
                                const SizedBox(width: 8),
                                _FilterChip(
                                  label: '🏆 Final',
                                  isActive: filterTipo == 'FINAL',
                                  activeColor: RCColors.red,
                                  onTap: () => onFilterTipo('FINAL'),
                                ),
                                const SizedBox(width: 8),
                                _FilterChip(
                                  label: '📋 Clasificación',
                                  isActive: filterTipo == 'CLASIFICACION',
                                  activeColor: RCColors.iconBlue,
                                  onTap: () => onFilterTipo('CLASIFICACION'),
                                ),
                                const SizedBox(width: 8),
                                _FilterChip(
                                  label: '👤 Individual',
                                  isActive: filterTipo == 'INDIVIDUAL',
                                  activeColor: const Color(0xFFA855F7),
                                  onTap: () => onFilterTipo('INDIVIDUAL'),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 18),

                          
                          filtered.isEmpty
                              ? const Padding(
                                  padding: EdgeInsets.symmetric(vertical: 48),
                                  child: Center(
                                    child: Column(
                                      children: [
                                        Icon(
                                          Icons.flag_outlined,
                                          color: RCColors.textSecondary,
                                          size: 48,
                                        ),
                                        SizedBox(height: 12),
                                        Text(
                                          'No se encontraron carreras',
                                          style: TextStyle(
                                            color: RCColors.textSecondary,
                                            fontSize: 15,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                )
                              : Column(
                                  children: filtered
                                      .map(
                                        (c) => Padding(
                                          padding: const EdgeInsets.only(bottom: 12),
                                          child: _CarreraCard(
                                            carrera: c,
                                            onEdit: () => _editCarrera(context, c),
                                            onDelete: () => _deleteCarrera(context, c),
                                          ),
                                        ),
                                      )
                                      .toList(),
                                ),
                          const SizedBox(height: 8),
                          RCTableFooter(total: filtered.length, itemLabel: 'carrera'),
                        ],
                      ),
                    ),
                  ),
      ),
    );
  }
}



class _FilterChip extends StatelessWidget {
  final String label;
  final bool isActive;
  final Color activeColor;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.isActive,
    required this.activeColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: isActive ? activeColor.withOpacity(0.12) : RCColors.card,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isActive ? activeColor : RCColors.cardBorder,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isActive ? activeColor : RCColors.textSecondary,
            fontSize: 12,
            fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
      ),
    );
  }
}



class _CarreraCard extends StatelessWidget {
  final Carrera carrera;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _CarreraCard({
    required this.carrera,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final c = carrera;
    final estadoColor = _estadoColor(c.estado);
    final tipoColor = _tipoColor(c.tipo);
    final difColor = _dificultadColor(c.circuito!.dificultad);

    return Container(
      decoration: BoxDecoration(
        color: RCColors.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: RCColors.cardBorder),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: Column(
          children: [
            
            Container(height: 3, color: estadoColor),

            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  
                  Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      color: estadoColor.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: estadoColor.withOpacity(0.3)),
                    ),
                    child: Icon(
                      _tipoIcon(c.tipo),
                      color: estadoColor,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 14),

                  
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          c.nombre,
                          style: const TextStyle(
                            color: RCColors.textPrimary,
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            const Icon(
                              Icons.map_rounded,
                              color: RCColors.textSecondary,
                              size: 13,
                            ),
                            const SizedBox(width: 4),
                            Flexible(
                              child: Text(
                                c.circuito!.nombre,
                                style: const TextStyle(
                                  color: RCColors.textSecondary,
                                  fontSize: 12,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              '·',
                              style: const TextStyle(
                                color: RCColors.textSecondary,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              c.circuito!.dificultad,
                              style: TextStyle(
                                color: difColor,
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),

                        
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            
                            _Chip(
                              label: c.estadoLabel,
                              color: estadoColor,
                              dot: true,
                            ),
                            
                            _Chip(label: c.tipoLabel, color: tipoColor),
                            
                            _Chip(
                              label: '🔄 ${c.numVueltasLabel} vueltas',
                              color: RCColors.iconBlue,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.calendar_today_rounded,
                            color: RCColors.textSecondary,
                            size: 11,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            c.fechaFormateada,
                            style: const TextStyle(
                              color: RCColors.textSecondary,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          _ActionBtn(
                            icon: Icons.edit_rounded,
                            color: RCColors.iconBlue,
                            onTap: onEdit,
                          ),
                          const SizedBox(width: 6),
                          _ActionBtn(
                            icon: Icons.delete_rounded,
                            color: RCColors.red,
                            onTap: onDelete,
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}



class _Chip extends StatelessWidget {
  final String label;
  final Color color;
  final bool dot;
  const _Chip({required this.label, required this.color, this.dot = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (dot) ...[
            Container(
              width: 5,
              height: 5,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
            const SizedBox(width: 5),
          ],
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionBtn extends StatelessWidget {
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  const _ActionBtn({
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 30,
        height: 30,
        decoration: BoxDecoration(
          color: color.withOpacity(0.12),
          borderRadius: BorderRadius.circular(7),
          border: Border.all(color: color.withOpacity(0.25)),
        ),
        child: Icon(icon, color: color, size: 15),
      ),
    );
  }
}



class _DeleteConfirmDialog extends StatelessWidget {
  final String nombre;
  const _DeleteConfirmDialog({required this.nombre});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      child: Container(
        width: 360,
        decoration: BoxDecoration(
          color: RCColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: RCColors.cardBorder),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: RCColors.red.withOpacity(0.12),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.delete_outline_rounded,
                      color: RCColors.red,
                      size: 26,
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    '¿Eliminar carrera?',
                    style: TextStyle(
                      color: RCColors.textPrimary,
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Vas a eliminar "$nombre". Esta acción no se puede deshacer.',
                    style: const TextStyle(
                      color: RCColors.textSecondary,
                      fontSize: 13,
                      height: 1.5,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () => Navigator.pop(context, false),
                      child: Container(
                        height: 40,
                        decoration: BoxDecoration(
                          color: RCColors.card,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: RCColors.cardBorder),
                        ),
                        child: const Center(
                          child: Text(
                            'Cancelar',
                            style: TextStyle(
                              color: RCColors.textSecondary,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: GestureDetector(
                      onTap: () => Navigator.pop(context, true),
                      child: Container(
                        height: 40,
                        decoration: BoxDecoration(
                          color: RCColors.red,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Center(
                          child: Text(
                            'Eliminar',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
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
    );
  }
}