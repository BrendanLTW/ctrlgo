import 'package:ctrlgo/core/theme/ct_colors.dart';
import 'package:ctrlgo/core/theme/ct_radius.dart';
import 'package:ctrlgo/core/theme/ct_spacing.dart';
import 'package:ctrlgo/core/theme/ct_text.dart';
import 'package:ctrlgo/core/widgets/ct_icon.dart';
import 'package:flutter/material.dart';

/// Ink toast with a check and an Undo (DESIGN §3 `CtToast`, canvas
/// `.toast`). The owner decides when it shows and hides; DESIGN §6 gives
/// 3.5 s.
class CtToast extends StatelessWidget {
  const new({
    required this.message,
    required this.actionLabel,
    required this.onAction,
    super.key,
  });

  static const duration = Duration(milliseconds: 3500);

  final String message;
  final String actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    final c = context.ctColors;
    return Semantics(
      liveRegion: true,
      container: true,
      child: Container(
        constraints: const BoxConstraints(minHeight: CtSize.toast),
        padding: const EdgeInsets.fromLTRB(CtSpacing.cardPad, 6, 8, 6),
        decoration: BoxDecoration(
          color: c.ink,
          borderRadius: BorderRadius.circular(CtRadius.r18 + 2),
          boxShadow: [
            BoxShadow(
              offset: const Offset(0, 10),
              blurRadius: 24,
              color: c.hero.withValues(alpha: 0.25),
            ),
          ],
        ),
        child: Row(
          spacing: CtSpacing.cardGap,
          children: [
            CtIconView(CtIcon.check, size: 22, color: c.positive, stroke: 2.4),
            Expanded(
              child: Text(
                message,
                style: CtText.chip.copyWith(
                  color: c.onInk,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            TextButton(
              onPressed: onAction,
              style: TextButton.styleFrom(
                foregroundColor: c.onInk,
                minimumSize: const Size(CtSize.target, CtSize.target),
                textStyle: CtText.chip.copyWith(
                  fontWeight: FontWeight.w700,
                  decoration: TextDecoration.underline,
                ),
              ),
              child: Text(actionLabel),
            ),
          ],
        ),
      ),
    );
  }
}
