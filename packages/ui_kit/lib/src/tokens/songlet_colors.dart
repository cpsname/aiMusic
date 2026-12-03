import 'package:flutter/material.dart';

/// Colour roles for the Songlet look, light and dark (docs/ui; ADR-0004).
///
/// Two-ink printing on bone stock: the ground is a cool bone white, the ink is
/// near-black, and a single signal coral is used as a *spot* — rules, numerals,
/// progress, selection — never as a field of colour. The primary action is
/// printed in ink, the way a poster signs its one call to action.
/// Components read roles through [SongletColors.of]; nothing hardcodes a hex.
@immutable
class SongletColors extends ThemeExtension<SongletColors> {
  const SongletColors({
    required this.canvas,
    required this.surface,
    required this.surfaceMuted,
    required this.surfaceRaised,
    required this.hairline,
    required this.accent,
    required this.accentPressed,
    required this.accentSoft,
    required this.onAccent,
    required this.ink,
    required this.inkSecondary,
    required this.inkTertiary,
    required this.success,
    required this.warning,
    required this.danger,
    required this.dangerSoft,
    required this.scrim,
    required this.badgeFill,
    required this.onBadge,
    required this.waveformIdle,
    this.highlight = const Color(0xFF1B33F0),
    this.highlightSoft = const Color(0xFFDDE2FF),
    this.onHighlight = const Color(0xFFFFFFFF),
    this.onArt = const Color(0xFFFFFDF9),
    this.artScrim = const Color(0xA60F0D0C),
  });

  /// Music-player white: white paper, near-black type, one warm red signal and
  /// iOS separators. Covers carry the colour; the chrome stays out of the way.
  static const SongletColors light = SongletColors(
    canvas: Color(0xFFFFFFFF),
    surface: Color(0xFFFFFFFF),
    surfaceMuted: Color(0xFFF2F2F7),
    surfaceRaised: Color(0xFFFFFFFF),
    hairline: Color(0xFFE5E5EA),
    accent: Color(0xFFE11D3F),
    accentPressed: Color(0xFFC01733),
    accentSoft: Color(0xFFFFE3E7),
    onAccent: Color(0xFFFFFFFF),
    ink: Color(0xFF1D1D1F),
    inkSecondary: Color(0xFF6E6E73),
    inkTertiary: Color(0xFF7A7A80),
    success: Color(0xFF34C759),
    warning: Color(0xFFFF9F0A),
    danger: Color(0xFFC1121F),
    dangerSoft: Color(0xFFFFE3E0),
    scrim: Color(0x99141110),
    badgeFill: Color(0xE6141110),
    onBadge: Color(0xFFFFFCF5),
    waveformIdle: Color(0xFFD1D1D6),
    highlight: Color(0xFFFFD60A),
    highlightSoft: Color(0xFFFFF6CC),
    onHighlight: Color(0xFF1D1D1F),
  );

  /// Clay: the brand skin — warm stock, white cards, terracotta signal.
  static const SongletColors clay = SongletColors(
    canvas: Color(0xFFFBF3EC),
    surface: Color(0xFFFFFFFF),
    surfaceMuted: Color(0xFFF3E7DC),
    surfaceRaised: Color(0xFFFFFFFF),
    hairline: Color(0xFFEADCCD),
    accent: Color(0xFFC2410C),
    accentPressed: Color(0xFF9A3208),
    accentSoft: Color(0xFFFBE4D7),
    onAccent: Color(0xFFFFFFFF),
    ink: Color(0xFF2A1E17),
    inkSecondary: Color(0xFF6E5C4F),
    inkTertiary: Color(0xFF8C7666),
    success: Color(0xFF2E7D4F),
    warning: Color(0xFF8A5A00),
    danger: Color(0xFFB3251C),
    dangerSoft: Color(0xFFFADCD8),
    scrim: Color(0x99141110),
    badgeFill: Color(0xE6141110),
    onBadge: Color(0xFFFFFCF5),
    waveformIdle: Color(0xFFE0CDBB),
    highlight: Color(0xFFE9B949),
    highlightSoft: Color(0xFFFBEAC4),
    onHighlight: Color(0xFF2A1E17),
  );

  /// The night sheet: the same roles, one lift of luminance down.
  static const SongletColors dark = SongletColors(
    canvas: Color(0xFF0B0B0C),
    surface: Color(0xFF161618),
    surfaceMuted: Color(0xFF202024),
    surfaceRaised: Color(0xFF1C1C1F),
    hairline: Color(0xFF2C2C2E),
    accent: Color(0xFFE11D3F),
    accentPressed: Color(0xFFC01733),
    accentSoft: Color(0xFF3A121A),
    onAccent: Color(0xFFFFFFFF),
    ink: Color(0xFFF2F2F7),
    inkSecondary: Color(0xFFAEAEB2),
    inkTertiary: Color(0xFF8E8E93),
    success: Color(0xFF30D158),
    warning: Color(0xFFFFD60A),
    danger: Color(0xFFFF453A),
    dangerSoft: Color(0xFF3B1512),
    scrim: Color(0xCC000000),
    badgeFill: Color(0xE6000000),
    onBadge: Color(0xFFF2F2F7),
    waveformIdle: Color(0xFF3A3A3C),
    highlight: Color(0xFFFFD60A),
    highlightSoft: Color(0xFF3A2F0A),
    onHighlight: Color(0xFF1A1400),
  );

  /// Page background: the stock.
  final Color canvas;

  /// Cards, sheets, tab bar: a lighter pull of the same stock.
  final Color surface;

  /// Input fields, segmented tracks, neutral chips.
  final Color surfaceMuted;

  /// Popovers and plates above [surface].
  final Color surfaceRaised;

  /// Dividers, rules and plate outlines.
  final Color hairline;

  /// The signal colour: selection, progress, numerals, the odd rule.
  final Color accent;
  final Color accentPressed;

  /// Tinted fills: selected chips, badges, banners.
  final Color accentSoft;

  /// Content on [accent] — near-black, because the signal is bright.
  final Color onAccent;

  /// Primary text and icons.
  final Color ink;

  /// Supporting text (metadata, hints).
  final Color inkSecondary;

  /// Disabled content and placeholders.
  final Color inkTertiary;

  final Color success;
  final Color warning;
  final Color danger;

  /// Error banner fill.
  final Color dangerSoft;

  /// Modal barrier.
  final Color scrim;

  /// "AI generated" badge fill (sits on artwork).
  final Color badgeFill;
  final Color onBadge;

  /// Unplayed waveform bars.
  final Color waveformIdle;

  /// The second ink: cobalt, reserved for offers and counters ("Best value",
  /// "Recommended"). Used rarely, like a second plate in a two-colour print.
  final Color highlight;
  final Color highlightSoft;
  final Color onHighlight;

  /// Text and icons laid over photographic art (same in both modes).
  final Color onArt;

  /// Bottom gradient behind [onArt] text on art.
  final Color artScrim;

  /// True when this sheet is the night run.
  bool get isDark => canvas.computeLuminance() < 0.2;

  /// Primary action gradient — kept for the template's callers; the press
  /// prints actions in flat ink.
  LinearGradient get actionGradient => LinearGradient(
    colors: [ink, Color.lerp(ink, accent, 0.18)!],
    begin: AlignmentDirectional.topStart,
    end: AlignmentDirectional.bottomEnd,
  );

  static SongletColors of(BuildContext context) =>
      Theme.of(context).extension<SongletColors>() ??
      (Theme.of(context).brightness == Brightness.dark ? dark : light);

  @override
  SongletColors copyWith({
    Color? canvas,
    Color? surface,
    Color? surfaceMuted,
    Color? surfaceRaised,
    Color? hairline,
    Color? accent,
    Color? accentPressed,
    Color? accentSoft,
    Color? onAccent,
    Color? ink,
    Color? inkSecondary,
    Color? inkTertiary,
    Color? success,
    Color? warning,
    Color? danger,
    Color? dangerSoft,
    Color? scrim,
    Color? badgeFill,
    Color? onBadge,
    Color? waveformIdle,
    Color? highlight,
    Color? highlightSoft,
    Color? onHighlight,
    Color? onArt,
    Color? artScrim,
  }) => SongletColors(
    canvas: canvas ?? this.canvas,
    surface: surface ?? this.surface,
    surfaceMuted: surfaceMuted ?? this.surfaceMuted,
    surfaceRaised: surfaceRaised ?? this.surfaceRaised,
    hairline: hairline ?? this.hairline,
    accent: accent ?? this.accent,
    accentPressed: accentPressed ?? this.accentPressed,
    accentSoft: accentSoft ?? this.accentSoft,
    onAccent: onAccent ?? this.onAccent,
    ink: ink ?? this.ink,
    inkSecondary: inkSecondary ?? this.inkSecondary,
    inkTertiary: inkTertiary ?? this.inkTertiary,
    success: success ?? this.success,
    warning: warning ?? this.warning,
    danger: danger ?? this.danger,
    dangerSoft: dangerSoft ?? this.dangerSoft,
    scrim: scrim ?? this.scrim,
    badgeFill: badgeFill ?? this.badgeFill,
    onBadge: onBadge ?? this.onBadge,
    waveformIdle: waveformIdle ?? this.waveformIdle,
    highlight: highlight ?? this.highlight,
    highlightSoft: highlightSoft ?? this.highlightSoft,
    onHighlight: onHighlight ?? this.onHighlight,
    onArt: onArt ?? this.onArt,
    artScrim: artScrim ?? this.artScrim,
  );

  @override
  SongletColors lerp(covariant SongletColors? other, double t) {
    if (other == null) return this;
    Color l(Color a, Color b) => Color.lerp(a, b, t)!;
    return SongletColors(
      canvas: l(canvas, other.canvas),
      surface: l(surface, other.surface),
      surfaceMuted: l(surfaceMuted, other.surfaceMuted),
      surfaceRaised: l(surfaceRaised, other.surfaceRaised),
      hairline: l(hairline, other.hairline),
      accent: l(accent, other.accent),
      accentPressed: l(accentPressed, other.accentPressed),
      accentSoft: l(accentSoft, other.accentSoft),
      onAccent: l(onAccent, other.onAccent),
      ink: l(ink, other.ink),
      inkSecondary: l(inkSecondary, other.inkSecondary),
      inkTertiary: l(inkTertiary, other.inkTertiary),
      success: l(success, other.success),
      warning: l(warning, other.warning),
      danger: l(danger, other.danger),
      dangerSoft: l(dangerSoft, other.dangerSoft),
      scrim: l(scrim, other.scrim),
      badgeFill: l(badgeFill, other.badgeFill),
      onBadge: l(onBadge, other.onBadge),
      waveformIdle: l(waveformIdle, other.waveformIdle),
      highlight: l(highlight, other.highlight),
      highlightSoft: l(highlightSoft, other.highlightSoft),
      onHighlight: l(onHighlight, other.onHighlight),
      onArt: l(onArt, other.onArt),
      artScrim: l(artScrim, other.artScrim),
    );
  }
}
