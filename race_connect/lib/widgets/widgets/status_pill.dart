

import 'package:flutter/material.dart';








class StatusPill extends StatefulWidget {
  final Color color;
  final String text;

  
  final bool animated;

  const StatusPill({
    super.key,
    required this.color,
    required this.text,
    required this.animated,
  });

  @override
  State<StatusPill> createState() => _StatusPillState();
}

class _StatusPillState extends State<StatusPill>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _blink;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _blink = Tween<double>(begin: 0.3, end: 1.0).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut),
    );
    _syncAnimation();
  }

  
  @override
  void didUpdateWidget(StatusPill old) {
    super.didUpdateWidget(old);
    if (old.animated != widget.animated) {
      _syncAnimation();
    }
  }

  void _syncAnimation() {
    if (widget.animated) {
      _ctrl.repeat(reverse: true);
    } else {
      _ctrl.stop();
      
      _ctrl.value = 1.0;
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: widget.color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: widget.color.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          
          AnimatedBuilder(
            animation: _blink,
            builder: (_, __) => Opacity(
              opacity: widget.animated ? _blink.value : 1.0,
              child: Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: widget.color,
                ),
              ),
            ),
          ),
          const SizedBox(width: 5),
          Text(
            widget.text,
            style: TextStyle(
              color: widget.color,
              fontSize: 10,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}