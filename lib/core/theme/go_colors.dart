import 'package:flutter/material.dart';

/// ctrlGo additions (DESIGN §2.2). Go blue means "you": only your position,
/// your route and your sharing state. Read them with `context.goColors`.
@immutable
class GoColors extends ThemeExtension<GoColors> {
  const new({
    required this.go,
    required this.onGo,
    required this.goSoft,
    required this.goHalo,
    required this.altRoute,
    required this.routeCasing,
    required this.puckRing,
    required this.onHero,
    required this.heroMuted,
    required this.heroTile,
    required this.thenStrip,
    required this.onThenStrip,
    required this.endFill,
    required this.limitRing,
    required this.limitFill,
    required this.limitText,
  });

  static const light = GoColors(
    go: Color(0xFF3A6BF0),
    onGo: Color(0xFFFFFFFF),
    goSoft: Color(0xFFDCE6FF),
    goHalo: Color(0x293A6BF0), // go 16%
    altRoute: Color(0xFFA3ADBF),
    routeCasing: Color(0xFFFFFFFF),
    puckRing: Color(0xFFFFFFFF),
    onHero: Color(0xFFFFFFFF),
    heroMuted: Color(0xFFD0D5DD),
    heroTile: Color(0x1FFFFFFF),
    thenStrip: Color(0xFF1D2939),
    onThenStrip: Color(0xFFEAECF0),
    endFill: Color(0xFFD92D20),
    limitRing: Color(0xFFD92D20),
    limitFill: Color(0xFFFFFFFF),
    limitText: Color(0xFF101828),
  );

  static const dark = GoColors(
    go: Color(0xFF6C95FF),
    onGo: Color(0xFF0B1018),
    goSoft: Color(0x386C95FF), // go 22%
    goHalo: Color(0x386C95FF), // go 22%
    altRoute: Color(0xFF4A566B),
    routeCasing: Color(0xFF0B1018),
    puckRing: Color(0xFFFFFFFF),
    onHero: Color(0xFFFFFFFF),
    heroMuted: Color(0xFFD0D5DD),
    heroTile: Color(0x1FFFFFFF),
    thenStrip: Color(0xFF232C3A),
    onThenStrip: Color(0xFFEAECF0),
    endFill: Color(0xFFF04438),
    limitRing: Color(0xFFD92D20),
    limitFill: Color(0xFFFFFFFF),
    limitText: Color(0xFF101828),
  );

  /// Your puck, your route, selected ETA bubble, sharing icon.
  final Color go;

  /// Text and icons on [go].
  final Color onGo;

  /// Sharing banner, location-off tile.
  final Color goSoft;

  /// Puck accuracy halo and heading cone.
  final Color goHalo;

  /// Unselected routes, travelled route, estimated position.
  final Color altRoute;

  /// Outline under route lines.
  final Color routeCasing;

  /// Ring round the live puck: white in both themes (canvas `.puck`).
  final Color puckRing;

  /// Text and icons on the hero turn banner (white in both themes).
  final Color onHero;

  /// Secondary text on the turn banner (the "m" after 450).
  final Color heroMuted;

  /// The manoeuvre tile on the banner: white at 12%.
  final Color heroTile;

  /// The "Then" strip tucked under the banner.
  final Color thenStrip;

  /// Text on the "Then" strip.
  final Color onThenStrip;

  /// The End navigation button.
  final Color endFill;

  /// Speed limit sign: the regulatory red ring, same in both themes.
  final Color limitRing;

  /// Speed limit sign face.
  final Color limitFill;

  /// Speed limit sign number.
  final Color limitText;

  @visibleForTesting
  Map<String, Color> get tokens => {
    'go': go,
    'onGo': onGo,
    'goSoft': goSoft,
    'goHalo': goHalo,
    'altRoute': altRoute,
    'routeCasing': routeCasing,
    'puckRing': puckRing,
    'onHero': onHero,
    'heroMuted': heroMuted,
    'heroTile': heroTile,
    'thenStrip': thenStrip,
    'onThenStrip': onThenStrip,
    'endFill': endFill,
    'limitRing': limitRing,
    'limitFill': limitFill,
    'limitText': limitText,
  };

  // Tokens are fixed per theme; nothing overrides them.
  @override
  GoColors copyWith() => this;

  @override
  GoColors lerp(GoColors? other, double t) {
    if (other == null) return this;
    return GoColors(
      go: Color.lerp(go, other.go, t)!,
      onGo: Color.lerp(onGo, other.onGo, t)!,
      goSoft: Color.lerp(goSoft, other.goSoft, t)!,
      goHalo: Color.lerp(goHalo, other.goHalo, t)!,
      altRoute: Color.lerp(altRoute, other.altRoute, t)!,
      routeCasing: Color.lerp(routeCasing, other.routeCasing, t)!,
      puckRing: Color.lerp(puckRing, other.puckRing, t)!,
      onHero: Color.lerp(onHero, other.onHero, t)!,
      heroMuted: Color.lerp(heroMuted, other.heroMuted, t)!,
      heroTile: Color.lerp(heroTile, other.heroTile, t)!,
      thenStrip: Color.lerp(thenStrip, other.thenStrip, t)!,
      onThenStrip: Color.lerp(onThenStrip, other.onThenStrip, t)!,
      endFill: Color.lerp(endFill, other.endFill, t)!,
      limitRing: Color.lerp(limitRing, other.limitRing, t)!,
      limitFill: Color.lerp(limitFill, other.limitFill, t)!,
      limitText: Color.lerp(limitText, other.limitText, t)!,
    );
  }
}

// Not `context.go`: go_router already defines that.
extension GoColorsContext on BuildContext {
  GoColors get goColors => Theme.of(this).extension<GoColors>()!;
}
