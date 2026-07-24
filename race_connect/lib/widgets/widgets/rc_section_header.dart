import 'package:flutter/material.dart';
import '../core/colors.dart';











class RCSectionHeader extends StatelessWidget {
  final String title;
  final String subtitle;

  const RCSectionHeader({
    super.key,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        
        Container(
          width: 4,
          height: 38,
          decoration: BoxDecoration(
            color: RCColors.red,
            borderRadius: BorderRadius.circular(2),
            boxShadow: const [
              BoxShadow(
                color: RCColors.redGlow,
                blurRadius: 8,
                spreadRadius: 1,
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                color: RCColors.textPrimary,
                fontSize: 26,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.2,
              ),
            ),
            Text(
              subtitle,
              style: const TextStyle(
                color: RCColors.textSecondary,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
