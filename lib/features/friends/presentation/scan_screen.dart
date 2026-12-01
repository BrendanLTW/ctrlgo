import 'package:ctrlgo/core/theme/ct_colors.dart';
import 'package:ctrlgo/core/theme/ct_radius.dart';
import 'package:ctrlgo/core/theme/ct_text.dart';
import 'package:ctrlgo/core/widgets/ct_icon.dart';
import 'package:ctrlgo/features/friends/domain/friends.dart';
import 'package:ctrlgo/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

const scanPath = '/friends/scan';

/// Scans a friend's ctrlGo code and pops with their username. No artboard;
/// a full-screen camera with a hint. Anything that isn't a ctrlGo invite
/// is said and ignored.
class ScanScreen extends StatefulWidget {
  const new({super.key});

  @override
  State<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends State<ScanScreen> {
  var _wrongCode = false;
  var _done = false;

  void _onDetect(BarcodeCapture capture) {
    if (_done) return;
    for (final code in capture.barcodes) {
      final name = usernameFromInvite(code.rawValue ?? '');
      if (name != null) {
        _done = true;
        context.pop(name);
        return;
      }
    }
    if (!_wrongCode) setState(() => _wrongCode = true);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.ctColors;
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          MobileScanner(onDetect: _onDetect),
          SafeArea(
            child: Column(
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: IconButton.filled(
                    tooltip: l10n.back,
                    onPressed: () => context.pop(),
                    style: IconButton.styleFrom(backgroundColor: c.surface),
                    icon: CtIconView(CtIcon.back, size: 24, color: c.ink),
                  ),
                ),
                const Spacer(),
                Container(
                  margin: const EdgeInsets.all(24),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 14,
                  ),
                  decoration: BoxDecoration(
                    color: c.surface,
                    borderRadius: BorderRadius.circular(CtRadius.r22),
                  ),
                  child: Semantics(
                    liveRegion: true,
                    child: Text(
                      _wrongCode ? l10n.notACtrlGoCode : l10n.scanHint,
                      textAlign: TextAlign.center,
                      style: CtText.body.copyWith(
                        color: _wrongCode ? c.negative : c.ink,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
