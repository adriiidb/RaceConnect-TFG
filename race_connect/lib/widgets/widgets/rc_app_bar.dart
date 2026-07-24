import 'package:flutter/material.dart';
import 'package:race_connect/models/club.dart';
import 'package:race_connect/widgets/widgets/profile_panel.dart';
import '../core/colors.dart';

class RCAppBar extends StatelessWidget implements PreferredSizeWidget {

  final Club? club;
  final bool showBack;
  final VoidCallback? onBack;

  const RCAppBar({Key? key, this.club, this.showBack = false, this.onBack}) : super(key: key);

  @override
  Size get preferredSize => const Size.fromHeight(64);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: RCColors.bg,
      elevation: 0,
      toolbarHeight: 64,
      leading: Builder(
        builder: (context) {
          if (showBack) {
            return IconButton(
              icon: Container(
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(
                  color: RCColors.card,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: RCColors.cardBorder),
                ),
                child: const Icon(
                  Icons.arrow_back_rounded,
                  color: Colors.white,
                  size: 20,
                ),
              ),
              onPressed: onBack ?? () => Navigator.of(context).maybePop(),
            );
          }

          return IconButton(
            icon: Container(
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(
                color: RCColors.card,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: RCColors.cardBorder),
              ),
              child: const Icon(
                Icons.menu_rounded,
                color: Colors.white,
                size: 20,
              ),
            ),
            onPressed: () => Scaffold.of(context).openDrawer(),
          );
        },
      ),
      title: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: RCColors.red,
              borderRadius: BorderRadius.circular(9),
              boxShadow: const [
                BoxShadow(color: RCColors.redGlow, blurRadius: 12),
              ],
            ),
            child: const Icon(
              Icons.speed_rounded,
              color: Colors.white,
              size: 20,
            ),
          ),
          const SizedBox(width: 10),
          const Text(
            'Race Connect',
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.4,
            ),
          ),
        ],
      ),
      actions: [
        
        Builder(
            builder: (ctx) => ProfilePanelButton(club: club),
          ),
        SizedBox(width: 16),
      ],
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(1),
        child: Container(height: 1, color: RCColors.cardBorder),
      ),
    );
  }
}
