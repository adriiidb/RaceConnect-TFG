import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:race_connect/models/coche.dart';
import 'package:race_connect/services/storage_service.dart';
import 'package:race_connect/services/coches_service.dart';
import 'package:race_connect/widgets/core/colors.dart';


const _carIconAssets = [
  'assets/car_icons/coche_1.png',
  'assets/car_icons/coche_2.png',
  'assets/car_icons/coche_3.png',
  'assets/car_icons/coche_4.png',
  'assets/car_icons/coche_5.png',
  'assets/car_icons/coche_6.png',
  'assets/car_icons/coche_7.png',
  'assets/car_icons/coche_8.png',
  'assets/car_icons/coche_9.png'
];

Future<bool?> showCocheFormDialog(BuildContext context) {
  return showDialog<bool>(
    context: context,
    barrierColor: Colors.black.withOpacity(0.7),
    builder: (_) => const CocheFormDialog(),
  );
}

Future<bool?> showEditCocheDialog(BuildContext context,
    {required Coche coche}) {
  return showDialog<bool>(
    context: context,
    barrierColor: Colors.black.withOpacity(0.7),
    builder: (_) => CocheFormDialog(coche: coche),
  );
}

class CocheFormDialog extends StatefulWidget {
  final Coche? coche;
  const CocheFormDialog({super.key, this.coche});
  bool get isEditing => coche != null;

  @override
  State<CocheFormDialog> createState() => _CocheFormDialogState();
}

class _CocheFormDialogState extends State<CocheFormDialog> {
  final _formKey = GlobalKey<FormState>();

  
  late final TextEditingController _marcaCtrl;
  late final TextEditingController _modeloCtrl;
  late final TextEditingController _numeroCtrl;
  late final TextEditingController _colorCtrl;

  
  late final TextEditingController _pesoCtrl;
  late final TextEditingController _potenciaCtrl;
  late final TextEditingController _neumaticosCtrl;
  late final TextEditingController _motorCtrl;

  String? _selectedIconAsset; 
  bool _showAdvanced = false;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final c = widget.coche;
    _marcaCtrl      = TextEditingController(text: c?.marca ?? '');
    _modeloCtrl     = TextEditingController(text: c?.modelo ?? '');
    _numeroCtrl     = TextEditingController(text: c != null ? '${c.numero}' : '');
    _colorCtrl      = TextEditingController(text: c?.color ?? '');
    _pesoCtrl       = TextEditingController(text: c?.caracteristicas['peso'] ?? '');
    _potenciaCtrl   = TextEditingController(text: c?.caracteristicas['potencia'] ?? '');
    _neumaticosCtrl = TextEditingController(text: c?.caracteristicas['neumaticos'] ?? '');
    _motorCtrl      = TextEditingController(
        text: c?.caracteristicas['tipo_motor'] ?? c?.caracteristicas['motor'] ?? '');
    _showAdvanced    = c?.tieneCaracteristicas ?? false;

    
    if (c?.iconoUrl != null && c!.iconoUrl.isNotEmpty) {
      _selectedIconAsset = c.iconoUrl;
    }
  }

  @override
  void dispose() {
    _marcaCtrl.dispose(); _modeloCtrl.dispose();
    _numeroCtrl.dispose(); _colorCtrl.dispose();
    _pesoCtrl.dispose(); _potenciaCtrl.dispose();
    _neumaticosCtrl.dispose(); _motorCtrl.dispose();
    super.dispose();
  }

  
Future<void> _openIconPicker() async {
  final picked = await showDialog<String>(
    context: context,
    barrierColor: Colors.black.withOpacity(0.6),
    builder: (_) => _CarIconPickerDialog(
      currentAsset: _selectedIconAsset,
    ),
  );

  print('PICKED: $picked');

  if (picked != null) {
    setState(() {
      _selectedIconAsset = picked;
    });
  }
}

  
  Map<String, String> get _caracteristicasMap {
    final map = <String, String>{};
    if (_pesoCtrl.text.trim().isNotEmpty)       map['peso']       = _pesoCtrl.text.trim();
    if (_potenciaCtrl.text.trim().isNotEmpty)   map['potencia']   = _potenciaCtrl.text.trim();
    if (_neumaticosCtrl.text.trim().isNotEmpty) map['neumaticos'] = _neumaticosCtrl.text.trim();
    if (_motorCtrl.text.trim().isNotEmpty)      map['tipo_motor'] = _motorCtrl.text.trim();
    return map;
  }

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      final coche = Coche(
        id:              widget.coche?.id ?? 0,
        clubId:          widget.coche?.clubId ?? 0,
        iconoUrl:        _selectedIconAsset ?? '', 
        marca:           _marcaCtrl.text.trim(),
        modelo:          _modeloCtrl.text.trim(),
        numero:          int.tryParse(_numeroCtrl.text) ?? 0,
        color:           _colorCtrl.text.trim(),
        caracteristicas: _showAdvanced ? _caracteristicasMap : {},
      );

      if (widget.isEditing) {
        print(coche.modelo + coche.marca + coche.iconoUrl);
        await CochesService.updateCoche(coche: coche);
      } else {
        int idClub = 0;
        String? idClubStorage = await StorageService.read('idClub');
        idClubStorage != null ? idClub = int.parse(idClubStorage) : '';
        await CochesService.createCoche(
          coche: Coche(
            id: 0,
            clubId: idClub,
            iconoUrl: _selectedIconAsset ?? '',
            marca: _marcaCtrl.text.trim(),
            modelo: _modeloCtrl.text.trim(),
            numero: int.tryParse(_numeroCtrl.text) ?? 0,
            color: _colorCtrl.text.trim(),
            caracteristicas: _showAdvanced ? _caracteristicasMap : {},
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
        Text(label.toUpperCase(),
            style: const TextStyle(color: RCColors.textSecondary, fontSize: 11,
                fontWeight: FontWeight.w700, letterSpacing: 0.6)),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          validator: validator,
          keyboardType: keyboardType,
          inputFormatters: inputFormatters,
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

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 32),
      child: Container(
        width: 500,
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
                child: Row(children: [
                  Container(
                    width: 34, height: 34,
                    decoration: BoxDecoration(color: RCColors.red,
                        borderRadius: BorderRadius.circular(9)),
                    child: Icon(
                        widget.isEditing ? Icons.edit_rounded : Icons.directions_car_rounded,
                        color: Colors.white, size: 19),
                  ),
                  const SizedBox(width: 10),
                  Expanded(child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(widget.isEditing ? 'Editar Coche' : 'Añadir Coche',
                          style: const TextStyle(color: RCColors.textPrimary,
                              fontSize: 16, fontWeight: FontWeight.w800)),
                      Text(widget.isEditing
                          ? 'Modifica los datos del coche'
                          : 'Rellena los datos del nuevo coche',
                          style: const TextStyle(color: RCColors.textSecondary, fontSize: 11)),
                    ],
                  )),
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
                            onTap: _openIconPicker,
                            child: Stack(children: [
                              Container(
                                width: 68, height: 68,
                                decoration: BoxDecoration(
                                  color: RCColors.card,
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                    color: _selectedIconAsset != null
                                        ? RCColors.red
                                        : RCColors.cardBorder,
                                    width: _selectedIconAsset != null ? 2 : 1,
                                  ),
                                ),
                                child: _selectedIconAsset != null
                                    ? ClipRRect(
                                        borderRadius: BorderRadius.circular(12),
                                        child: Image.asset('assets/car_icons/${_selectedIconAsset}.png',
                                            fit: BoxFit.contain),
                                      )
                                    : const Icon(Icons.directions_car_outlined,
                                        color: RCColors.textSecondary, size: 32),
                              ),
                              Positioned(
                                bottom: 0, right: 0,
                                child: Container(
                                  width: 20, height: 20,
                                  decoration: const BoxDecoration(
                                      color: RCColors.red, shape: BoxShape.circle),
                                  child: const Icon(Icons.edit_rounded,
                                      color: Colors.white, size: 11),
                                ),
                              ),
                            ]),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('ICONO DEL COCHE',
                                    style: TextStyle(color: RCColors.textSecondary,
                                        fontSize: 11, fontWeight: FontWeight.w700,
                                        letterSpacing: 0.6)),
                                const SizedBox(height: 4),
                                Text(
                                  _selectedIconAsset != null
                                      ? 'Icono seleccionado ✓'
                                      : 'Sin icono asignado',
                                  style: TextStyle(
                                    color: _selectedIconAsset != null
                                        ? RCColors.green
                                        : RCColors.textSecondary,
                                    fontSize: 12,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                GestureDetector(
                                  onTap: _openIconPicker,
                                  child: const Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(Icons.image_rounded,
                                          color: RCColors.red, size: 13),
                                      SizedBox(width: 4),
                                      Text('Cambiar icono',
                                          style: TextStyle(color: RCColors.red,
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
                      const SizedBox(height: 18),

                      
                      Row(children: [
                        Expanded(child: _buildField(
                          label: 'Marca', controller: _marcaCtrl, hint: 'Ej: Ferrari',
                          validator: (v) => (v == null || v.trim().isEmpty) ? 'Obligatorio' : null,
                        )),
                        const SizedBox(width: 12),
                        Expanded(child: _buildField(
                          label: 'Modelo', controller: _modeloCtrl, hint: 'Ej: SF-23',
                          validator: (v) => (v == null || v.trim().isEmpty) ? 'Obligatorio' : null,
                        )),
                      ]),
                      const SizedBox(height: 12),
                      Row(children: [
                        Expanded(child: _buildField(
                          label: 'Número', controller: _numeroCtrl, hint: 'Ej: 16',
                          keyboardType: TextInputType.number,
                          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                          validator: (v) => (v == null || v.isEmpty) ? 'Obligatorio' : null,
                        )),
                        const SizedBox(width: 12),
                        Expanded(child: _buildField(
                          label: 'Color', controller: _colorCtrl, hint: 'Ej: Rojo',
                          validator: (v) => (v == null || v.trim().isEmpty) ? 'Obligatorio' : null,
                        )),
                      ]),
                      const SizedBox(height: 16),

                      
                      GestureDetector(
                        onTap: () => setState(() => _showAdvanced = !_showAdvanced),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                          decoration: BoxDecoration(
                            color: RCColors.card,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: _showAdvanced
                                  ? const Color(0xFFA855F7).withOpacity(0.4)
                                  : RCColors.cardBorder,
                            ),
                          ),
                          child: Row(children: [
                            Container(
                              width: 32, height: 32,
                              decoration: BoxDecoration(
                                color: const Color(0xFFA855F7).withOpacity(0.13),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Icon(Icons.tune_rounded,
                                  color: Color(0xFFA855F7), size: 17),
                            ),
                            const SizedBox(width: 10),
                            const Expanded(child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Características técnicas',
                                    style: TextStyle(color: RCColors.textPrimary,
                                        fontSize: 13, fontWeight: FontWeight.w600)),
                                Text('Peso, potencia, neumáticos y motor',
                                    style: TextStyle(
                                        color: RCColors.textSecondary, fontSize: 11)),
                              ],
                            )),
                            Switch(
                              value: _showAdvanced,
                              onChanged: (v) => setState(() => _showAdvanced = v),
                              activeColor: const Color(0xFFA855F7),
                              activeTrackColor: const Color(0xFFA855F7).withOpacity(0.3),
                              inactiveThumbColor: RCColors.textSecondary,
                              inactiveTrackColor: RCColors.cardBorder,
                            ),
                          ]),
                        ),
                      ),

                      
                      AnimatedCrossFade(
                        duration: const Duration(milliseconds: 220),
                        crossFadeState: _showAdvanced
                            ? CrossFadeState.showSecond
                            : CrossFadeState.showFirst,
                        firstChild: const SizedBox.shrink(),
                        secondChild: Padding(
                          padding: const EdgeInsets.only(top: 16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(children: [
                                const Icon(Icons.tune_rounded,
                                    color: Color(0xFFA855F7), size: 14),
                                const SizedBox(width: 6),
                                const Text('CARACTERÍSTICAS TÉCNICAS',
                                    style: TextStyle(color: Color(0xFFA855F7),
                                        fontSize: 11, fontWeight: FontWeight.w700,
                                        letterSpacing: 0.7)),
                              ]),
                              const SizedBox(height: 12),
                              Row(children: [
                                Expanded(child: _buildField(
                                  label: 'Peso (kg)', controller: _pesoCtrl, hint: 'Ej: 798',
                                  keyboardType: TextInputType.number,
                                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                                )),
                                const SizedBox(width: 12),
                                Expanded(child: _buildField(
                                  label: 'Potencia (cv)', controller: _potenciaCtrl, hint: 'Ej: 1000',
                                  keyboardType: TextInputType.number,
                                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                                )),
                              ]),
                              const SizedBox(height: 12),
                              Row(children: [
                                Expanded(child: _buildField(
                                  label: 'Neumáticos', controller: _neumaticosCtrl, hint: 'Ej: Pirelli',
                                )),
                                const SizedBox(width: 12),
                                Expanded(child: _buildField(
                                  label: 'Tipo de motor', controller: _motorCtrl, hint: 'Ej: V6 Híbrido',
                                )),
                              ]),
                            ],
                          ),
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
                          boxShadow: const [BoxShadow(color: RCColors.redGlow, blurRadius: 10)],
                        ),
                        child: Center(
                          child: _saving
                              ? const SizedBox(width: 16, height: 16,
                                  child: CircularProgressIndicator(
                                      color: Colors.white, strokeWidth: 2))
                              : Row(mainAxisSize: MainAxisSize.min, children: [
                                  Icon(widget.isEditing ? Icons.save_rounded : Icons.check_rounded,
                                      color: Colors.white, size: 15),
                                  const SizedBox(width: 5),
                                  Text(widget.isEditing ? 'Guardar Cambios' : 'Añadir Coche',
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



class _CarIconPickerDialog extends StatefulWidget {
  final String? currentAsset;
  const _CarIconPickerDialog({this.currentAsset});

  @override
  State<_CarIconPickerDialog> createState() => _CarIconPickerDialogState();
}

class _CarIconPickerDialogState extends State<_CarIconPickerDialog> {
  String? _tempAsset;

  @override
  void initState() {
    super.initState();
    _tempAsset = widget.currentAsset;
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 60),
      child: Container(
        width: 400,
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
                const Expanded(child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Elige el icono del coche',
                        style: TextStyle(color: RCColors.textPrimary,
                            fontSize: 16, fontWeight: FontWeight.w800)),
                    Text('Toca uno para seleccionarlo',
                        style: TextStyle(color: RCColors.textSecondary, fontSize: 11)),
                  ],
                )),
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
              ]),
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
                  childAspectRatio: 1,
                ),
                itemCount: _carIconAssets.length,
                itemBuilder: (_, i) {
                final asset = _carIconAssets[i];
                final assetName = asset.split('/')[2].split('.')[0];

                final isSelected = _tempAsset == assetName;
                  return GestureDetector(
                    onTap: () => setState(() => _tempAsset = assetName),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? RCColors.red.withOpacity(0.12)
                            : RCColors.card,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isSelected ? RCColors.red : RCColors.cardBorder,
                          width: isSelected ? 2 : 1,
                        ),
                        boxShadow: isSelected
                            ? [const BoxShadow(
                                color: RCColors.redGlow,
                                blurRadius: 8, spreadRadius: 1)]
                            : null,
                      ),
                      child: Image.asset(asset, fit: BoxFit.contain,
                          errorBuilder: (_, __, ___) => const Icon(
                              Icons.directions_car_outlined,
                              color: RCColors.textSecondary)),
                    ),
                  );
                },
              ),
            ),

            
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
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
                    onTap: () => Navigator.pop(context, _tempAsset),
                    child: Container(
                      height: 38,
                      padding: const EdgeInsets.symmetric(horizontal: 18),
                      decoration: BoxDecoration(
                        color: RCColors.red,
                        borderRadius: BorderRadius.circular(8),
                        boxShadow: const [BoxShadow(color: RCColors.redGlow, blurRadius: 10)],
                      ),
                      child: const Center(child: Text('Confirmar',
                          style: TextStyle(color: Colors.white,
                              fontSize: 13, fontWeight: FontWeight.w700))),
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