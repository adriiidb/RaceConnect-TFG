import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:race_connect/models/club.dart';
import 'package:race_connect/models/jugador.dart';
import 'package:race_connect/models/logro.dart';
import 'package:race_connect/providers/jugador_provider.dart';
import 'package:race_connect/services/logro_service.dart';
import 'package:race_connect/widgets/widgets.dart';
import 'package:race_connect/screens/screens.dart';


enum _LogroFilter { all, unlocked, locked }

class LogrosScreen extends StatefulWidget {
  final Club? club;
  const LogrosScreen({super.key, this.club});

  @override
  State<LogrosScreen> createState() => _LogrosScreenState();
}

class _LogrosScreenState extends State<LogrosScreen> {
  
  List<Logro> _logros = [];
  bool _loadingLogros = false;
  String? _errorLogros;

  Jugador? _selectedJugador;
  _LogroFilter _filter = _LogroFilter.all;

  @override
  void initState() {
    super.initState();
    
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final provider = context.read<JugadoresProvider>();
      await provider.loadPlayers();
      
      if (provider.items.isNotEmpty && mounted) {
        _selectJugador(provider.items.first);
      }
    });
  }

  Future<void> _selectJugador(Jugador j) async {
    setState(() {
      _selectedJugador = j;
      _loadingLogros = true;
      _errorLogros = null;
      _logros = [];
    });
    try {
      final logros = await LogrosService.getLogrosByJugador(j.id);
      if (mounted) {
        setState(() {
          _logros = logros;
          _loadingLogros = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorLogros = e.toString();
          _loadingLogros = false;
        });
      }
    }
  }

  List<Logro> get _filteredLogros {
    switch (_filter) {
      case _LogroFilter.unlocked:
        return _logros.where((l) => l.isUnlocked).toList();
      case _LogroFilter.locked:
        return _logros.where((l) => !l.isUnlocked).toList();
      case _LogroFilter.all:
        return _logros;
    }
  }

  int get _totalUnlocked => _logros.where((l) => l.isUnlocked).length;
  int get _totalLocked   => _logros.where((l) => !l.isUnlocked).length;

  @override
  Widget build(BuildContext context) {
    
    final jugadoresProvider = context.watch<JugadoresProvider>();
    final jugadores = jugadoresProvider.items;
    final loadingJugadores = jugadoresProvider.loading;

    return Scaffold(
      backgroundColor: RCColors.bg,
      appBar: RCAppBar(club: widget.club,),
      drawer: RCDrawer(
        selectedIndex: 5,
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
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const RCSectionHeader(
                title: 'Logros',
                subtitle: 'Logros desbloqueados por tus jugadores',
              ),
              const SizedBox(height: 24),

              
              Row(children: [
                Expanded(child: RCStatCard(
                  label: 'Total Logros',
                  value: '${_logros.length}',
                  icon: Icons.military_tech_rounded,
                  accentColor: RCColors.gold,
                )),
                const SizedBox(width: 12),
                Expanded(child: RCStatCard(
                  label: 'Desbloqueados',
                  value: '$_totalUnlocked',
                  icon: Icons.lock_open_rounded,
                  accentColor: RCColors.green,
                )),
                const SizedBox(width: 12),
                Expanded(child: RCStatCard(
                  label: 'Bloqueados',
                  value: '$_totalLocked',
                  icon: Icons.lock_rounded,
                  accentColor: RCColors.textSecondary,
                )),
              ]),
              const SizedBox(height: 22),

              
              loadingJugadores
                  ? const SizedBox(
                      height: 48,
                      child: Center(
                        child: CircularProgressIndicator(
                            color: RCColors.red, strokeWidth: 2),
                      ),
                    )
                  : jugadores.isEmpty
                      ? const Text('No hay jugadores en el club',
                          style: TextStyle(
                              color: RCColors.textSecondary, fontSize: 13))
                      : _JugadoresRow(
                          jugadores: jugadores,
                          selected: _selectedJugador,
                          onSelect: _selectJugador,
                        ),
              const SizedBox(height: 22),

              
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _selectedJugador?.nombre ?? 'Selecciona un jugador',
                          style: const TextStyle(
                            color: RCColors.textPrimary,
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          _selectedJugador == null
                              ? 'Toca un jugador para ver sus logros'
                              : '$_totalUnlocked de ${_logros.length} desbloqueados',
                          style: const TextStyle(
                              color: RCColors.textSecondary, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                  _FilterTabs(
                    current: _filter,
                    onChanged: (f) => setState(() => _filter = f),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              
              _loadingLogros
                  ? const Padding(
                      padding: EdgeInsets.symmetric(vertical: 40),
                      child: Center(
                        child: CircularProgressIndicator(color: RCColors.red),
                      ),
                    )
                  : _errorLogros != null
                      ? _ErrorState(
                          onRetry: () => _selectedJugador != null
                              ? _selectJugador(_selectedJugador!)
                              : null,
                        )
                      : _selectedJugador == null
                          ? const _EmptySelectState()
                          : _filteredLogros.isEmpty
                              ? const _EmptyFilterState()
                              : _LogrosGrid(logros: _filteredLogros),
            ],
          ),
        ),
      ),
    );
  }
}



class _JugadoresRow extends StatelessWidget {
  final List<Jugador> jugadores;
  final Jugador? selected;
  final ValueChanged<Jugador> onSelect;

  const _JugadoresRow({
    required this.jugadores,
    required this.selected,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 48,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: jugadores.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (_, i) {
          final j = jugadores[i];
          final isSelected = selected?.id == j.id;
          return GestureDetector(
            onTap: () => onSelect(j),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: isSelected
                    ? RCColors.red.withOpacity(0.13)
                    : RCColors.card,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: isSelected ? RCColors.red : RCColors.cardBorder,
                  width: isSelected ? 1.5 : 1,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  
                  (j.avatarUrl != null && j.avatarUrl!.isNotEmpty)
                      ? ClipOval(
                          child: Image.asset(
                            'assets/avatars/${j.avatarUrl}.png',
                            width: 26, height: 26,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) =>
                                RCAvatar.fromName(j.nombre, size: 26),
                          ),
                        )
                      : RCAvatar.fromName(j.nombre, size: 26),
                  const SizedBox(width: 8),
                  Text(
                    j.nombre,
                    style: TextStyle(
                      color: isSelected
                          ? RCColors.textPrimary
                          : RCColors.textSecondary,
                      fontSize: 13,
                      fontWeight: isSelected
                          ? FontWeight.w700
                          : FontWeight.w500,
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
}



class _FilterTabs extends StatelessWidget {
  final _LogroFilter current;
  final ValueChanged<_LogroFilter> onChanged;
  const _FilterTabs({required this.current, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _FilterTab(label: 'Todos',      isActive: current == _LogroFilter.all,      onTap: () => onChanged(_LogroFilter.all)),
        const SizedBox(width: 6),
        _FilterTab(label: 'Obtenidos',  isActive: current == _LogroFilter.unlocked, onTap: () => onChanged(_LogroFilter.unlocked)),
        const SizedBox(width: 6),
        _FilterTab(label: 'Bloqueados', isActive: current == _LogroFilter.locked,   onTap: () => onChanged(_LogroFilter.locked)),
      ],
    );
  }
}

class _FilterTab extends StatelessWidget {
  final String label;
  final bool isActive;
  final VoidCallback onTap;
  const _FilterTab({required this.label, required this.isActive, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isActive ? RCColors.red.withOpacity(0.13) : RCColors.card,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isActive ? RCColors.red : RCColors.cardBorder,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isActive ? RCColors.red : RCColors.textSecondary,
            fontSize: 12,
            fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
      ),
    );
  }
}



class _LogrosGrid extends StatelessWidget {
  final List<Logro> logros;
  const _LogrosGrid({required this.logros});

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        crossAxisSpacing: 12,
        mainAxisSpacing: 4,
        childAspectRatio: 2,
      ),
      itemCount: logros.length,
      itemBuilder: (_, i) => _LogroCard(logro: logros[i]),
    );
  }
}

class _LogroCard extends StatelessWidget {
  final Logro logro;
  const _LogroCard({required this.logro});

  @override
  Widget build(BuildContext context) {
    final unlocked = logro.isUnlocked;

    return Opacity(
      opacity: unlocked ? 1.0 : 0.55,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 2),
        decoration: BoxDecoration(
          color: RCColors.card,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: unlocked
                ? RCColors.gold.withOpacity(0.3)
                : RCColors.cardBorder,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center, 
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            
            Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: unlocked
                        ? RCColors.gold.withOpacity(0.13)
                        : RCColors.surface,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Center(
                    child: Text(
                      logro.emoji,
                      style: TextStyle(
                        fontSize: 20,
                        color: unlocked ? null : Colors.white24,
                      ),
                    ),
                  ),
                ),
                if (!unlocked)
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.5),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.lock_rounded,
                      size: 16,
                      color: Colors.white54,
                    ),
                  ),
              ],
            ),

            const SizedBox(height: 8),

            
            Text(
              logro.tipoLabel,
              style: TextStyle(
                color: unlocked ? RCColors.gold : RCColors.textSecondary,
                fontSize: 9,
                fontWeight: FontWeight.w700,
              ),
              textAlign: TextAlign.center,
            ),

            const SizedBox(height: 4),

            
            Text(
              logro.titulo,
              style: const TextStyle(
                color: RCColors.textPrimary,
                fontSize: 11,
                fontWeight: FontWeight.w700,
                height: 1.2,
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),

            const SizedBox(height: 4),

            
            Text(
              unlocked ? logro.fechaFormateada : 'No desbloqueado',
              style: TextStyle(
                color: unlocked ? RCColors.gold : RCColors.textSecondary,
                fontSize: 10,
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}



class _EmptySelectState extends StatelessWidget {
  const _EmptySelectState();

  @override
  Widget build(BuildContext context) => const Padding(
        padding: EdgeInsets.symmetric(vertical: 48),
        child: Center(
          child: Column(children: [
            Icon(Icons.person_search_rounded,
                color: RCColors.textSecondary, size: 48),
            SizedBox(height: 12),
            Text('Selecciona un jugador',
                style: TextStyle(color: RCColors.textSecondary,
                    fontSize: 15, fontWeight: FontWeight.w500)),
            SizedBox(height: 4),
            Text('Toca un jugador para ver sus logros',
                style: TextStyle(color: RCColors.textSecondary, fontSize: 12)),
          ]),
        ),
      );
}

class _EmptyFilterState extends StatelessWidget {
  const _EmptyFilterState();

  @override
  Widget build(BuildContext context) => const Padding(
        padding: EdgeInsets.symmetric(vertical: 48),
        child: Center(
          child: Column(children: [
            Icon(Icons.military_tech_outlined,
                color: RCColors.textSecondary, size: 48),
            SizedBox(height: 12),
            Text('No hay logros en este filtro',
                style: TextStyle(color: RCColors.textSecondary,
                    fontSize: 15, fontWeight: FontWeight.w500)),
          ]),
        ),
      );
}

class _ErrorState extends StatelessWidget {
  final VoidCallback? onRetry;
  const _ErrorState({this.onRetry});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 48),
        child: Center(
          child: Column(children: [
            const Icon(Icons.wifi_off_rounded, color: RCColors.red, size: 48),
            const SizedBox(height: 12),
            const Text('Error al cargar los logros',
                style: TextStyle(color: RCColors.textPrimary,
                    fontSize: 15, fontWeight: FontWeight.w600)),
            const SizedBox(height: 20),
            if (onRetry != null)
              RCAddButton(label: 'Reintentar', onTap: onRetry!),
          ]),
        ),
      );
}