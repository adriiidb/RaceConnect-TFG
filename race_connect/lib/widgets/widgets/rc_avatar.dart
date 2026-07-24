import 'package:flutter/material.dart';












class RCAvatar extends StatelessWidget {
  final String initials;
  final Color? color;
  final double size;

  const RCAvatar({
    super.key,
    required this.initials,
    this.color,
    this.size = 34,
  });

  
  factory RCAvatar.fromName(String name, {double size = 34, Color? color}) {
    final parts = name.trim().split(' ');
    final initials = parts.length >= 2
        ? '${parts[0][0]}${parts[1][0]}'.toUpperCase()
        : parts[0].substring(0, parts[0].length.clamp(0, 2)).toUpperCase();
    return RCAvatar(initials: initials, size: size, color: color);
  }

  Color get _resolvedColor {
    if (color != null) return color!;
    
    const palette = [
      Color(0xFF8B1A1A),
      Color(0xFF1A3A8B),
      Color(0xFF1A6B3A),
      Color(0xFF6B4A1A),
      Color(0xFF4A1A6B),
      Color(0xFF1A5C6B),
      Color(0xFF6B1A4A),
    ];
    return palette[initials.hashCode.abs() % palette.length];
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [_resolvedColor, _resolvedColor.withOpacity(0.7)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(size * 0.24),
        boxShadow: [
          BoxShadow(color: _resolvedColor.withOpacity(0.35), blurRadius: 6),
        ],
      ),
      child: Center(
        child: Text(
          initials,
          style: TextStyle(
            color: Colors.white,
            fontSize: size * 0.35,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.4,
          ),
        ),
      ),
    );
  }
}
