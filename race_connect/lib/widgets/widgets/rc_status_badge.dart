import 'package:flutter/material.dart';
import '../core/colors.dart';

enum RCStatus { active, inactive, pending }










class RCStatusBadge extends StatelessWidget {
  final RCStatus status;

  const RCStatusBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final config = _config[status]!;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: config.bg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: config.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              color: config.dot,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 5),
          Text(
            config.label,
            style: TextStyle(
              color: config.text,
              fontSize: 12,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.3,
            ),
          ),
        ],
      ),
    );
  }

  static const _config = {
    RCStatus.active: _BadgeConfig(
      label: 'Activo',
      bg: Color(0x1A22C55E),
      border: Color(0x4022C55E),
      dot: RCColors.green,
      text: RCColors.green,
    ),
    RCStatus.inactive: _BadgeConfig(
      label: 'Inactivo',
      bg: Color(0x1AD62828),
      border: Color(0x40D62828),
      dot: RCColors.red,
      text: RCColors.red,
    ),
    RCStatus.pending: _BadgeConfig(
      label: 'Pendiente',
      bg: Color(0x1AFFB800),
      border: Color(0x40FFB800),
      dot: RCColors.gold,
      text: RCColors.gold,
    ),
  };
}

class _BadgeConfig {
  final String label;
  final Color bg;
  final Color border;
  final Color dot;
  final Color text;

  const _BadgeConfig({
    required this.label,
    required this.bg,
    required this.border,
    required this.dot,
    required this.text,
  });
}
