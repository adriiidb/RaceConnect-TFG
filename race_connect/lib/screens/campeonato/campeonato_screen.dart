import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:race_connect/models/campeonato.dart';
import 'package:race_connect/models/club.dart';
import 'package:race_connect/models/participante-campeonato.dart';
import 'package:race_connect/providers/campeonatos_provider.dart';
import 'package:race_connect/screens/logro/logro_screen.dart';
import 'package:race_connect/services/participante-campeonato_service.dart';
import 'resultados_campeonato_screen.dart';
import 'package:race_connect/widgets/widgets.dart';
import 'package:race_connect/screens/screens.dart';
import 'package:race_connect/models/carrera-campeonato.dart';
import 'package:race_connect/services/carrera-campeonato_service.dart';


Color _estadoColor(String e) {
  switch (e) {
    case 'EN_CURSO':    return RCColors.green;
    case 'PLANIFICADO': return RCColors.gold;
    case 'FINALIZADO':  return RCColors.textSecondary;
    default:            return RCColors.textSecondary;
  }
}

Color _tipoCarreraColor(String t) {
  switch (t) {
    case 'FINAL':         return RCColors.red;
    case 'CLASIFICACION': return RCColors.iconBlue;
    case 'INDIVIDUAL':    return const Color(0xFFA855F7);
    default:              return RCColors.textSecondary;
  }
}

String _tipoCarreraLabel(String t) {
  switch (t) {
    case 'FINAL':         return 'Final';
    case 'CLASIFICACION': return 'Clasif.';
    case 'INDIVIDUAL':    return 'Indiv.';
    default:              return t;
  }
}



class CampeonatosScreen extends StatefulWidget {
  final Club? club;
  const CampeonatosScreen({super.key, this.club});

  @override
  State<CampeonatosScreen> createState() => _CampeonatosScreenState();
}

class _CampeonatosScreenState extends State<CampeonatosScreen> {
  final _searchController = TextEditingController();
  String _query = '';
  String _filterEstado = 'all';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CampeonatosProvider>().loadCampeonatos();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _onDelete(Campeonato c) async {
    final confirm = await showDialog<bool>(
      context: context,
      barrierColor: Colors.black.withOpacity(0.7),
      builder: (_) => _DeleteConfirmDialog(nombre: c.nombre),
    );
    if (confirm == true) {
      try {
        await context.read<CampeonatosProvider>().deleteCampeonato(c);
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error: $e'), backgroundColor: RCColors.red),
          );
        }
      }
    }
  }

  Future<void> _onStartCampeonato(Campeonato c) async {
    final confirm = await showDialog<bool>(
      context: context,
      barrierColor: Colors.black.withOpacity(0.7),
      builder: (_) => AlertDialog(
        title: const Text('Iniciar campeonato'),
        content: const Text(
          '¿Estás seguro de iniciar este campeonato? Después de iniciar el campeonato ya no se podrá editar.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: RCColors.red),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Iniciar', style: TextStyle(color: RCColors.textPrimary),),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      await context.read<CampeonatosProvider>().updateCampeonato(
            campeonato: Campeonato(
              id: c.id,
              clubId: c.clubId,
              nombre: c.nombre,
              fechaInicio: c.fechaInicio,
              fechaFin: c.fechaFin,
              totalCarreras: c.totalCarreras,
              totalParticipantes: c.totalParticipantes,
              listaCarreras: c.listaCarreras,
              listaParticipantes: c.listaParticipantes,
              estado: 'EN_CURSO',
            ),
          );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('El campeonato se ha iniciado y ya no se podrá editar.'),
            backgroundColor: RCColors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al iniciar el campeonato: $e'), backgroundColor: RCColors.red),
        );
      }
    }
  }

  Future<void> _onFinalizeCampeonato(Campeonato c) async {
    final confirm = await showDialog<bool>(
      context: context,
      barrierColor: Colors.black.withOpacity(0.7),
      builder: (_) => AlertDialog(
        title: const Text('Finalizar campeonato'),
        content: const Text(
          '¿Estás seguro de finalizar este campeonato? Después de finalizarlo ya no se podrá jugar.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: RCColors.red),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Finalizar', style: TextStyle(color: RCColors.textPrimary),),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      await context.read<CampeonatosProvider>().updateCampeonato(
            campeonato: Campeonato(
              id: c.id,
              clubId: c.clubId,
              nombre: c.nombre,
              fechaInicio: c.fechaInicio,
              fechaFin: c.fechaFin,
              totalCarreras: c.totalCarreras,
              totalParticipantes: c.totalParticipantes,
              listaCarreras: c.listaCarreras,
              listaParticipantes: c.listaParticipantes,
              estado: 'FINALIZADO',
            ),
          );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('El campeonato se ha finalizado.'),
            backgroundColor: RCColors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al finalizar el campeonato: $e'), backgroundColor: RCColors.red),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CampeonatosProvider>();
    final campeonatos = provider.items;
    final loading = provider.loading;
    final error = provider.error;

    final enCurso = campeonatos.where((c) => c.estado == 'EN_CURSO').length;
    final planificados = campeonatos.where((c) => c.estado == 'PLANIFICADO').length;
    final finalizados = campeonatos.where((c) => c.estado == 'FINALIZADO').length;

    final filtered = campeonatos.where((c) {
      final matchQ = c.nombre.toLowerCase().contains(_query.toLowerCase());
      final matchE = _filterEstado == 'all' || c.estado == _filterEstado;
      return matchQ && matchE;
    }).toList();

    filtered.sort((a, b) => b.fechaInicio.compareTo(a.fechaInicio));

    return Scaffold(
      backgroundColor: RCColors.bg,
      appBar: RCAppBar(club: widget.club,),
      drawer: RCDrawer(
        selectedIndex: 4,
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
        child: loading
            ? _buildLoading()
            : error != null
                ? _buildError(() => context.read<CampeonatosProvider>().loadCampeonatos())
                : RefreshIndicator(
                    color: RCColors.red,
                    backgroundColor: RCColors.card,
                    onRefresh: () => context.read<CampeonatosProvider>().loadCampeonatos(),
                    child: SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const RCSectionHeader(
                            title: 'Campeonatos',
                            subtitle: 'Administra los campeonatos de tu club',
                          ),
                          const SizedBox(height: 24),

                          
                          Row(children: [
                            Expanded(child: RCStatCard(
                              label: 'Total', value: '${campeonatos.length}',
                              icon: Icons.emoji_events_rounded, accentColor: RCColors.red,
                            )),
                            const SizedBox(width: 10),
                            Expanded(child: RCStatCard(
                              label: 'En Curso', value: '$enCurso',
                              icon: Icons.play_circle_outline_rounded, accentColor: RCColors.green,
                            )),
                            const SizedBox(width: 10),
                            Expanded(child: RCStatCard(
                              label: 'Planificados', value: '$planificados',
                              icon: Icons.calendar_today_rounded, accentColor: RCColors.gold,
                            )),
                            const SizedBox(width: 10),
                            Expanded(child: RCStatCard(
                              label: 'Finalizados', value: '$finalizados',
                              icon: Icons.check_circle_outline_rounded,
                              accentColor: RCColors.textSecondary,
                            )),
                          ]),
                          const SizedBox(height: 22),

                          
                          Row(children: [
                            Expanded(
                              child: RCSearchBar(
                                controller: _searchController,
                                hint: 'Buscar campeonato...',
                                onChanged: (v) => setState(() => _query = v),
                              ),
                            ),
                            const SizedBox(width: 12),
                            RCAddButton(
                              label: 'Nuevo Campeonato',
                              onTap: () async {
                                final nuevo = await showCampeonatoFormDialog(context);
                                if (nuevo != null && context.mounted) {
                                  final creado = await context
                                      .read<CampeonatosProvider>()
                                      .createCampeonato(campeonato: nuevo);
                                  if (nuevo.listaCarreras.isNotEmpty){
                                    for (var i = 0; i < nuevo.listaCarreras.length; i++) {
                                      final carrera = nuevo.listaCarreras[i];
                                      await CarreraCampeonatoService.crearCarreraCampeonato(
                                        carreraCampeonato: CarreraCampeonato(
                                          id: 0,
                                          campeonatoId: creado.id,
                                          carreraId: carrera.id,
                                          orden: i + 1,
                                        ),
                                      );
                                    }
                                  }

                                  if (nuevo.listaParticipantes.isNotEmpty){
                                    for (var i = 0; i < nuevo.listaParticipantes.length; i++) {
                                      final jugador = nuevo.listaParticipantes[i];
                                      await ParticipanteCampeonatoService.crearParticipanteCampeonato(
                                        participanteCampeonato: ParticipanteCampeonato(
                                          id: 0,
                                          campeonatoId: creado.id,
                                          jugadorId: jugador.id,
                                          posicionCampeonato: i + 1,
                                          puntos: 0,  
                                        ),
                                      );
                                    }
                                  }
                                }
                              },
                            ),
                          ]),
                          const SizedBox(height: 14),

                          
                          SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(children: [
                              _FilterChip(label: 'Todos',        isActive: _filterEstado == 'all',        activeColor: RCColors.red,           onTap: () => setState(() => _filterEstado = 'all')),
                              const SizedBox(width: 8),
                              _FilterChip(label: '🟢 En Curso',  isActive: _filterEstado == 'EN_CURSO',   activeColor: RCColors.green,         onTap: () => setState(() => _filterEstado = 'EN_CURSO')),
                              const SizedBox(width: 8),
                              _FilterChip(label: '📅 Planificados', isActive: _filterEstado == 'PLANIFICADO', activeColor: RCColors.gold,      onTap: () => setState(() => _filterEstado = 'PLANIFICADO')),
                              const SizedBox(width: 8),
                              _FilterChip(label: '✅ Finalizados', isActive: _filterEstado == 'FINALIZADO', activeColor: RCColors.textSecondary, onTap: () => setState(() => _filterEstado = 'FINALIZADO')),
                            ]),
                          ),
                          const SizedBox(height: 18),

                          
                          filtered.isEmpty
                              ? _buildEmpty()
                              : GridView.builder(
                                  shrinkWrap: true,
                                  physics: const NeverScrollableScrollPhysics(),
                                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: 2,
                                    crossAxisSpacing: 14,
                                    mainAxisSpacing: 14,
                                    childAspectRatio: 1.5,
                                  ),
                                  itemCount: filtered.length,
                                  itemBuilder: (_, i) => _CampeonatoCard(
                                    campeonato: filtered[i],
                                    onAction: filtered[i].estado == 'PLANIFICADO'
                                        ? () => _onStartCampeonato(filtered[i])
                                        : filtered[i].estado == 'EN_CURSO'
                                            ? () => _onFinalizeCampeonato(filtered[i])
                                            : null,
                                    actionIcon: filtered[i].estado == 'PLANIFICADO'
                                        ? Icons.play_arrow_rounded
                                        : Icons.check_rounded,
                                    actionColor: filtered[i].estado == 'PLANIFICADO'
                                        ? RCColors.green
                                        : RCColors.gold,
                                    onEdit: filtered[i].estado == 'PLANIFICADO'
                                        ? () async {
                                            final editado = await showEditCampeonatoDialog(
                                              context,
                                              campeonato: filtered[i],
                                            );

                                            if (editado != null && context.mounted) {
                                              final original = filtered[i];
                                              final actualizado = await context
                                                  .read<CampeonatosProvider>()
                                                  .updateCampeonato(campeonato: editado);

                                              if (original.listaCarreras.isNotEmpty) {
                                                await CarreraCampeonatoService
                                                    .eliminarPorCampeonato(actualizado.id);
                                              }
                                              print(actualizado.listaParticipantes.length);
                                              if (original.listaParticipantes.isNotEmpty) {
                                                print('Eliminando participantes del campeonato ${actualizado.id}...');
                                                await ParticipanteCampeonatoService
                                                    .eliminarPorCampeonato(actualizado.id);
                                              }

                                              if (editado.listaCarreras.isNotEmpty) {
                                                for (var i = 0; i < editado.listaCarreras.length; i++) {
                                                  final carrera = editado.listaCarreras[i];

                                                  await CarreraCampeonatoService.crearCarreraCampeonato(
                                                    carreraCampeonato: CarreraCampeonato(
                                                      id: 0,
                                                      campeonatoId: actualizado.id,
                                                      carreraId: carrera.id,
                                                      orden: i + 1,
                                                    ),
                                                  );
                                                }
                                              }

                                              if (editado.listaParticipantes.isNotEmpty) {
                                                print('LLEGO');
                                                for (var i = 0; i < editado.listaParticipantes.length; i++) {
                                                  final participante = editado.listaParticipantes[i];

                                                  await ParticipanteCampeonatoService.crearParticipanteCampeonato(
                                                    participanteCampeonato: ParticipanteCampeonato(
                                                      id: 0,
                                                      campeonatoId: actualizado.id,
                                                      jugadorId: participante.id,
                                                      posicionCampeonato: i + 1,
                                                      puntos: 0,
                                                    ),
                                                  );
                                                }
                                              }
                                            }
                                          }
                                        : null,
                                    onDelete: () => _onDelete(filtered[i]),
                                  ),
                                ),
                          const SizedBox(height: 14),
                          RCTableFooter(total: filtered.length, itemLabel: 'campeonato'),
                        ],
                      ),
                    ),
                  ),
      ),
    );
  }

  Widget _buildLoading() => const Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          CircularProgressIndicator(color: RCColors.red),
          SizedBox(height: 16),
          Text('Cargando campeonatos...',
              style: TextStyle(color: RCColors.textSecondary, fontSize: 14)),
        ]),
      );

  Widget _buildError(VoidCallback onRetry) => Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Icon(Icons.wifi_off_rounded, color: RCColors.red, size: 48),
          const SizedBox(height: 12),
          const Text('No se pudieron cargar los campeonatos',
              style: TextStyle(color: RCColors.textPrimary,
                  fontSize: 16, fontWeight: FontWeight.w600)),
          const SizedBox(height: 20),
          RCAddButton(label: 'Reintentar', onTap: onRetry),
        ]),
      );

  Widget _buildEmpty() => const Padding(
        padding: EdgeInsets.symmetric(vertical: 48),
        child: Center(child: Column(children: [
          Icon(Icons.emoji_events_outlined,
              color: RCColors.textSecondary, size: 48),
          SizedBox(height: 12),
          Text('No se encontraron campeonatos',
              style: TextStyle(color: RCColors.textSecondary,
                  fontSize: 15, fontWeight: FontWeight.w500)),
        ])),
      );
}



class _FilterChip extends StatelessWidget {
  final String label;
  final bool isActive;
  final Color activeColor;
  final VoidCallback onTap;
  const _FilterChip({required this.label, required this.isActive,
      required this.activeColor, required this.onTap});

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
          decoration: BoxDecoration(
            color: isActive ? activeColor.withOpacity(0.12) : RCColors.card,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
                color: isActive ? activeColor : RCColors.cardBorder),
          ),
          child: Text(label,
              style: TextStyle(
                color: isActive ? activeColor : RCColors.textSecondary,
                fontSize: 12,
                fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
              )),
        ),
      );
}



class _CampeonatoCard extends StatelessWidget {
  final Campeonato campeonato;
  final VoidCallback? onEdit;
  final VoidCallback onDelete;
  final VoidCallback? onAction;
  final IconData? actionIcon;
  final Color? actionColor;

  const _CampeonatoCard({
    required this.campeonato,
    this.onEdit,
    required this.onDelete,
    this.onAction,
    this.actionIcon,
    this.actionColor,
  });

  @override
  Widget build(BuildContext context) {
    final c          = campeonato;
    final estadoColor = _estadoColor(c.estado);
    const maxVisible = 2;
    final visible    = c.listaCarreras.take(maxVisible).toList();
    final extras     = c.listaCarreras.length - maxVisible;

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
            
            Container(height: 3, color: estadoColor),

            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      
                      Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(c.nombre,
                                  style: const TextStyle(
                                    color: RCColors.textPrimary,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w800,
                                  ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis),
                              const SizedBox(height: 3),
                              Row(children: [
                                const Icon(Icons.calendar_today_rounded,
                                    color: RCColors.textSecondary, size: 11),
                                const SizedBox(width: 4),
                                Flexible(
                                  child: Text(c.rangoFechas,
                                      style: const TextStyle(
                                          color: RCColors.textSecondary,
                                          fontSize: 10),
                                      overflow: TextOverflow.ellipsis),
                                ),
                              ]),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: estadoColor.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                                color: estadoColor.withOpacity(0.3)),
                          ),
                          child: Row(mainAxisSize: MainAxisSize.min, children: [
                            Container(width: 5, height: 5,
                                decoration: BoxDecoration(
                                    color: estadoColor,
                                    shape: BoxShape.circle)),
                            const SizedBox(width: 4),
                            Text(c.estadoLabel,
                                style: TextStyle(
                                    color: estadoColor,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700)),
                          ]),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    
                    Row(children: [
                      Expanded(child: _MiniStat(
                          label: 'CARRERAS',
                          value: '${c.totalCarreras}',
                          icon: Icons.flag_rounded,
                          color: RCColors.red)),
                      const SizedBox(width: 8),
                      Expanded(child: _MiniStat(
                          label: 'PARTICIPANTES',
                          value: '${c.totalParticipantes}',
                          icon: Icons.people_rounded,
                          color: RCColors.iconBlue)),
                    ]),
                    const SizedBox(height: 12),

                    
                    if (c.listaCarreras.isNotEmpty) ...[
                      const Text('CARRERAS',
                          style: TextStyle(
                              color: RCColors.textSecondary,
                              fontSize: 9,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.6)),
                      const SizedBox(height: 6),
                      ...visible.map((r) => _CarreraItem(carrera: r)),
                      if (extras > 0) ...[
                        const SizedBox(height: 4),
                        Center(
                          child: Text('+$extras carreras más',
                              style: const TextStyle(
                                  color: RCColors.red,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600)),
                        ),
                      ],
                    ] else ...[
                      const SizedBox(height: 12),
                      Text('Sin carreras asignadas',
                          style: const TextStyle(
                              color: RCColors.textSecondary,
                              fontSize: 12)),
                      const SizedBox(height: 12),
                    ],

                    const SizedBox(height: 12),
                    Row(children: [
                      
                      const SizedBox(width: 8),
                      Expanded(
                        child: GestureDetector(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => ResultadosCampeonatoScreen(campeonato: c),
                              ),
                            );
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            decoration: BoxDecoration(
                              color: RCColors.card,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: RCColors.cardBorder),
                            ),
                            child: const Center(
                              child: Text('Ver resultados',
                                  style: TextStyle(
                                      color: RCColors.textPrimary,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700)),
                            ),
                          ),
                        ),
                      ),
                    ]),
                    const SizedBox(height: 12),
                    const Divider(color: RCColors.cardBorder, height: 16),
                    Row(mainAxisAlignment: MainAxisAlignment.end, children: [
                      if (onEdit != null) ...[
                        _ActionBtn(
                            icon: Icons.edit_rounded,
                            color: RCColors.iconBlue,
                            onTap: onEdit!),
                        const SizedBox(width: 6),
                      ],
                      if (onAction != null && actionIcon != null) ...[
                        _ActionBtn(
                            icon: actionIcon!,
                            color: actionColor ?? RCColors.green,
                            onTap: onAction!),
                        const SizedBox(width: 6),
                      ],
                      _ActionBtn(
                          icon: Icons.delete_rounded,
                          color: RCColors.red,
                          onTap: onDelete),
                    ]),
                  ],
                ),
              ),
            ),
            )
          ],
        ),

      ),
    );
  }


}



class _MiniStat extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;
  const _MiniStat({required this.label, required this.value,
      required this.icon, required this.color});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: RCColors.surface,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: RCColors.cardBorder),
        ),
        child: Row(children: [
          Icon(icon, color: color, size: 14),
          const SizedBox(width: 6),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(label,
                style: const TextStyle(
                    color: RCColors.textSecondary,
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.4)),
            Text(value,
                style: const TextStyle(
                    color: RCColors.textPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.w800)),
          ]),
        ]),
      );
}



class _CarreraItem extends StatelessWidget {
  final dynamic carrera;
  const _CarreraItem({required this.carrera});

  @override
  Widget build(BuildContext context) {
    final color = _tipoCarreraColor(carrera.tipo);
    final label = _tipoCarreraLabel(carrera.tipo);
    return Container(
      margin: const EdgeInsets.only(bottom: 4),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: RCColors.surface,
        borderRadius: BorderRadius.circular(7),
        border: Border.all(color: RCColors.cardBorder),
      ),
      child: Row(children: [
        Container(
          width: 22, height: 22,
          decoration: BoxDecoration(
            color: color.withOpacity(0.12),
            borderRadius: BorderRadius.circular(5),
          ),
          child: Icon(Icons.flag_rounded, color: color, size: 12),
        ),
        const SizedBox(width: 7),
        Expanded(
          child: Text(carrera.nombre,
              style: const TextStyle(
                  color: RCColors.textPrimary,
                  fontSize: 11,
                  fontWeight: FontWeight.w600),
              overflow: TextOverflow.ellipsis),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          decoration: BoxDecoration(
            color: color.withOpacity(0.12),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(label,
              style: TextStyle(
                  color: color, fontSize: 9, fontWeight: FontWeight.w700)),
        ),
      ]),
    );
  }
}



class _ActionBtn extends StatelessWidget {
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  const _ActionBtn({required this.icon, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Container(
          width: 30, height: 30,
          decoration: BoxDecoration(
            color: color.withOpacity(0.12),
            borderRadius: BorderRadius.circular(7),
            border: Border.all(color: color.withOpacity(0.25)),
          ),
          child: Icon(icon, color: color, size: 15),
        ),
      );
}



class _DeleteConfirmDialog extends StatelessWidget {
  final String nombre;
  const _DeleteConfirmDialog({required this.nombre});

  @override
  Widget build(BuildContext context) => Dialog(
        backgroundColor: Colors.transparent,
        child: Container(
          width: 360,
          decoration: BoxDecoration(
              color: RCColors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: RCColors.cardBorder)),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(children: [
                Container(
                  width: 52, height: 52,
                  decoration: BoxDecoration(
                      color: RCColors.red.withOpacity(0.12),
                      shape: BoxShape.circle),
                  child: const Icon(Icons.delete_outline_rounded,
                      color: RCColors.red, size: 26),
                ),
                const SizedBox(height: 14),
                const Text('¿Eliminar campeonato?',
                    style: TextStyle(color: RCColors.textPrimary,
                        fontSize: 17, fontWeight: FontWeight.w800)),
                const SizedBox(height: 8),
                Text('Vas a eliminar "$nombre". Esta acción no se puede deshacer.',
                    style: const TextStyle(color: RCColors.textSecondary,
                        fontSize: 13, height: 1.5),
                    textAlign: TextAlign.center),
              ]),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Row(children: [
                Expanded(child: GestureDetector(
                  onTap: () => Navigator.pop(context, false),
                  child: Container(height: 40,
                      decoration: BoxDecoration(color: RCColors.card,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: RCColors.cardBorder)),
                      child: const Center(child: Text('Cancelar',
                          style: TextStyle(color: RCColors.textSecondary,
                              fontSize: 13, fontWeight: FontWeight.w600)))),
                )),
                const SizedBox(width: 10),
                Expanded(child: GestureDetector(
                  onTap: () => Navigator.pop(context, true),
                  child: Container(height: 40,
                      decoration: BoxDecoration(color: RCColors.red,
                          borderRadius: BorderRadius.circular(8)),
                      child: const Center(child: Text('Eliminar',
                          style: TextStyle(color: Colors.white,
                              fontSize: 13, fontWeight: FontWeight.w700)))),
                )),
              ]),
            ),
          ]),
        ),
      );
}