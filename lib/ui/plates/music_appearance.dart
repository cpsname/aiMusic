import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:infra_core/infra_core.dart';
import 'package:ui_kit/ui_kit.dart';

/// The three skins the app ships: Apple's white, Apple's black, and the
/// product's own warm clay sheet.
enum MusicAppearance {
  white('white', Brightness.light),
  black('black', Brightness.dark),
  clay('clay', Brightness.light);

  const MusicAppearance(this.wire, this.brightness);

  final String wire;
  final Brightness brightness;

  SongletColors get palette => switch (this) {
    MusicAppearance.white => SongletColors.light,
    MusicAppearance.black => SongletColors.dark,
    MusicAppearance.clay => SongletColors.clay,
  };

  static MusicAppearance fromWire(String? value) {
    for (final appearance in values) {
      if (appearance.wire == value) return appearance;
    }
    return MusicAppearance.white;
  }
}

/// The stored skin. White is the default; the choice survives restarts.
class MusicAppearancePreference extends Notifier<MusicAppearance> {
  static const key = 'songlet.appearance';

  @override
  MusicAppearance build() {
    final stored = ref.watch(sharedPreferencesProvider).value?.getString(key);
    return MusicAppearance.fromWire(stored);
  }

  Future<void> select(MusicAppearance appearance) async {
    state = appearance;
    final prefs = await ref.read(sharedPreferencesProvider.future);
    await prefs.setString(key, appearance.wire);
  }
}

final appearancePreferenceProvider =
    NotifierProvider<MusicAppearancePreference, MusicAppearance>(
      MusicAppearancePreference.new,
    );

/// The theme of the chosen skin — one theme, its palette carries the darkness.
final skinThemeProvider = Provider<ThemeData>((ref) {
  final appearance = ref.watch(appearancePreferenceProvider);
  return AuraTheme.songlet(
    appearance.brightness,
    palette: appearance.palette,
  );
});
