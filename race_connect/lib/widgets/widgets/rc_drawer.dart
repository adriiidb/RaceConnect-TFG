import 'package:flutter/material.dart';
import 'package:race_connect/screens/auth/login_screen.dart';
import 'package:race_connect/services/auth_service.dart';
import '../core/colors.dart';


class RCNavItem {
  final IconData icon;
  final String label;
  final Widget screen;

  const RCNavItem({
    required this.icon,
    required this.label,
    required this.screen,
  });
}




class RCDrawer extends StatelessWidget {
  final List<RCNavItem> items;
  final int selectedIndex;

  const RCDrawer({super.key, required this.items, required this.selectedIndex});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: RCColors.surface,
      child: Column(
        children: [
          _DrawerHeader(),
          const SizedBox(height: 10),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              itemCount: items.length,
              itemBuilder: (context, i) => _DrawerItem(
                icon: items[i].icon,
                label: items[i].label,
                isSelected: i == selectedIndex,
                onTap: () {
                  Navigator.pop(context);
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (_) => items[i].screen),
                  );
                },
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: _DrawerItem(
              icon: Icons.logout_rounded,
              label: 'Cerrar sesión',
              isSelected: false,
              isLogout: true,
              onTap: () { 
                Navigator.pop(context); 
                AuthService().cerrarSesion();
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) => const LoginScreen()),
                );
              },
            ),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}

class _DrawerHeader extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 52, 20, 20),
      decoration: const BoxDecoration(
        color: RCColors.card,
        border: Border(bottom: BorderSide(color: RCColors.cardBorder)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: RCColors.red,
              borderRadius: BorderRadius.circular(12),
              boxShadow: const [
                BoxShadow(
                  color: RCColors.redGlow,
                  blurRadius: 16,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: const Icon(
              Icons.speed_rounded,
              color: Colors.white,
              size: 26,
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'Race Connect',
            style: TextStyle(
              color: RCColors.textPrimary,
              fontSize: 21,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.4,
            ),
          ),
          const Text(
            'Panel de Gestión',
            style: TextStyle(color: RCColors.textSecondary, fontSize: 13),
          ),
        ],
      ),
    );
  }
}

class _DrawerItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isSelected;
  final bool isLogout;
  final VoidCallback onTap;

  const _DrawerItem({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onTap,
    this.isLogout = false,
  });

  @override
  Widget build(BuildContext context) {
    final color = isLogout
        ? RCColors.textSecondary
        : isSelected
        ? RCColors.textPrimary
        : RCColors.textSecondary;

    final iconColor = isLogout
        ? RCColors.textSecondary
        : isSelected
        ? RCColors.red
        : RCColors.textSecondary;

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 2),
      decoration: isSelected
          ? BoxDecoration(
              color: RCColors.redGlow,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: RCColors.red.withOpacity(0.35)),
            )
          : null,
      child: ListTile(
        dense: true,
        leading: Icon(icon, color: iconColor, size: 22),
        title: Text(
          label,
          style: TextStyle(
            color: color,
            fontSize: 15,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
        trailing: isSelected
            ? Container(
                width: 6,
                height: 6,
                decoration: const BoxDecoration(
                  color: RCColors.red,
                  shape: BoxShape.circle,
                ),
              )
            : null,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        onTap: onTap,
      ),
    );
  }
}
