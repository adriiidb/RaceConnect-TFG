import 'package:flutter/material.dart';
import '../core/colors.dart';


class RCColumn {
  final String label;
  final int flex;
  final bool centered;

  const RCColumn({required this.label, this.flex = 1, this.centered = false});
}


class RCTableRow {
  
  final Widget? leading;

  
  
  final List<Widget> cells;

  
  final Widget? trailing;

  const RCTableRow({this.leading, required this.cells, this.trailing});
}






















class RCDataTable extends StatelessWidget {
  final List<RCColumn> columns;
  final List<RCTableRow> rows;

  const RCDataTable({super.key, required this.columns, required this.rows});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: RCColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: RCColors.cardBorder),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Column(
          children: [
            _TableHeader(columns: columns),
            if (rows.isEmpty)
              _EmptyState()
            else
              ...rows.asMap().entries.map(
                (e) => _TableRowWidget(
                  row: e.value,
                  columns: columns,
                  isAlt: e.key % 2 == 1,
                  isLast: e.key == rows.length - 1,
                ),
              ),
          ],
        ),
      ),
    );
  }
}



class _TableHeader extends StatelessWidget {
  final List<RCColumn> columns;
  const _TableHeader({required this.columns});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: RCColors.tableHeader,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
      child: Row(
        children: [
          
          const SizedBox(width: 44),
          const SizedBox(width: 10),
          ...columns.map(
            (col) => Expanded(
              flex: col.flex,
              child: Text(
                col.label.toUpperCase(),
                textAlign: col.centered ? TextAlign.center : TextAlign.start,
                style: const TextStyle(
                  color: RCColors.textSecondary,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.8,
                ),
              ),
            ),
          ),
          
          const SizedBox(width: 72),
        ],
      ),
    );
  }
}



class _TableRowWidget extends StatefulWidget {
  final RCTableRow row;
  final List<RCColumn> columns;
  final bool isAlt;
  final bool isLast;

  const _TableRowWidget({
    required this.row,
    required this.columns,
    required this.isAlt,
    required this.isLast,
  });

  @override
  State<_TableRowWidget> createState() => _TableRowWidgetState();
}

class _TableRowWidgetState extends State<_TableRowWidget> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        decoration: BoxDecoration(
          color: _hovered
              ? RCColors.redGlow
              : widget.isAlt
              ? RCColors.tableRowAlt
              : RCColors.tableRow,
          border: widget.isLast
              ? null
              : const Border(
                  bottom: BorderSide(color: RCColors.cardBorder, width: 0.5),
                ),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              
              SizedBox(
                width: 44,
                child: widget.row.leading ?? const SizedBox.shrink(),
              ),
              const SizedBox(width: 10),
              
              ...widget.row.cells.asMap().entries.map((e) {
                final col = widget.columns[e.key];
                return Expanded(
                  flex: col.flex,
                  child: Align(
                    alignment: col.centered
                        ? Alignment.center
                        : Alignment.centerLeft,
                    child: e.value,
                  ),
                );
              }),
              
              SizedBox(
                width: 72,
                child: Align(
                  alignment: Alignment.centerRight,
                  child: widget.row.trailing ?? const SizedBox.shrink(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}



class _EmptyState extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 48),
      child: Center(
        child: Column(
          children: [
            Icon(Icons.inbox_rounded, color: RCColors.textSecondary, size: 44),
            SizedBox(height: 12),
            Text(
              'No se encontraron resultados',
              style: TextStyle(
                color: RCColors.textSecondary,
                fontSize: 15,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
