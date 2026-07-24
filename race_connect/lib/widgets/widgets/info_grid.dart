import 'package:flutter/material.dart';
import 'package:race_connect/widgets/core/colors.dart';
import 'package:race_connect/widgets/widgets/info_item.dart';

class InfoGrid extends StatelessWidget {
  final List<InfoItem> items;
  const InfoGrid({required this.items});

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      childAspectRatio: 3.5,
      mainAxisSpacing: 4,
      crossAxisSpacing: 8,
      children: items.map((item) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(item.label.toUpperCase(),
              style: const TextStyle(color: RCColors.textSecondary,
                  fontSize: 9, fontWeight: FontWeight.w700, letterSpacing: 0.4)),
          Text(item.value,
              style: const TextStyle(color: RCColors.textPrimary,
                  fontSize: 12, fontWeight: FontWeight.w700),
              overflow: TextOverflow.ellipsis),
        ],
      )).toList(),
    );
  }
}