import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:race_connect/models/circuito.dart';
import 'package:race_connect/models/carrera.dart';
import 'package:race_connect/providers/circuitos_provider.dart';
import 'package:race_connect/services/carreras_service.dart';
import 'package:race_connect/services/storage_service.dart';
import 'package:race_connect/widgets/core/colors.dart';



Future<bool?> showCarreraFormDialog(BuildContext context) {
  return showDialog<bool>(
    context: context,
    barrierColor: Colors.black.withOpacity(0.7),
    builder: (_) => ChangeNotifierProvider.value(
      value: context.read<CircuitosProvider>(),
      child: const CarreraFormDialog(),
    ),
  );
}

Future<bool?> showEditCarreraDialog(
  BuildContext context, {
  required Carrera carrera,
}) {
  return showDialog<bool>(
    context: context,
    barrierColor: Colors.black.withOpacity(0.7),
    builder: (_) => ChangeNotifierProvider.value(
      value: context.read<CircuitosProvider>(),
      child: CarreraFormDialog(carrera: carrera),
    ),
  );
}



const _tipos = ['INDIVIDUAL', 'CLASIFICACION', 'FINAL'];


String _tipoLabel(String t) {
  switch (t) {
    case 'FINAL':
      return '🏆 Final';
    case 'CLASIFICACION':
      return '📋 Clasificación';
    case 'INDIVIDUAL':
      return '👤 Individual';
    default:
      return t;
  }
}

Color _tipoColor(String t) {
  switch (t) {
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



class CarreraFormDialog extends StatefulWidget {
  final Carrera? carrera;
  const CarreraFormDialog({super.key, this.carrera});
  bool get isEditing => carrera != null;

  @override
  State<CarreraFormDialog> createState() => _CarreraFormDialogState();
}

class _CarreraFormDialogState extends State<CarreraFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nombreCtrl;
  late final TextEditingController _vueltasCtrl;

  String _tipo = 'FINAL';
  String _estado = 'PENDIENTE';
  bool _vueltasInfinitas = false;
  DateTime _fecha = DateTime.now().add(const Duration(days: 7));
  TimeOfDay _hora = const TimeOfDay(hour: 10, minute: 0);
  Circuito? _selectedCircuito;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final c = widget.carrera;
    _nombreCtrl = TextEditingController(text: c?.nombre ?? '');
    _vueltasCtrl = TextEditingController(
      text: c != null ? '${c.numVueltas}' : '',
    );
    _tipo = c?.tipo ?? 'FINAL';
    _estado = c?.estado ?? 'PENDIENTE';
    if (c != null) {
      _fecha = c.fecha;
      _hora = TimeOfDay(hour: c.fecha.hour, minute: c.fecha.minute);
    }

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final provider = context.read<CircuitosProvider>();
      if (provider.items.isEmpty) await provider.loadCircuitos();
      if (widget.carrera != null && mounted) {
        final match = provider.items
            .where((ci) => ci.id == widget.carrera!.circuito?.id)
            .firstOrNull;
        if (mounted) setState(() => _selectedCircuito = match);
      }
    });
  }

  @override
  void dispose() {
    _nombreCtrl.dispose();
    _vueltasCtrl.dispose();
    super.dispose();
  }

  
  Future<void> _pickFecha() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _fecha,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      builder: (ctx, child) => Theme(
        data: ThemeData.dark().copyWith(
          colorScheme: const ColorScheme.dark(
            primary: RCColors.red,
            surface: RCColors.card,
          ),
        ),
        child: child!,
      ),
    );
    if(picked!.isBefore(DateTime.now())) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: RCColors.red,
          content: Text(
            'La fecha tiene que ser posterior a hoy',
          ),
        ),
      );
      return;
    }
    setState(() => _fecha = picked);
  }

  Future<void> _pickHora() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _hora,
      builder: (ctx, child) => Theme(
        data: ThemeData.dark().copyWith(
          colorScheme: const ColorScheme.dark(
            primary: RCColors.red,
            surface: RCColors.card,
          ),
        ),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _hora = picked);
  }

  DateTime get _fechaCompleta =>
      DateTime(_fecha.year, _fecha.month, _fecha.day, _hora.hour, _hora.minute);

  String get _fechaLabel {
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
    final h = _hora.hour.toString().padLeft(2, '0');
    final m = _hora.minute.toString().padLeft(2, '0');
    return '${_fecha.day} ${meses[_fecha.month]} ${_fecha.year} · $h:$m';
  }

  
  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedCircuito == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Selecciona un circuito'),
          backgroundColor: RCColors.red,
        ),
      );
      return;
    }

    
    if (!_vueltasInfinitas && (_vueltasCtrl.text.isEmpty || int.tryParse(_vueltasCtrl.text) == null)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Especifica el número de vueltas'),
          backgroundColor: RCColors.red,
        ),
      );
      return;
    }

    setState(() => _saving = true);
    try {
      final idClubStr = await StorageService.read('idClub');
      final clubId = int.tryParse(idClubStr ?? '') ?? 0;
      
      
      final numVueltas = _vueltasInfinitas ? -8 : int.parse(_vueltasCtrl.text);

      if (widget.isEditing) {
        await CarrerasService.updateCarrera(
          carrera: Carrera(
            id: widget.carrera!.id,
            clubId: clubId,
            nombre: _nombreCtrl.text.trim(),
            fecha: _fechaCompleta,
            tipo: _tipo,
            estado: _estado,
            numVueltas: numVueltas,
            circuito: _selectedCircuito,
          )
        );
      } else {
        await CarrerasService.createCarrera(
          carrera: Carrera(
            id: 0,
            clubId: clubId,
            nombre: _nombreCtrl.text.trim(),
            fecha: _fechaCompleta,
            tipo: _tipo,
            estado: _estado,
            numVueltas: numVueltas,
            circuito: _selectedCircuito,
          ),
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
          inputFormatters: inputFormatters,
          style: const TextStyle(color: RCColors.textPrimary, fontSize: 14),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(
              color: RCColors.textSecondary,
              fontSize: 14,
            ),
            filled: true,
            fillColor: RCColors.card,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 13,
            ),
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

  
  Widget _buildOptionSelector({
    required String label,
    required List<String> options,
    required String selected,
    required Color Function(String) colorFn,
    required String Function(String) labelFn,
    required ValueChanged<String> onChanged,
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
        const SizedBox(height: 8),
        Row(
          children: options.map((opt) {
            final isSelected = selected == opt;
            final color = colorFn(opt);
            return Expanded(
              child: GestureDetector(
                onTap: () => onChanged(opt),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  margin: EdgeInsets.only(right: opt != options.last ? 8 : 0),
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  decoration: BoxDecoration(
                    color: isSelected ? color.withOpacity(0.13) : RCColors.card,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: isSelected ? color : RCColors.cardBorder,
                      width: isSelected ? 1.5 : 1,
                    ),
                  ),
                  child: Text(
                    labelFn(opt),
                    style: TextStyle(
                      color: isSelected ? color : RCColors.textSecondary,
                      fontSize: 12,
                      fontWeight: isSelected
                          ? FontWeight.w700
                          : FontWeight.w500,
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  
  Widget _buildCircuitoSelector(List<Circuito> circuitos) {
    final filteredCircuitos = _tipo == 'INDIVIDUAL'
        ? circuitos.where((c) => c.carriles == 1).toList()
        : circuitos.where((c) => c.carriles >= 2).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'CIRCUITO',
          style: TextStyle(
            color: RCColors.textSecondary,
            fontSize: 11,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.6,
          ),
        ),
        const SizedBox(height: 8),
        circuitos.isEmpty
            ? Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: RCColors.card,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: RCColors.cardBorder),
                ),
                child: const Row(
                  children: [
                    SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        color: RCColors.red,
                        strokeWidth: 2,
                      ),
                    ),
                    SizedBox(width: 10),
                    Text(
                      'Cargando circuitos...',
                      style: TextStyle(
                        color: RCColors.textSecondary,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              )
            : filteredCircuitos.isEmpty
                ? Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: RCColors.card,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: RCColors.cardBorder),
                    ),
                    child: Text(
                      _tipo == 'INDIVIDUAL'
                          ? 'No hay circuitos de 1 carril disponibles.'
                          : 'No hay circuitos de 2 o más carriles disponibles.',
                      style: const TextStyle(
                        color: RCColors.textSecondary,
                        fontSize: 13,
                      ),
                    ),
                  )
                : Container(
                    decoration: BoxDecoration(
                      color: RCColors.card,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: _selectedCircuito != null
                            ? RCColors.red
                            : RCColors.cardBorder,
                      ),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<Circuito>(
                        value: filteredCircuitos
                            .where((ci) => ci.id == _selectedCircuito?.id)
                            .firstOrNull,
                        hint: const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 14),
                          child: Text(
                            'Selecciona un circuito',
                            style: TextStyle(
                              color: RCColors.textSecondary,
                              fontSize: 14,
                            ),
                          ),
                        ),
                        isExpanded: true,
                        dropdownColor: RCColors.card,
                        borderRadius: BorderRadius.circular(10),
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        icon: const Icon(
                          Icons.keyboard_arrow_down_rounded,
                          color: RCColors.textSecondary,
                        ),
                        items: filteredCircuitos.map((c) {
                          return DropdownMenuItem<Circuito>(
                            value: c,
                            child: Row(
                              children: [
                                Container(
                                  width: 28,
                                  height: 28,
                                  decoration: BoxDecoration(
                                    color: RCColors.red,
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: const Icon(
                                    Icons.map_rounded,
                                    color: Colors.white,
                                    size: 14,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        c.nombre,
                                        style: const TextStyle(
                                          color: RCColors.textPrimary,
                                          fontSize: 13,
                                          fontWeight: FontWeight.w600,
                                        ),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      Text(
                                        '${c.longitudFormateada} · ${c.carrilesFormateado}',
                                        style: const TextStyle(
                                          color: RCColors.textSecondary,
                                          fontSize: 11,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                        onChanged: (c) => setState(() => _selectedCircuito = c),
                      ),
                    ),
                  ),
        
        if (_selectedCircuito != null) ...[
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: RCColors.red.withOpacity(0.07),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: RCColors.red.withOpacity(0.2)),
            ),
            child: Row(
              children: [
                const Icon(Icons.map_rounded, color: RCColors.red, size: 14),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    _selectedCircuito!.descripcion.isNotEmpty
                        ? _selectedCircuito!.descripcion
                        : _selectedCircuito!.nombre,
                    style: const TextStyle(
                      color: RCColors.textSecondary,
                      fontSize: 12,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }


  
  Widget _buildFechaSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'FECHA Y HORA',
          style: TextStyle(
            color: RCColors.textSecondary,
            fontSize: 11,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.6,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            
            Expanded(
              child: GestureDetector(
                onTap: _pickFecha,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 13,
                  ),
                  decoration: BoxDecoration(
                    color: RCColors.card,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: RCColors.cardBorder),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.calendar_today_rounded,
                        color: RCColors.textSecondary,
                        size: 16,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        _fechaLabel.split('·').first.trim(),
                        style: const TextStyle(
                          color: RCColors.textPrimary,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            
            GestureDetector(
              onTap: _pickHora,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 13,
                ),
                decoration: BoxDecoration(
                  color: RCColors.card,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: RCColors.cardBorder),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.access_time_rounded,
                      color: RCColors.textSecondary,
                      size: 16,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${_hora.hour.toString().padLeft(2, '0')}:${_hora.minute.toString().padLeft(2, '0')}',
                      style: const TextStyle(
                        color: RCColors.textPrimary,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final circuitos = context.watch<CircuitosProvider>().items;

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 32),
      child: Container(
        width: 520,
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
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 14,
                ),
                decoration: const BoxDecoration(
                  color: RCColors.card,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
                  border: Border(
                    bottom: BorderSide(color: RCColors.cardBorder),
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        color: RCColors.red,
                        borderRadius: BorderRadius.circular(9),
                      ),
                      child: Icon(
                        widget.isEditing
                            ? Icons.edit_rounded
                            : Icons.flag_rounded,
                        color: Colors.white,
                        size: 18,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.isEditing
                                ? 'Editar Carrera'
                                : 'Añadir Carrera',
                            style: const TextStyle(
                              color: RCColors.textPrimary,
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Text(
                            widget.isEditing
                                ? 'Modifica los datos de la carrera'
                                : 'Rellena los datos de la nueva carrera',
                            style: const TextStyle(
                              color: RCColors.textSecondary,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                          color: RCColors.card,
                          borderRadius: BorderRadius.circular(7),
                          border: Border.all(color: RCColors.cardBorder),
                        ),
                        child: const Icon(
                          Icons.close_rounded,
                          color: RCColors.textSecondary,
                          size: 15,
                        ),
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
                        label: 'Nombre de la carrera',
                        controller: _nombreCtrl,
                        hint: 'Ej: Gran Premio de Monza 2025',
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'El nombre es obligatorio'
                            : null,
                      ),
                      const SizedBox(height: 16),

                      
                      _buildOptionSelector(
                        label: 'Tipo',
                        options: _tipos,
                        selected: _tipo,
                        colorFn: _tipoColor,
                        labelFn: _tipoLabel,
                        onChanged: (v) => setState(() {
                          _tipo = v;
                          if (v != 'INDIVIDUAL') _vueltasInfinitas = false;
                          if (_selectedCircuito != null) {
                            final isValid = v == 'INDIVIDUAL'
                                ? _selectedCircuito!.carriles == 1
                                : _selectedCircuito!.carriles >= 2;
                            if (!isValid) _selectedCircuito = null;
                          }
                        }),
                      ),
                      const SizedBox(height: 16),

                      
                      if (!_vueltasInfinitas) ...[
                        _buildField(
                          label: 'Nº Vueltas',
                          controller: _vueltasCtrl,
                          hint: 'Ej: 53',
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                          ],
                          validator: (v) {
                            if (v == null || v.isEmpty) {
                              return 'Obligatorio';
                            }
                            if (int.tryParse(v) == null) {
                              return 'Inválido';
                            }
                            return null;
                          },
                        ),
                      ] else ...[
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 13,
                          ),
                          decoration: BoxDecoration(
                            color: RCColors.card,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: RCColors.cardBorder),
                          ),
                          child: const Row(
                            children: [
                              Icon(
                                Icons.auto_awesome_rounded,
                                color: RCColors.gold,
                                size: 18,
                              ),
                              SizedBox(width: 8),
                              Text(
                                'Infinitas',
                                style: TextStyle(
                                  color: RCColors.gold,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],

                      
                      if (_tipo == 'INDIVIDUAL') ...[
                        const SizedBox(height: 12),
                        GestureDetector(
                          onTap: () => setState(() {
                            _vueltasInfinitas = !_vueltasInfinitas;
                            if (!_vueltasInfinitas) {
                              _vueltasCtrl.clear();
                            }
                          }),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: _vueltasInfinitas
                                  ? RCColors.gold.withOpacity(0.1)
                                  : RCColors.card,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: _vueltasInfinitas
                                    ? RCColors.gold
                                    : RCColors.cardBorder,
                                width: _vueltasInfinitas ? 1.5 : 1,
                              ),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 18,
                                  height: 18,
                                  decoration: BoxDecoration(
                                    color: _vueltasInfinitas
                                        ? RCColors.gold
                                        : Colors.transparent,
                                    border: Border.all(
                                      color: _vueltasInfinitas
                                          ? RCColors.gold
                                          : RCColors.cardBorder,
                                      width: 2,
                                    ),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: _vueltasInfinitas
                                      ? const Icon(
                                          Icons.check_rounded,
                                          color: Colors.white,
                                          size: 12,
                                        )
                                      : null,
                                ),
                                const SizedBox(width: 10),
                                const Text(
                                  'Vueltas infinitas',
                                  style: TextStyle(
                                    color: RCColors.textPrimary,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                      const SizedBox(height: 16),
                      const SizedBox(height: 16),

                      
                      _buildFechaSelector(),
                      const SizedBox(height: 16),

                      
                      _buildCircuitoSelector(circuitos),
                    ],
                  ),
                ),
              ),

              
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 12,
                ),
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
                            BoxShadow(color: RCColors.redGlow, blurRadius: 10),
                          ],
                        ),
                        child: Center(
                          child: _saving
                              ? const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2,
                                  ),
                                )
                              : Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      widget.isEditing
                                          ? Icons.save_rounded
                                          : Icons.check_rounded,
                                      color: Colors.white,
                                      size: 15,
                                    ),
                                    const SizedBox(width: 5),
                                    Text(
                                      widget.isEditing
                                          ? 'Guardar Cambios'
                                          : 'Añadir Carrera',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 13,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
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
      ),
    );
  }
}
