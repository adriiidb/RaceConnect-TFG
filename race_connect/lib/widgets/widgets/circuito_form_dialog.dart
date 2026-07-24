import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:race_connect/models/circuito.dart';
import 'package:race_connect/services/circuitos_service.dart';
import 'package:race_connect/widgets/core/colors.dart';
import 'package:race_connect/widgets/widgets/rc_status_badge.dart';

import '../../services/storage_service.dart';

Future<bool?> showCircuitoFormDialog(BuildContext context) {
  return showDialog<bool>(
    context: context,
    barrierColor: Colors.black.withOpacity(0.7),
    builder: (_) => const CircuitoFormDialog(),
  );
}

Future<bool?> showEditCircuitoDialog(BuildContext context,
    {required Circuito circuito}) {
  return showDialog<bool>(
    context: context,
    barrierColor: Colors.black.withOpacity(0.7),
    builder: (_) => CircuitoFormDialog(circuito: circuito),
  );
}


const _dificultades = ['FACIL', 'MEDIO', 'DIFICIL'];

Color _colorDificultad(String d) {
  switch (d) {
    case 'FACIL':  return RCColors.green;
    case 'MEDIO':  return RCColors.gold;
    case 'DIFICIL': return RCColors.red;
    default:       return RCColors.textSecondary;
  }
}

String _labelDificultad(String d) {
  switch (d) {
    case 'FACIL':  return 'Fácil';
    case 'MEDIO':  return 'Medio';
    case 'DIFICIL': return 'Difícil';
    default:       return d;
  }
}

class CircuitoFormDialog extends StatefulWidget {
  final Circuito? circuito;
  const CircuitoFormDialog({super.key, this.circuito});
  bool get isEditing => circuito != null;

  @override
  State<CircuitoFormDialog> createState() => _CircuitoFormDialogState();
}

class _CircuitoFormDialogState extends State<CircuitoFormDialog> {
  final _formKey     = GlobalKey<FormState>();
  late final TextEditingController _nombreCtrl;
  late final TextEditingController _descCtrl;
  late final TextEditingController _carrilesCtrl;
  late final TextEditingController _longitudCtrl;

  String _dificultad = 'MEDIO';
  bool _activo  = true;
  bool _saving  = false;

  @override
  void initState() {
    super.initState();
    _nombreCtrl   = TextEditingController(text: widget.circuito?.nombre ?? '');
    _descCtrl     = TextEditingController(text: widget.circuito?.descripcion ?? '');
    _carrilesCtrl = TextEditingController(text: widget.circuito?.carriles.toString() ?? '');
    _longitudCtrl = TextEditingController(text: widget.circuito?.longitud.toString() ?? '');
    _dificultad   = (widget.circuito?.dificultad.isNotEmpty ?? false)
        ? widget.circuito!.dificultad
        : 'MEDIO';
    _activo = widget.circuito?.activo ?? true;
  }

  @override
  void dispose() {
    _nombreCtrl.dispose();
    _descCtrl.dispose();
    _carrilesCtrl.dispose();
    _longitudCtrl.dispose();
    super.dispose();
  }

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      if (widget.isEditing) {
        await CircuitosService.updateCircuito(
          circuito: Circuito(id: widget.circuito!.id, clubId: widget.circuito!.clubId, nombre: _nombreCtrl.text.trim(), descripcion: _descCtrl.text.trim(), carriles: int.parse(_carrilesCtrl.text), longitud: int.parse(_longitudCtrl.text), dificultad: _dificultad, activo: _activo),
        );
      } else {
        int idClub = 0;
        String? idClubStorage = await StorageService.read('idClub');
        idClubStorage != null ? idClub = int.parse(idClubStorage) : '';
        await CircuitosService.createCircuito(
          circuito: Circuito(id: -1, clubId: idClub, nombre: _nombreCtrl.text.trim(), descripcion: _descCtrl.text.trim(), carriles: int.parse(_carrilesCtrl.text), longitud: int.parse(_longitudCtrl.text), dificultad: _dificultad, activo: _activo),
        );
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

  Widget _buildField({
    required String label,
    required TextEditingController controller,
    required String hint,
    String? Function(String?)? validator,
    TextInputType keyboardType = TextInputType.text,
    List<TextInputFormatter>? inputFormatters,
    int maxLines = 1,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label.toUpperCase(),
            style: const TextStyle(
                color: RCColors.textSecondary, fontSize: 11,
                fontWeight: FontWeight.w700, letterSpacing: 0.6)),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          validator: validator,
          keyboardType: keyboardType,
          inputFormatters: inputFormatters,
          maxLines: maxLines,
          style: const TextStyle(color: RCColors.textPrimary, fontSize: 14),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(color: RCColors.textSecondary, fontSize: 14),
            filled: true, fillColor: RCColors.card,
            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: RCColors.cardBorder)),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: RCColors.cardBorder)),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: RCColors.red)),
            errorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: RCColors.red)),
            focusedErrorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: RCColors.red)),
            errorStyle: const TextStyle(color: RCColors.red, fontSize: 11),
          ),
        ),
      ],
    );
  }

  
  Widget _buildDificultadSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('DIFICULTAD',
            style: TextStyle(color: RCColors.textSecondary, fontSize: 11,
                fontWeight: FontWeight.w700, letterSpacing: 0.6)),
        const SizedBox(height: 8),
        Row(
          children: _dificultades.map((d) {
            final isSelected = _dificultad == d;
            final color = _colorDificultad(d);
            return Expanded(
              child: GestureDetector(
                onTap: () => setState(() => _dificultad = d),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  margin: EdgeInsets.only(
                    right: d != _dificultades.last ? 8 : 0,
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  decoration: BoxDecoration(
                    color: isSelected ? color.withOpacity(0.15) : RCColors.card,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: isSelected ? color : RCColors.cardBorder,
                      width: isSelected ? 1.5 : 1,
                    ),
                  ),
                  child: Column(
                    children: [
                      Icon(
                        d == 'FACIL'
                            ? Icons.sentiment_satisfied_rounded
                            : d == 'MEDIO'
                                ? Icons.sentiment_neutral_rounded
                                : Icons.sentiment_very_dissatisfied_rounded,
                        color: isSelected ? color : RCColors.textSecondary,
                        size: 20,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _labelDificultad(d),
                        style: TextStyle(
                          color: isSelected ? color : RCColors.textSecondary,
                          fontSize: 12,
                          fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 40),
      child: Container(
        width: 480,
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

              
              Container(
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
                      decoration: BoxDecoration(color: RCColors.red,
                          borderRadius: BorderRadius.circular(9)),
                      child: Icon(
                        widget.isEditing ? Icons.edit_rounded : Icons.add_road_rounded,
                        color: Colors.white, size: 19),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.isEditing ? 'Editar Circuito' : 'Añadir Circuito',
                            style: const TextStyle(color: RCColors.textPrimary,
                                fontSize: 16, fontWeight: FontWeight.w800),
                          ),
                          Text(
                            widget.isEditing
                                ? 'Modifica los datos del circuito'
                                : 'Rellena los datos del nuevo circuito',
                            style: const TextStyle(
                                color: RCColors.textSecondary, fontSize: 11),
                          ),
                        ],
                      ),
                    ),
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        width: 28, height: 28,
                        decoration: BoxDecoration(color: RCColors.card,
                            borderRadius: BorderRadius.circular(7),
                            border: Border.all(color: RCColors.cardBorder)),
                        child: const Icon(Icons.close_rounded,
                            color: RCColors.textSecondary, size: 15),
                      ),
                    ),
                  ],
                ),
              ),

              
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildField(
                        label: 'Nombre del circuito',
                        controller: _nombreCtrl,
                        hint: 'Ej: Gran Circuito de Monza',
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'El nombre es obligatorio' : null,
                      ),
                      const SizedBox(height: 14),
                      _buildField(
                        label: 'Descripción',
                        controller: _descCtrl,
                        hint: 'Describe el circuito brevemente...',
                        maxLines: 3,
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'La descripción es obligatoria' : null,
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(
                            child: _buildField(
                              label: 'Carriles',
                              controller: _carrilesCtrl,
                              hint: 'Ej: 3',
                              keyboardType: TextInputType.number,
                              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                              validator: (v) {
                                if (v == null || v.isEmpty) return 'Obligatorio';
                                if (int.tryParse(v) == null) return 'Número inválido';
                                return null;
                              },
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: _buildField(
                              label: 'Longitud (metros)',
                              controller: _longitudCtrl,
                              hint: 'Ej: 5793',
                              keyboardType: TextInputType.number,
                              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                              validator: (v) {
                                if (v == null || v.isEmpty) return 'Obligatorio';
                                if (int.tryParse(v) == null) return 'Número inválido';
                                return null;
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),

                      
                      _buildDificultadSelector(),
                      const SizedBox(height: 14),

                      
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 12),
                        decoration: BoxDecoration(
                          color: RCColors.card,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: RCColors.cardBorder),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.circle_outlined,
                                color: RCColors.textSecondary, size: 18),
                            const SizedBox(width: 10),
                            const Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Estado del circuito',
                                      style: TextStyle(color: RCColors.textPrimary,
                                          fontSize: 13, fontWeight: FontWeight.w600)),
                                  Text('Indica si el circuito está disponible',
                                      style: TextStyle(
                                          color: RCColors.textSecondary, fontSize: 11)),
                                ],
                              ),
                            ),
                            RCStatusBadge(
                              status: _activo ? RCStatus.active : RCStatus.inactive,
                            ),
                            const SizedBox(width: 10),
                            Switch(
                              value: _activo,
                              onChanged: (v) => setState(() => _activo = v),
                              activeColor: RCColors.green,
                              activeTrackColor: RCColors.green.withOpacity(0.3),
                              inactiveThumbColor: RCColors.textSecondary,
                              inactiveTrackColor: RCColors.cardBorder,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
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
                        decoration: BoxDecoration(color: RCColors.card,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: RCColors.cardBorder)),
                        child: const Center(child: Text('Cancelar',
                            style: TextStyle(color: RCColors.textSecondary,
                                fontSize: 13, fontWeight: FontWeight.w600))),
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
                            BoxShadow(color: RCColors.redGlow, blurRadius: 10)
                          ],
                        ),
                        child: Center(
                          child: _saving
                              ? const SizedBox(width: 16, height: 16,
                                  child: CircularProgressIndicator(
                                      color: Colors.white, strokeWidth: 2))
                              : Row(mainAxisSize: MainAxisSize.min, children: [
                                  Icon(
                                    widget.isEditing ? Icons.save_rounded : Icons.check_rounded,
                                    color: Colors.white, size: 15),
                                  const SizedBox(width: 5),
                                  Text(
                                    widget.isEditing ? 'Guardar Cambios' : 'Añadir Circuito',
                                    style: const TextStyle(color: Colors.white,
                                        fontSize: 13, fontWeight: FontWeight.w700)),
                                ]),
                        ),
                      ),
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