import 'package:flutter/material.dart';
import 'package:race_connect/models/club.dart';
import 'package:race_connect/screens/home/home_screen.dart';
import 'package:race_connect/services/storage_service.dart';
import 'package:race_connect/services/club_service.dart';
import 'package:race_connect/widgets/core/colors.dart';

class ClubScreen extends StatefulWidget {
  const ClubScreen({super.key});

  @override
  State<ClubScreen> createState() => _ClubScreenState();
}

class _ClubScreenState extends State<ClubScreen> {

  
  String? _selectedIcon;
  bool _saving = false;

  final _nombreController      = TextEditingController();
  final _descripcionController = TextEditingController();

  
  static const _iconAssets = [
    'assets/club_icons/club_1.png',
    'assets/club_icons/club_2.png',
    'assets/club_icons/club_3.png',
    'assets/club_icons/club_4.png',
    'assets/club_icons/club_5.png',
    'assets/club_icons/club_6.png',
    'assets/club_icons/club_7.png',
    'assets/club_icons/club_8.png',
    'assets/club_icons/club_9.png',
    'assets/club_icons/club_10.png',
    'assets/club_icons/club_11.png',
    'assets/club_icons/club_12.png',
  ];

  @override
  void dispose() {
    _nombreController.dispose();
    _descripcionController.dispose();
    super.dispose();
  }

  
  void _openIconPicker() {
    showDialog(
      context: context,
      barrierColor: Colors.black.withOpacity(0.7),
      builder: (_) => Dialog(
        backgroundColor: Colors.transparent,
        child: Container(
          width: 380,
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
                child: Row(
                  children: [
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Elige el icono del club',
                              style: TextStyle(color: RCColors.textPrimary,
                                  fontSize: 16, fontWeight: FontWeight.w800)),
                          Text('Toca uno para seleccionarlo',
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
                          border: Border.all(color: RCColors.cardBorder),
                        ),
                        child: const Icon(Icons.close_rounded,
                            color: RCColors.textSecondary, size: 15),
                      ),
                    ),
                  ],
                ),
              ),

              
              Padding(
                padding: const EdgeInsets.all(16),
                child: GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 4,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                  ),
                  itemCount: _iconAssets.length,
                  itemBuilder: (_, i) {
                    final asset = _iconAssets[i];
                    final isSelected = _selectedIcon == asset;
                    return GestureDetector(
                      onTap: () {
                        setState(() => _selectedIcon = asset);
                        Navigator.pop(context);
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 150),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: isSelected ? RCColors.red : RCColors.cardBorder,
                            width: isSelected ? 2.5 : 1.5,
                          ),
                          boxShadow: isSelected
                              ? const [BoxShadow(
                                  color: RCColors.redGlow,
                                  blurRadius: 10, spreadRadius: 1)]
                              : null,
                        ),
                        child: ClipOval(
                          child: Image.asset(asset, fit: BoxFit.cover),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  
  Future<void> _crearClub() async {
    final nombre = _nombreController.text.trim();
    final descripcion = _descripcionController.text.trim();
    if (nombre.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('El nombre del club es obligatorio'),
          backgroundColor: RCColors.red,
        ),
      );
      return;
    }

    
    final uid = await StorageService.read('uid');
    if (uid == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Error: sesión no encontrada'),
          backgroundColor: RCColors.red,
        ),
      );
      return;
    }

    setState(() => _saving = true);
    try {
      final club = Club(
        id: 0,
        nombre: nombre,
        descripcion: descripcion,
        logoUrl: _selectedIcon ?? '',   
        firebaseUid: uid,
        configuracionJson: {},
        fechaCreacion: DateTime.now(),
      );
      await ClubService.createClub(club: club);
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const HomeScreen()),
        );
      }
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
    return Scaffold(
      backgroundColor: RCColors.bg,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Container(
            width: 860,
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: const LinearGradient(
                colors: [RCColors.card, RCColors.surface],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              border: Border.all(color: RCColors.cardBorder, width: 1.5),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                
                Row(children: [
                  Container(
                    width: 40, height: 40,
                    decoration: BoxDecoration(
                      color: RCColors.red,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.shield_rounded,
                        color: Colors.white, size: 22),
                  ),
                  const SizedBox(width: 12),
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Crea tu Club',
                          style: TextStyle(color: RCColors.textPrimary,
                              fontSize: 24, fontWeight: FontWeight.w800)),
                      Text('Configura los datos de tu club de carreras',
                          style: TextStyle(
                              color: RCColors.textSecondary, fontSize: 13)),
                    ],
                  ),
                ]),
                const SizedBox(height: 28),

                
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildField(
                            label: 'Nombre del Club',
                            hint: 'Dale un nombre único a tu club',
                            controller: _nombreController,
                          ),
                          const SizedBox(height: 20),
                          _buildField(
                            label: 'Descripción',
                            hint: 'Describe tu club brevemente...',
                            controller: _descripcionController,
                            maxLines: 4,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 40),

                    
                    Column(
                      children: [
                        const Text('Icono del Club',
                            style: TextStyle(color: RCColors.textPrimary,
                                fontSize: 14, fontWeight: FontWeight.w700)),
                        const SizedBox(height: 4),
                        const Text('Toca para elegir',
                            style: TextStyle(
                                color: RCColors.textSecondary, fontSize: 12)),
                        const SizedBox(height: 16),

                        
                        GestureDetector(
                          onTap: _openIconPicker,
                          child: Stack(
                            children: [
                              Container(
                                width: 140, height: 140,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: RCColors.card,
                                  border: Border.all(
                                    color: _selectedIcon != null
                                        ? RCColors.red
                                        : RCColors.cardBorder,
                                    width: 2.5,
                                  ),
                                  boxShadow: _selectedIcon != null
                                      ? const [BoxShadow(
                                          color: RCColors.redGlow,
                                          blurRadius: 16, spreadRadius: 2)]
                                      : null,
                                ),
                                child: _selectedIcon != null
                                    ? ClipOval(
                                        child: Image.asset(
                                          _selectedIcon!,
                                          fit: BoxFit.cover,
                                        ),
                                      )
                                    : const Icon(Icons.add_photo_alternate_outlined,
                                        color: RCColors.textSecondary, size: 40),
                              ),
                              
                              Positioned(
                                bottom: 4, right: 4,
                                child: Container(
                                  width: 28, height: 28,
                                  decoration: const BoxDecoration(
                                    color: RCColors.red,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(Icons.edit_rounded,
                                      color: Colors.white, size: 14),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          _selectedIcon != null ? 'Icono seleccionado ✓' : 'Sin icono',
                          style: TextStyle(
                            color: _selectedIcon != null
                                ? RCColors.green
                                : RCColors.textSecondary,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 28),

                
                Align(
                  alignment: Alignment.centerRight,
                  child: GestureDetector(
                    onTap: _saving ? null : _crearClub,
                    child: Container(
                      height: 46,
                      padding: const EdgeInsets.symmetric(horizontal: 28),
                      decoration: BoxDecoration(
                        color: RCColors.red,
                        borderRadius: BorderRadius.circular(10),
                        boxShadow: const [
                          BoxShadow(color: RCColors.redGlow, blurRadius: 12,
                              offset: Offset(0, 4)),
                        ],
                      ),
                      child: Center(
                        child: _saving
                            ? const SizedBox(
                                width: 20, height: 20,
                                child: CircularProgressIndicator(
                                    color: Colors.white, strokeWidth: 2.5))
                            : const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text('Crear Club',
                                      style: TextStyle(color: Colors.white,
                                          fontSize: 15, fontWeight: FontWeight.w700)),
                                  SizedBox(width: 8),
                                  Icon(Icons.arrow_forward_rounded,
                                      color: Colors.white, size: 18),
                                ],
                              ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildField({
    required String label,
    required String hint,
    required TextEditingController controller,
    int maxLines = 1,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: const TextStyle(color: RCColors.textPrimary,
                fontSize: 14, fontWeight: FontWeight.w700)),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          maxLines: maxLines,
          style: const TextStyle(color: RCColors.textPrimary, fontSize: 14),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(color: RCColors.textSecondary, fontSize: 14),
            filled: true,
            fillColor: RCColors.card,
            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: RCColors.cardBorder),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: RCColors.red, width: 2),
            ),
          ),
        ),
      ],
    );
  }
}