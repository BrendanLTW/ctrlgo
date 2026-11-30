import 'package:ctrlgo/core/theme/ct_colors.dart';
import 'package:ctrlgo/core/theme/ct_spacing.dart';
import 'package:ctrlgo/core/theme/ct_text.dart';
import 'package:ctrlgo/core/widgets/ct_icon.dart';
import 'package:flutter/material.dart';

/// Pill chip (DESIGN §3 `CtChip`, canvas `.chip`). [floating] adds the soft
/// shadow chips get over the map. [small] is the 36 px chip on `fill2`
/// used inside forms (`.chip.sm`); [selected] fills it with ink.
class CtChip extends StatelessWidget {
  const new({
    required this.label,
    required this.onPressed,
    this.icon,
    this.floating = false,
    this.small = false,
    this.selected,
    super.key,
  });

  final String label;
  final CtIcon? icon;
  final VoidCallback onPressed;
  final bool floating;
  final bool small;

  /// Null for a plain action chip; true or false for a choice.
  final bool? selected;

  @override
  Widget build(BuildContext context) {
    final c = context.ctColors;
    final on = selected ?? false;
    final fg = on ? c.onInk : c.ink2;
    final style = small
        ? CtText.meta.copyWith(fontWeight: FontWeight.w600)
        : CtText.chip;
    return Semantics(
      selected: selected,
      button: true,
      child: DecoratedBox(
        decoration: ShapeDecoration(
          shape: const StadiumBorder(),
          shadows: floating
              ? [
                  BoxShadow(
                    offset: const Offset(0, 2),
                    blurRadius: 10,
                    color: c.ink.withValues(alpha: 0.08),
                  ),
                ]
              : null,
        ),
        child: Material(
          color: on ? c.ink : (small ? c.fill2 : c.surface),
          shape: const StadiumBorder(),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onPressed,
            child: Container(
              height: small ? CtSize.chipSm : CtSize.chip,
              padding: EdgeInsets.symmetric(
                horizontal: small ? CtSpacing.cardGap : CtSpacing.cardPad,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: 6,
                children: [
                  if (icon case final icon?)
                    CtIconView(icon, size: CtSize.chipIcon, color: fg),
                  Text(label, style: style.copyWith(color: fg)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
