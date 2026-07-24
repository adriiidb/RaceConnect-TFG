import 'package:flutter/material.dart';
import 'package:race_connect/models/club.dart';
import 'package:race_connect/providers/campeonatos_provider.dart';
import 'package:race_connect/providers/carreras_provider.dart';
import 'package:race_connect/providers/providers.dart';
import 'package:race_connect/screens/iniciar_carreras/precarrera_screen.dart';
import 'package:race_connect/services/club_service.dart';
import 'package:race_connect/services/home_service.dart';
import 'package:race_connect/services/storage_service_mobile.dart';
import 'package:race_connect/screens/screens.dart';
import 'package:race_connect/widgets/widgets.dart';
import 'package:provider/provider.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Club? _club;

  @override
  void initState() {
    super.initState();
    HomeService.getClubIdPorFirebaseUid();
    _loadClub();
    _refreshHome();
  }

  Future<void> _loadClub() async {
    try {
      final uid = await StorageService.read('uid');
      if (uid == null) return;

      final club = await ClubService.getClubByUid(uid);
      setState(() => _club = club);
    } catch (e) {
      
    }
  }

  Future<void> _refreshHome() async {
    await _loadClub();

    if (!mounted) return;

    await Future.wait([
      context.read<JugadoresProvider>().loadPlayers(),
      context.read<CircuitosProvider>().loadCircuitos(),
      context.read<CochesProvider>().loadCoches(),
      context.read<CarrerasProvider>().loadCarreras(),
      context.read<CampeonatosProvider>().loadCampeonatos(),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: RCColors.bg,
      appBar: RCAppBar(club: _club),
      drawer: RCDrawer(
        selectedIndex: 0,
        items: [
          RCNavItem(
            icon: Icons.home_rounded,
            label: 'Inicio',
            screen: const HomeScreen(),
          ),
          RCNavItem(
            icon: Icons.people_rounded,
            label: 'Jugadores',
            screen: JugadoresScreen(club: _club),
          ),
          RCNavItem(
            icon: Icons.flag_rounded,
            label: 'Carreras',
            screen: CarrerasScreen(club: _club),
          ),
          RCNavItem(
            icon: Icons.map_rounded,
            label: 'Circuitos',
            screen: CircuitosScreen(club: _club),
          ),
          RCNavItem(
            icon: Icons.emoji_events_rounded,
            label: 'Campeonatos',
            screen: CampeonatosScreen(club: _club),
          ),
          RCNavItem(
            icon: Icons.military_tech_rounded,
            label: 'Logros',
            screen: LogrosScreen(club: _club),
          ),
          RCNavItem(
            icon: Icons.directions_car_rounded,
            label: 'Coches',
            screen: CochesScreen(club: _club,),
          ),
        ],
      ),
      endDrawer: ProfilePanel(club: _club, onClubUpdated: _loadClub),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _refreshHome,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _WelcomeRow(),
                const SizedBox(height: 22),
          
                
                const _SectionLabel('Gestión principal'),
                const SizedBox(height: 12),
                _MainGrid(context: context, club: _club),
                const SizedBox(height: 22),
          
                
                
              ],
            ),
          ),
        ),
      ),
    );
  }
}



class _WelcomeRow extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    const meses = [
      '',
      'Ene',
      'Feb',
      'Mar',
      'Abr',
      'May',
      'Jun',
      'Jul',
      'Ago',
      'Sep',
      'Oct',
      'Nov',
      'Dic',
    ];
    final dateLabel = '${meses[now.month]} ${now.year}';

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            Text(
              '¡Bienvenido de nuevo! 👋',
              style: TextStyle(
                color: RCColors.textPrimary,
                fontSize: 22,
                fontWeight: FontWeight.w800,
              ),
            ),
            SizedBox(height: 3),
            Text(
              '¿Qué quieres gestionar hoy?',
              style: TextStyle(color: RCColors.textSecondary, fontSize: 13),
            ),
          ],
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
          decoration: BoxDecoration(
            color: RCColors.card,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: RCColors.cardBorder),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.calendar_today_rounded,
                color: RCColors.textSecondary,
                size: 13,
              ),
              const SizedBox(width: 6),
              Text(
                dateLabel,
                style: const TextStyle(
                  color: RCColors.textSecondary,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}



class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text.toUpperCase(),
      style: const TextStyle(
        color: RCColors.textSecondary,
        fontSize: 11,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.7,
      ),
    );
  }
}



class _MainGrid extends StatelessWidget {
  final Club? club;
  final BuildContext context;
  const _MainGrid({required this.context, required this.club});

  @override
  Widget build(BuildContext context) {
    final jugadores = context.watch<JugadoresProvider>().items.length;
    final circuitos = context.watch<CircuitosProvider>().items.length;
    final coches = context.watch<CochesProvider>().items.length;
    final carreras = context.watch<CarrerasProvider>().items.length;
    final campeonatos = context.watch<CampeonatosProvider>().items.length;

    return GridView.count(
      crossAxisCount: 3,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      childAspectRatio: 2,
      children: [
        _MainCard(
          icon: Icons.people_alt_rounded,
          label: 'Jugadores',
          subtitle: 'Gestiona tu equipo',
          accentColor: RCColors.red,
          badge: '$jugadores',
          onTap: () => _navigate(context, JugadoresScreen(club: club)),
        ),
        _MainCard(
          icon: Icons.flag_rounded,
          label: 'Carreras',
          subtitle: 'Historial y resultados',
          accentColor: RCColors.orange,
          badge: '$carreras',
          onTap: () => _navigate(context, CarrerasScreen(club: club)),
        ),
        _StartCard(onTap: () => _navigate(context, PreCarreraScreen(club: club))),
        _MainCard(
          icon: Icons.emoji_events_rounded,
          label: 'Campeonatos',
          subtitle: 'Temporadas activas',
          accentColor: RCColors.gold,
          badge: '$campeonatos',
          onTap: () => _navigate(context, CampeonatosScreen(club: club)),
        ),
        _MainCard(
          icon: Icons.military_tech_rounded,
          label: 'Logros',
          subtitle: 'Badges y récords',
          accentColor: RCColors.green,
          badge: '',
          onTap: () => _navigate(context, LogrosScreen(club: club)),
        ),
        _MainCard(
          icon: Icons.map_rounded,
          label: 'Circuitos',
          subtitle: 'Pistas disponibles',
          accentColor: RCColors.iconBlue,
          badge: '$circuitos',
          onTap: () => _navigate(context, CircuitosScreen(club: club)),
        ),
        _MainCard(
          icon: Icons.directions_car_rounded,
          label: 'Coches',
          subtitle: 'Flota registrada',
          accentColor: const Color(0xFFA855F7),
          badge: '$coches',
          onTap: () => _navigate(context, CochesScreen(club: club)),
        ),
      ],
    );
  }

  void _navigate(BuildContext ctx, Widget screen) {
    Navigator.push(ctx, MaterialPageRoute(builder: (_) => screen));
  }
}



class _ToolsGrid extends StatelessWidget {
  final BuildContext context;
  const _ToolsGrid({required this.context});

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 4,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      childAspectRatio: 1.1,
      children: [
      ],
    );
  }
}



class _MainCard extends StatefulWidget {
  final IconData icon;
  final String label;
  final String subtitle;
  final Color accentColor;
  final String badge;
  final VoidCallback onTap;

  const _MainCard({
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.accentColor,
    required this.badge,
    required this.onTap,
  });

  @override
  State<_MainCard> createState() => _MainCardState();
}

class _MainCardState extends State<_MainCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) => setState(() => _pressed = false),
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        transform: Matrix4.identity()..scale(_pressed ? 0.97 : 1.0),
        decoration: BoxDecoration(
          color: RCColors.card,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: _pressed
                ? widget.accentColor.withOpacity(0.5)
                : RCColors.cardBorder,
          ),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: Stack(
            children: [
              
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: Container(height: 3, color: widget.accentColor),
              ),
              
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 18, 14, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: widget.accentColor.withOpacity(0.14),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        widget.icon,
                        color: widget.accentColor,
                        size: 20,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      widget.label,
                      style: const TextStyle(
                        color: RCColors.textPrimary,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      widget.subtitle,
                      style: const TextStyle(
                        color: RCColors.textSecondary,
                        fontSize: 10,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              
              Positioned(
                top: 12,
                right: 12,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: widget.accentColor.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    widget.badge,
                    style: TextStyle(
                      color: widget.accentColor,
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}



class _StartCard extends StatefulWidget {
  final VoidCallback onTap;
  const _StartCard({required this.onTap});

  @override
  State<_StartCard> createState() => _StartCardState();
}

class _StartCardState extends State<_StartCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) => setState(() => _pressed = false),
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        transform: Matrix4.identity()..scale(_pressed ? 0.97 : 1.0),
        decoration: BoxDecoration(
          color: RCColors.red,
          borderRadius: BorderRadius.circular(14),
          boxShadow: const [
            BoxShadow(
              color: RCColors.redGlow,
              blurRadius: 16,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: Stack(
            children: [
              
              Positioned(
                top: -10,
                right: -10,
                child: Container(
                  width: 70,
                  height: 70,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
              Positioned(
                bottom: -16,
                right: 16,
                child: Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.06),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
              
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 18, 14, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.play_arrow_rounded,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                    const Spacer(),
                    const Text(
                      'Iniciar Carrera',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    const Text(
                      'Nueva sesión ahora',
                      style: TextStyle(color: Colors.white70, fontSize: 10),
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
}



class _ToolCard extends StatefulWidget {
  final IconData icon;
  final String label;
  final Color accentColor;
  final VoidCallback onTap;

  const _ToolCard({
    required this.icon,
    required this.label,
    required this.accentColor,
    required this.onTap,
  });

  @override
  State<_ToolCard> createState() => _ToolCardState();
}

class _ToolCardState extends State<_ToolCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) => setState(() => _pressed = false),
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        transform: Matrix4.identity()..scale(_pressed ? 0.96 : 1.0),
        decoration: BoxDecoration(
          color: RCColors.card,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: _pressed
                ? widget.accentColor.withOpacity(0.4)
                : RCColors.cardBorder,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: widget.accentColor.withOpacity(0.14),
                borderRadius: BorderRadius.circular(9),
              ),
              child: Icon(widget.icon, color: widget.accentColor, size: 18),
            ),
            const SizedBox(height: 8),
            Text(
              widget.label,
              style: const TextStyle(
                color: RCColors.textPrimary,
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
