import 'package:flutter/material.dart';
import 'package:race_connect/models/club.dart';
import 'package:race_connect/screens/auth/login_screen.dart';
import 'package:race_connect/services/auth_service.dart';
import 'package:race_connect/services/club_service.dart';
import 'package:race_connect/widgets/core/colors.dart';
import 'package:race_connect/widgets/widgets/icon_clubes_picker_dialog.dart';







class ProfilePanelButton extends StatelessWidget {
  final Club? club;
  const ProfilePanelButton({super.key, this.club});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Scaffold.of(context).openEndDrawer();
      },
      child: Container(
        width: 36, height: 36,
        margin: const EdgeInsets.only(right: 16),
        decoration: BoxDecoration(
          color: RCColors.card,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: RCColors.cardBorder),
        ),
        child: (club?.logoUrl != null && club!.logoUrl.isNotEmpty)
            ? ClipRRect(
                borderRadius: BorderRadius.circular(7),
                child: Image.asset(club!.logoUrl, fit: BoxFit.cover),
              )
            : const Icon(Icons.shield_rounded,
                color: RCColors.textSecondary, size: 20),
      ),
    );
  }
}





class ProfilePanel extends StatelessWidget {
  final Club? club;
  final VoidCallback? onClubUpdated;

  const ProfilePanel({
    super.key,
    this.club,
    this.onClubUpdated,
  });

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: RCColors.surface,
      width: 300,
      child: Column(
        children: [
          
          Container(
            color: RCColors.card,
            child: SafeArea(
              bottom: false,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                decoration: const BoxDecoration(
                  border: Border(bottom: BorderSide(color: RCColors.cardBorder)),
                ),
                child: Row(
                  children: [
                    const Text(
                      'Mi Club',
                      style: TextStyle(
                        color: RCColors.textPrimary,
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const Spacer(),
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        width: 28, height: 28,
                        decoration: BoxDecoration(
                          color: RCColors.surface,
                          borderRadius: BorderRadius.circular(7),
                          border: Border.all(color: RCColors.cardBorder),
                        ),
                        child: const Icon(Icons.close_rounded,
                            color: RCColors.textSecondary, size: 15),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [

                  
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                        vertical: 28, horizontal: 20),
                    decoration: const BoxDecoration(
                      color: RCColors.surface,
                      border: Border(
                          bottom: BorderSide(color: RCColors.cardBorder)),
                    ),
                    child: Column(
                      children: [
                        
                        Container(
                          width: 84, height: 84,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: RCColors.red, width: 3),
                            color: RCColors.redDark,
                            boxShadow: const [
                              BoxShadow(
                                  color: RCColors.redGlow,
                                  blurRadius: 16,
                                  spreadRadius: 2),
                            ],
                          ),
                          child: (club?.logoUrl != null &&
                                  club!.logoUrl.isNotEmpty)
                              ? ClipOval(
                                  child: Image.asset(club!.logoUrl,
                                      fit: BoxFit.cover),
                                )
                              : const Icon(Icons.shield_rounded,
                                  color: Colors.white, size: 38),
                        ),
                        const SizedBox(height: 14),
                        Text(
                          club?.nombre ?? 'Mi Club',
                          style: const TextStyle(
                            color: RCColors.textPrimary,
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        if (club?.descripcion != null &&
                            club!.descripcion.isNotEmpty) ...[
                          const SizedBox(height: 6),
                          Text(
                            club!.descripcion,
                            style: const TextStyle(
                              color: RCColors.textSecondary,
                              fontSize: 13,
                              height: 1.4,
                            ),
                            textAlign: TextAlign.center,
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ],
                    ),
                  ),

                  
                  _NavSection(
                    label: 'Cuenta',
                    items: [
                      _NavItem(
                        icon: Icons.edit_rounded,
                        label: 'Editar perfil del club',
                        onTap: () async {
                          Navigator.pop(context); 
                          final saved = await showDialog<bool>(
                            context: context,
                            barrierColor: Colors.black.withOpacity(0.7),
                            builder: (_) => EditClubDialog(club: club),
                          );
                          if (saved == true) onClubUpdated?.call();
                        },
                      ),
                      _NavItem(
                        icon: Icons.settings_outlined,
                        label: 'Ajustes',
                        onTap: () => Navigator.pop(context),
                      ),
                      _NavItem(
                        icon: Icons.help_outline_rounded,
                        label: 'Ayuda',
                        onTap: () => Navigator.pop(context),
                      ),
                    ],
                  ),

                  
                  _NavSection(
                    label: 'Sesión',
                    items: [
                      _NavItem(
                        icon: Icons.logout_rounded,
                        label: 'Cerrar sesión',
                        color: RCColors.red,
                        onTap: () async {
                          Navigator.pop(context); 
                          AuthService().cerrarSesion();
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(builder: (context) => const LoginScreen()),
                          );
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}



class EditClubDialog extends StatefulWidget {
  final Club? club;
  const EditClubDialog({super.key, this.club});

  @override
  State<EditClubDialog> createState() => _EditClubDialogState();
}

class _EditClubDialogState extends State<EditClubDialog> {
  late final TextEditingController _nombreCtrl;
  late final TextEditingController _descCtrl;
  String? _selectedIconAsset; 
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _nombreCtrl = TextEditingController(text: widget.club?.nombre ?? '');
    _descCtrl   = TextEditingController(text: widget.club?.descripcion ?? '');
    _selectedIconAsset =
        (widget.club?.logoUrl != null && widget.club!.logoUrl.isNotEmpty)
            ? widget.club!.logoUrl
            : null;
  }

  @override
  void dispose() {
    _nombreCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  
  Future<void> _openIconClubesPicker() async {
    final picked = await showIconClubesPicker(
      context,
      currentId: _selectedIconAsset,
    );
    if (picked != null) setState(() => _selectedIconAsset = picked);
  }

  Future<void> _guardar() async {
    if (_nombreCtrl.text.trim().isEmpty) return;
    setState(() => _saving = true);
    try {
      await ClubService.updateClub(
        club: Club(id: widget.club!.id, nombre: _nombreCtrl.text.trim(), descripcion: _descCtrl.text.trim(), logoUrl: _selectedIconAsset!, firebaseUid: widget.club!.firebaseUid, configuracionJson: widget.club!.configuracionJson, fechaCreacion: widget.club!.fechaCreacion)
      );
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      setState(() => _saving = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text('Error: $e'), backgroundColor: RCColors.red),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final nombre = _nombreCtrl.text.trim();

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 40),
      child: Container(
        width: 460,
        decoration: BoxDecoration(
          color: RCColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: RCColors.cardBorder),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [

            
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
              decoration: const BoxDecoration(
                color: RCColors.card,
                borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
                border: Border(bottom: BorderSide(color: RCColors.cardBorder)),
              ),
              child: Row(children: [
                Container(
                  width: 34, height: 34,
                  decoration: BoxDecoration(
                      color: RCColors.red,
                      borderRadius: BorderRadius.circular(9)),
                  child: const Icon(Icons.edit_rounded,
                      color: Colors.white, size: 18),
                ),
                const SizedBox(width: 10),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Editar perfil del club',
                          style: TextStyle(color: RCColors.textPrimary,
                              fontSize: 16, fontWeight: FontWeight.w800)),
                      Text('Modifica los datos de tu club',
                          style: TextStyle(
                              color: RCColors.textSecondary, fontSize: 11)),
                    ],
                  ),
                ),
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Container(
                    width: 28, height: 28,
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

                    
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        
                        GestureDetector(
                          onTap: _openIconClubesPicker,
                          child: Stack(children: [
                            Container(
                              width: 70, height: 70,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                    color: RCColors.red, width: 3),
                                color: RCColors.redDark,
                              ),
                              child: _selectedIconAsset != null
                                  ? ClipOval(
                                      child: Image.asset(
                                          _selectedIconAsset!,
                                          fit: BoxFit.cover),
                                    )
                                  : const Icon(Icons.shield_rounded,
                                      color: Colors.white, size: 32),
                            ),
                            Positioned(
                              bottom: 0, right: 0,
                              child: Container(
                                width: 22, height: 22,
                                decoration: const BoxDecoration(
                                    color: RCColors.red,
                                    shape: BoxShape.circle),
                                child: const Icon(Icons.edit_rounded,
                                    color: Colors.white, size: 12),
                              ),
                            ),
                          ]),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                nombre.isEmpty ? 'Nombre del club' : nombre,
                                style: TextStyle(
                                  color: nombre.isEmpty
                                      ? RCColors.textSecondary
                                      : RCColors.textPrimary,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 4),
                              GestureDetector(
                                onTap: _openIconClubesPicker,
                                child: const Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.image_rounded,
                                        color: RCColors.red, size: 13),
                                    SizedBox(width: 4),
                                    Text('Cambiar icono',
                                        style: TextStyle(
                                            color: RCColors.red,
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600)),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    
                    _buildField(
                      label: 'Nombre del club',
                      controller: _nombreCtrl,
                      hint: 'Ej: Racing Club Pro',
                      onChanged: (_) => setState(() {}),
                    ),
                    const SizedBox(height: 14),

                    
                    _buildField(
                      label: 'Descripción',
                      controller: _descCtrl,
                      hint: 'Describe tu club...',
                      maxLines: 3,
                    ),
                  ],
                ),
              ),
            ),

            
            Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: 18, vertical: 12),
              decoration: const BoxDecoration(
                border: Border(top: BorderSide(color: RCColors.cardBorder)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      height: 38,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      decoration: BoxDecoration(
                          color: RCColors.card,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: RCColors.cardBorder)),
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
                      padding: const EdgeInsets.symmetric(horizontal: 18),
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
                                width: 16, height: 16,
                                child: CircularProgressIndicator(
                                    color: Colors.white, strokeWidth: 2))
                            : const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.save_rounded,
                                      color: Colors.white, size: 15),
                                  SizedBox(width: 5),
                                  Text('Guardar cambios',
                                      style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 13,
                                          fontWeight: FontWeight.w700)),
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
    );
  }

  Widget _buildField({
    required String label,
    required TextEditingController controller,
    required String hint,
    int maxLines = 1,
    ValueChanged<String>? onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label.toUpperCase(),
            style: const TextStyle(
                color: RCColors.textSecondary,
                fontSize: 11,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.6)),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          maxLines: maxLines,
          onChanged: onChanged,
          style: const TextStyle(color: RCColors.textPrimary, fontSize: 14),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(
                color: RCColors.textSecondary, fontSize: 14),
            filled: true,
            fillColor: RCColors.card,
            contentPadding: const EdgeInsets.symmetric(
                horizontal: 14, vertical: 13),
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
          ),
        ),
      ],
    );
  }
}



class _NavSection extends StatelessWidget {
  final String label;
  final List<_NavItem> items;
  const _NavSection({required this.label, required this.items});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 16, 12, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 8, bottom: 6),
            child: Text(
              label.toUpperCase(),
              style: const TextStyle(
                color: RCColors.textSecondary,
                fontSize: 10,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.7,
              ),
            ),
          ),
          ...items,
        ],
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.label,
    required this.onTap,
    this.color = RCColors.textSecondary,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(9),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        child: Row(children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 12),
          Text(label,
              style: TextStyle(
                  color: color,
                  fontSize: 14,
                  fontWeight: FontWeight.w500)),
        ]),
      ),
    );
  }
}