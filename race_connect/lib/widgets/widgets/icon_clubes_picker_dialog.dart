
import 'package:flutter/material.dart';
import 'package:race_connect/models/icons.dart';
import 'package:race_connect/widgets/core/colors.dart';









Future<String?> showIconClubesPicker(
  BuildContext context, {
  String? currentId,
}) {
  return showDialog<String>(
    context: context,
    barrierColor: Colors.black.withOpacity(0.6),
    builder: (_) => IconClubPickerDialog(currentId: currentId),
  );
}

class IconClubPickerDialog extends StatefulWidget {
  final String? currentId;
  const IconClubPickerDialog({super.key, this.currentId});

  @override
  State<IconClubPickerDialog> createState() => _IconClubPickerDialogState();
}

class _IconClubPickerDialogState extends State<IconClubPickerDialog> {
  String? _tempId;

  @override
  void initState() {
    super.initState();
    _tempId = widget.currentId;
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
              child: Row(
                children: [
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Elige tu icono',
                            style: TextStyle(
                                color: RCColors.textPrimary,
                                fontSize: 16,
                                fontWeight: FontWeight.w800)),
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
                  mainAxisSpacing: 14,
                  crossAxisSpacing: 14,
                  childAspectRatio: 0.85,
                ),
                itemCount: kAvailableIconClubes.length,
                itemBuilder: (_, i) {
                  final av = kAvailableIconClubes[i];
                  final isSelected = _tempId == av.asset;
                  return GestureDetector(
                    onTap: () => setState(() => _tempId = av.asset),
                    child: Column(
                      children: [
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 150),
                          width: 60, height: 60,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: isSelected
                                  ? RCColors.red
                                  : RCColors.cardBorder,
                              width: isSelected ? 3 : 1.5,
                            ),
                            boxShadow: isSelected
                                ? const [BoxShadow(
                                    color: RCColors.redGlow,
                                    blurRadius: 10,
                                    spreadRadius: 1,
                                  )]
                                : null,
                          ),
                          child: ClipOval(
                            child: Image.asset(av.asset, fit: BoxFit.cover),
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          av.id.replaceAll('_', ' '),
                          style: TextStyle(
                            color: isSelected
                                ? RCColors.red
                                : RCColors.textSecondary,
                            fontSize: 10,
                            fontWeight: isSelected
                                ? FontWeight.w700
                                : FontWeight.w400,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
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
                    onTap: () { 
                      Navigator.pop(context, _tempId);
                      
                    
                    },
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
                      child: const Center(
                        child: Text('Confirmar',
                            style: TextStyle(
                                color: Colors.white,
                                fontSize: 13,
                                fontWeight: FontWeight.w700)),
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
}