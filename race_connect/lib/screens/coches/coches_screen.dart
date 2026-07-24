import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:race_connect/models/club.dart';
import 'package:race_connect/models/coche.dart';
import 'package:race_connect/providers/coches_provider.dart';
import 'package:race_connect/screens/screens.dart';
import 'package:race_connect/widgets/widgets.dart';
import 'package:race_connect/widgets/widgets/delete_confirm_dialog.dart';

class CochesScreen extends StatefulWidget {
  final Club? club;
  const CochesScreen({super.key, this.club});

  @override
  State<CochesScreen> createState() => _CochesScreenState();
}

class _CochesScreenState extends State<CochesScreen> {
  final _searchController = TextEditingController();
  String _query = '';
  bool _advancedView = false;

  @override
  void initState() {
    super.initState();
    
    Future.microtask(() {
      context.read<CochesProvider>().loadCoches();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  
  List<Coche> _filteredCoches(List<Coche> coches) {
    return coches.where((c) {
      final q = _query.toLowerCase();
      return c.marca.toLowerCase().contains(q) ||
          c.modelo.toLowerCase().contains(q) ||
          '${c.numero}'.contains(q) ||
          c.color.toLowerCase().contains(q);
    }).toList();
  }

  
  Future<void> _onEdit(Coche c) async {
    final saved = await showEditCocheDialog(context, coche: c);
    if (saved == true) {
      
      context.read<CochesProvider>().loadCoches();
    }
  }

  Future<void> _onDelete(Coche c) async {
    final confirm = await showDialog<bool>(
      context: context,
      barrierColor: Colors.black.withOpacity(0.7),
      builder: (_) => DeleteConfirmDialog.forEntity(
        entityName: 'coche',
        itemDescription: '${c.marca} ${c.modelo} #${c.numero}',
      ),
    );

    if (confirm == true) {
      try {
        await context.read<CochesProvider>().deleteCoche(c);
        context.read<CochesProvider>().loadCoches();
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error: $e'), backgroundColor: RCColors.red),
          );
        }
      }
    }
  }

  
  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CochesProvider>();

    return Scaffold(
      backgroundColor: RCColors.bg,
      appBar: RCAppBar(club: widget.club,),
      drawer: RCDrawer(
        selectedIndex: 6,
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
            ? _buildLoading()
            : provider.error != null
            ? _buildError(provider)
            : _buildContent(provider),
      ),
    );
  }

  
  Widget _buildLoading() => const Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        CircularProgressIndicator(color: RCColors.red),
        SizedBox(height: 16),
        Text(
          'Cargando coches...',
          style: TextStyle(color: RCColors.textSecondary, fontSize: 14),
        ),
      ],
    ),
  );

  
  Widget _buildError(CochesProvider provider) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.wifi_off_rounded, color: RCColors.red, size: 48),
          const SizedBox(height: 12),
          const Text(
            'No se pudieron cargar los coches',
            style: TextStyle(
              color: RCColors.textPrimary,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            provider.error ?? '',
            style: const TextStyle(color: RCColors.textSecondary, fontSize: 13),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          RCAddButton(label: 'Reintentar', onTap: () => provider.loadCoches()),
        ],
      ),
    );
  }

  
  Widget _buildContent(CochesProvider provider) {
    final coches = provider.items;
    final filtered = _filteredCoches(coches);
    final conCaracteristicas = coches
        .where((c) => c.tieneCaracteristicas)
        .length;

    return RefreshIndicator(
      color: RCColors.red,
      backgroundColor: RCColors.card,
      onRefresh: () => provider.loadCoches(),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const RCSectionHeader(
              title: 'Gestión de Coches',
              subtitle: 'Administra los coches de tu club',
            ),
            const SizedBox(height: 24),

            
            Row(
              children: [
                Expanded(
                  child: RCStatCard(
                    label: 'Total Coches',
                    value: '${coches.length}',
                    icon: Icons.directions_car_rounded,
                    accentColor: RCColors.red,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: RCStatCard(
                    label: 'Marcas',
                    value: '${coches.map((c) => c.marca).toSet().length}',
                    icon: Icons.branding_watermark_outlined,
                    accentColor: RCColors.orange,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: RCStatCard(
                    label: 'Con Datos Técnicos',
                    value: '$conCaracteristicas',
                    icon: Icons.tune_rounded,
                    accentColor: const Color(0xFFA855F7),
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
                    hint: 'Buscar por marca, modelo o número...',
                    onChanged: (v) => setState(() => _query = v),
                  ),
                ),
                const SizedBox(width: 12),
                RCAddButton(
                  label: 'Añadir Coche',
                  onTap: () async {
                    final saved = await showCocheFormDialog(context);
                    if (saved == true) {
                      provider.loadCoches();
                    }
                  },
                ),
                const SizedBox(width: 12),
                _AdvancedSwitch(
                  value: _advancedView,
                  onChanged: (v) => setState(() => _advancedView = v),
                ),
              ],
            ),
            const SizedBox(height: 18),

            
            filtered.isEmpty
                ? _buildEmpty()
                : GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 14,
                          mainAxisSpacing: 14,
                          childAspectRatio: 1.25,
                        ),
                    itemCount: filtered.length,
                    itemBuilder: (_, i) => _CocheCard(
                      coche: filtered[i],
                      showAdvanced: _advancedView,
                      onEdit: () => _onEdit(filtered[i]),
                      onDelete: () => _onDelete(filtered[i]),
                    ),
                  ),
            const SizedBox(height: 14),

            RCTableFooter(total: filtered.length, itemLabel: 'coche'),
          ],
        ),
      ),
    );
  }

  Widget _buildEmpty() => const Padding(
    padding: EdgeInsets.all(48),
    child: Center(
      child: Column(
        children: [
          Icon(
            Icons.directions_car_outlined,
            color: RCColors.textSecondary,
            size: 48,
          ),
          SizedBox(height: 12),
          Text(
            'No se encontraron coches',
            style: TextStyle(
              color: RCColors.textSecondary,
              fontSize: 15,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    ),
  );
}





class _AdvancedSwitch extends StatelessWidget {
  final bool value;
  final ValueChanged<bool> onChanged;
  const _AdvancedSwitch({required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => onChanged(!value),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: RCColors.card,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: value ? RCColors.red.withOpacity(0.4) : RCColors.cardBorder,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Switch(
              value: value,
              onChanged: onChanged,
              activeColor: RCColors.red,
              activeTrackColor: RCColors.red.withOpacity(0.3),
              inactiveThumbColor: RCColors.textSecondary,
              inactiveTrackColor: RCColors.cardBorder,
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            const SizedBox(width: 6),
            Text(
              'Vista Avanzada',
              style: TextStyle(
                color: value ? RCColors.textPrimary : RCColors.textSecondary,
                fontSize: 13,
                fontWeight: value ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CocheCard extends StatelessWidget {
  final Coche coche;
  final bool showAdvanced;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _CocheCard({
    required this.coche,
    required this.showAdvanced,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final c = coche;
    return Container(
      decoration: BoxDecoration(
        color: RCColors.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: RCColors.cardBorder),
      ),
      child: Padding(
        padding: const EdgeInsets.all(10),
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
                      Row(
                        children: [
                          ClipOval(
                            child: Image.asset(
                              'assets/car_icons/${c.iconoUrl}.png',
                              width: 65,
                              height: 65,
                              fit: BoxFit.fill,
                              errorBuilder: (_, __, ___) =>
                                  RCAvatar.fromName(c.modelo),
                            ),
                          ),
                          SizedBox(width: 30),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${c.marca} ${c.modelo}',
                                style: const TextStyle(
                                  color: RCColors.textPrimary,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w800,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                              Text(
                                c.color,
                                style: const TextStyle(
                                  color: RCColors.textSecondary,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: RCColors.red.withOpacity(0.13),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: RCColors.red.withOpacity(0.3)),
                  ),
                  child: Text(
                    '#${c.numero}',
                    style: const TextStyle(
                      color: RCColors.red,
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 15),

            
            _InfoGrid(
              items: [
                _InfoItem('Marca', c.marca),
                _InfoItem('Modelo', c.modelo),
                _InfoItem('Número', '#${c.numero}'),
                _InfoItem('Color', c.color),
              ],
            ),

            
            AnimatedCrossFade(
              duration: const Duration(milliseconds: 200),
              crossFadeState: (showAdvanced && c.tieneCaracteristicas)
                  ? CrossFadeState.showSecond
                  : CrossFadeState.showFirst,
              firstChild: const SizedBox.shrink(),
              secondChild: Column(
                children: [
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 2),
                    child: Divider(color: RCColors.cardBorder, height: 1),
                  ),
                  _InfoGrid(
                    items: [
                      _InfoItem('Peso', c.peso),
                      _InfoItem('Potencia', c.potencia),
                      _InfoItem('Motor', c.tipoMotor),
                      _InfoItem('Neumáticos', c.neumaticos),
                    ],
                  ),
                ],
              ),
            ),

            
            if (showAdvanced && !c.tieneCaracteristicas)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  decoration: BoxDecoration(
                    color: RCColors.surface,
                    borderRadius: BorderRadius.circular(7),
                    border: Border.all(color: RCColors.cardBorder),
                  ),
                  child: const Text(
                    'Sin datos técnicos',
                    style: TextStyle(
                      color: RCColors.textSecondary,
                      fontSize: 11,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),

            const Spacer(),

            
            const Divider(color: RCColors.cardBorder, height: 5),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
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
      ),
    );
  }
}

class _InfoGrid extends StatelessWidget {
  final List<_InfoItem> items;
  const _InfoGrid({required this.items});

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      childAspectRatio: 3.5,
      mainAxisSpacing: 4,
      crossAxisSpacing: 8,
      children: items.map((item) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              item.label.toUpperCase(),
              style: const TextStyle(
                color: RCColors.textSecondary,
                fontSize: 9,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.4,
              ),
            ),
            Text(
              item.value,
              style: const TextStyle(
                color: RCColors.textPrimary,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ],
        );
      }).toList(),
    );
  }
}

class _InfoItem {
  final String label;
  final String value;
  const _InfoItem(this.label, this.value);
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
