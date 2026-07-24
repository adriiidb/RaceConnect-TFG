import 'package:flutter/material.dart';
import '../core/colors.dart';










class RCTableFooter extends StatelessWidget {
  final int total;

  
  final String itemLabel;

  const RCTableFooter({
    super.key,
    required this.total,
    required this.itemLabel,
  });

  @override
  Widget build(BuildContext context) {
    final label = total == 1
        ? 'Mostrando 1 $itemLabel'
        : 'Mostrando $total ${itemLabel}s';

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(color: RCColors.textSecondary, fontSize: 13),
        ),
        Row(
          children: [
            _PageBtn(icon: Icons.chevron_left_rounded, onTap: () {}),
            const SizedBox(width: 4),
            Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                color: RCColors.red,
                borderRadius: BorderRadius.circular(7),
              ),
              child: const Center(
                child: Text(
                  '1',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 4),
            _PageBtn(icon: Icons.chevron_right_rounded, onTap: () {}),
          ],
        ),
      ],
    );
  }
}

class _PageBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _PageBtn({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 30,
        height: 30,
        decoration: BoxDecoration(
          color: RCColors.card,
          borderRadius: BorderRadius.circular(7),
          border: Border.all(color: RCColors.cardBorder),
        ),
        child: Icon(icon, color: RCColors.textSecondary, size: 18),
      ),
    );
  }
}
