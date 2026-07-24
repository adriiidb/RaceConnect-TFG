import 'package:flutter/material.dart';
import 'package:race_connect/models/avatar.dart';
import 'package:race_connect/models/jugador.dart';
import 'package:race_connect/services/storage_service.dart';
import 'package:race_connect/services/jugadores_service.dart';
import 'package:race_connect/widgets/core/colors.dart';
import 'avatar_picker_dialog.dart';








Future<bool?> showPlayerFormDialog(BuildContext context) {
  return showDialog<bool>(
    context: context,
    barrierColor: Colors.black.withOpacity(0.7),
    builder: (_) => const PlayerFormDialog(),
  );
}








Future<bool?> showEditPlayerDialog(BuildContext context, {required Jugador player}) {
  return showDialog<bool>(
    context: context,
    barrierColor: Colors.black.withOpacity(0.7),
    builder: (_) => PlayerFormDialog(player: player),
  );
}



class PlayerFormDialog extends StatefulWidget {
  
  final Jugador? player;

  const PlayerFormDialog({super.key, this.player});

  bool get isEditing => player != null;

  @override
  State<PlayerFormDialog> createState() => _PlayerFormDialogState();
}

class _PlayerFormDialogState extends State<PlayerFormDialog> {
  final _formKey          = GlobalKey<FormState>();
  late final TextEditingController _nombreController;
  late final TextEditingController _emailController;

  String? _selectedAvatarId;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    
    _nombreController = TextEditingController(text: widget.player?.nombre ?? '');
    _emailController  = TextEditingController(text: widget.player?.email ?? '');
    _selectedAvatarId = widget.player?.avatarUrl; 
  }

  @override
  void dispose() {
    _nombreController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  
  Future<void> _openAvatarPicker() async {
    final picked = await showAvatarPicker(
      context,
      currentId: _selectedAvatarId,
    );
    if (picked != null) setState(() => _selectedAvatarId = picked);
  }

  
  Widget _buildBigAvatar() {
    final av = _selectedAvatarId != null
        ? kAvailableAvatars.firstWhere(
            (a) => a.id == _selectedAvatarId,
            orElse: () => kAvailableAvatars.first,
          )
        : null;

    return GestureDetector(
      onTap: _openAvatarPicker,
      child: Stack(
        children: [
          Container(
            width: 72, height: 72,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: RCColors.red, width: 3),
            ),
            child: ClipOval(
              child: av != null
                  ? Image.asset(av.asset, fit: BoxFit.cover)
                  : Container(
                      color: RCColors.redDark,
                      child: Center(
                        child: Text(
                          _initials(_nombreController.text),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
            ),
          ),
          Positioned(
            bottom: 0, right: 0,
            child: Container(
              width: 22, height: 22,
              decoration: const BoxDecoration(
                color: RCColors.red,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.edit_rounded, color: Colors.white, size: 12),
            ),
          ),
        ],
      ),
    );
  }

  
  Widget _buildField({
    required String label,
    required TextEditingController controller,
    required String hint,
    required String? Function(String?) validator,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label.toUpperCase(),
          style: const TextStyle(
            color: RCColors.textSecondary,
            fontSize: 11,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.6,
          ),
        ),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          validator: validator,
          keyboardType: keyboardType,
          onChanged: (_) => setState(() {}),
          style: const TextStyle(color: RCColors.textPrimary, fontSize: 14),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(color: RCColors.textSecondary, fontSize: 14),
            filled: true,
            fillColor: RCColors.card,
            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: RCColors.cardBorder),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: RCColors.cardBorder),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: RCColors.red),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: RCColors.red),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: RCColors.red),
            ),
            errorStyle: const TextStyle(color: RCColors.red, fontSize: 11),
          ),
        ),
      ],
    );
  }

  
  Future<void> _guardar(Jugador? jugadorAnterior) async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      if (widget.isEditing) {
        await JugadoresService.updatePlayer(
          jugador: Jugador(id: jugadorAnterior!.id, clubId: jugadorAnterior.clubId, nombre: _nombreController.text.trim(), email: _emailController.text.trim(), avatarUrl: _selectedAvatarId,victorias: jugadorAnterior.victorias, carreras: jugadorAnterior.carreras, podios: jugadorAnterior.podios,mundiales: jugadorAnterior.mundiales, fechaRegistro: jugadorAnterior.fechaRegistro)
        );
      } else {
        int idClub = 0;
        String? idClubStorage = await StorageService.read('idClub');
        idClubStorage != null ? idClub = int.parse(idClubStorage) : '';
        await JugadoresService.createPlayer(jugador: Jugador(id: 0, clubId: idClub, nombre: _nombreController.text.trim(), email: _emailController.text.trim(), avatarUrl: _selectedAvatarId,victorias: 0, carreras: 0, podios: 0, mundiales: 0, fechaRegistro: DateTime.now()));
      }
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      setState(() => _saving = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: RCColors.red),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final nombre = _nombreController.text.trim();
    final email  = _emailController.text.trim();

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
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [

              
              _DialogHeader(
                isEditing: widget.isEditing,
                onClose: () => Navigator.pop(context),
              ),

              
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [

                      
                      Row(
                        children: [
                          _buildBigAvatar(),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  nombre.isEmpty ? 'Nombre del jugador' : nombre,
                                  style: TextStyle(
                                    color: nombre.isEmpty
                                        ? RCColors.textSecondary
                                        : RCColors.textPrimary,
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  email.isEmpty ? 'email@ejemplo.com' : email,
                                  style: const TextStyle(
                                    color: RCColors.textSecondary,
                                    fontSize: 12,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 6),
                                GestureDetector(
                                  onTap: _openAvatarPicker,
                                  child: const Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(Icons.image_rounded,
                                          color: RCColors.red, size: 13),
                                      SizedBox(width: 4),
                                      Text('Cambiar avatar',
                                          style: TextStyle(
                                            color: RCColors.red,
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                          )),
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
                        label: 'Nombre completo',
                        controller: _nombreController,
                        hint: 'Ej: Carlos Sainz',
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'El nombre es obligatorio'
                            : null,
                      ),
                      const SizedBox(height: 14),
                      _buildField(
                        label: 'Email',
                        controller: _emailController,
                        hint: 'Ej: carlos@racing.com',
                        keyboardType: TextInputType.emailAddress,
                        validator: (v) {
                          if (v == null || v.trim().isEmpty) return 'El email es obligatorio';
                          final ok = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(v.trim());
                          return ok ? null : 'Introduce un email válido';
                        },
                      ),
                    ],
                  ),
                ),
              ),

              
              _DialogFooter(
                isEditing: widget.isEditing,
                saving: _saving,
                onCancel: () => Navigator.pop(context),
                onSave: () => _guardar(widget.player),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _initials(String nombre) {
    if (nombre.trim().isEmpty) return '?';
    final parts = nombre.trim().split(' ');
    return parts.length >= 2
        ? '${parts[0][0]}${parts[1][0]}'.toUpperCase()
        : nombre.substring(0, nombre.length.clamp(0, 2)).toUpperCase();
  }
}



class _DialogHeader extends StatelessWidget {
  final bool isEditing;
  final VoidCallback onClose;
  const _DialogHeader({required this.isEditing, required this.onClose});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      decoration: const BoxDecoration(
        color: RCColors.card,
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
        border: Border(bottom: BorderSide(color: RCColors.cardBorder)),
      ),
      child: Row(
        children: [
          Container(
            width: 34, height: 34,
            decoration: BoxDecoration(
              color: RCColors.red,
              borderRadius: BorderRadius.circular(9),
            ),
            child: Icon(
              isEditing ? Icons.edit_rounded : Icons.person_add_rounded,
              color: Colors.white, size: 19,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isEditing ? 'Editar Jugador' : 'Añadir Jugador',
                  style: const TextStyle(
                      color: RCColors.textPrimary,
                      fontSize: 16,
                      fontWeight: FontWeight.w800),
                ),
                Text(
                  isEditing
                      ? 'Modifica los datos del jugador'
                      : 'Rellena los datos del nuevo jugador',
                  style: const TextStyle(
                      color: RCColors.textSecondary, fontSize: 11),
                ),
              ],
            ),
          ),
          GestureDetector(
            onTap: onClose,
            child: Container(
              width: 28, height: 28,
              decoration: BoxDecoration(
                color: RCColors.card,
                borderRadius: BorderRadius.circular(7),
                border: Border.all(color: RCColors.cardBorder),
              ),
              child: const Icon(Icons.close_rounded,
                  color: RCColors.textSecondary, size: 15),
            ),
          ),
        ],
      ),
    );
  }
}

class _DialogFooter extends StatelessWidget {
  final bool isEditing;
  final bool saving;
  final VoidCallback onCancel;
  final VoidCallback onSave;
  const _DialogFooter({
    required this.isEditing,
    required this.saving,
    required this.onCancel,
    required this.onSave,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: RCColors.cardBorder)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          GestureDetector(
            onTap: onCancel,
            child: Container(
              height: 38,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: RCColors.card,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: RCColors.cardBorder),
              ),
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
            onTap: saving ? null : onSave,
            child: Container(
              height: 38,
              padding: const EdgeInsets.symmetric(horizontal: 18),
              decoration: BoxDecoration(
                color: RCColors.red,
                borderRadius: BorderRadius.circular(8),
                boxShadow: const [
                  BoxShadow(color: RCColors.redGlow, blurRadius: 10),
                ],
              ),
              child: Center(
                child: saving
                    ? const SizedBox(
                        width: 16, height: 16,
                        child: CircularProgressIndicator(
                            color: Colors.white, strokeWidth: 2),
                      )
                    : Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            isEditing ? Icons.save_rounded : Icons.check_rounded,
                            color: Colors.white, size: 15,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            isEditing ? 'Guardar Cambios' : 'Guardar Jugador',
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 13,
                                fontWeight: FontWeight.w700),
                          ),
                        ],
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}