import 'package:flutter/material.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../l10n/generated/app_localizations.dart';
import '../plates/music_booth_layout.dart';
import '../routing/music_routes.dart';
import 'music_console_deck.dart';

/// Step two of making a song: the writing page.
///
/// The create home is only the shelf — pick an idea or start from nothing —
/// and this page is where the song is actually described: the picked card's
/// name and three words (or the free prompt, its photos and the mic), the
/// summary of how it will sound, and the one action. The options (length,
/// vocals, genre, own lyrics, the video switch) unfold here, full width, in
/// the room a page gives them instead of in a dock.
class MusicComposePage extends StatelessWidget {
  const MusicComposePage({
    super.key,
    this.panel,
    this.voice = false,
    this.options = false,
  });

  final MusicCreatePanel? panel;
  final bool voice;
  final bool options;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      body: MusicBoothFrame(
        header: MusicLinerHeader(showBrand: false),
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.only(
              bottom: SongletSpace.x2,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.benchSoundStep.toUpperCase(),
                  style: SongletType.eyebrow.copyWith(
                    color: SongletColors.of(context).inkTertiary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  l10n.createTitle,
                  style: SongletType.largeTitle.copyWith(
                    color: SongletColors.of(context).ink,
                  ),
                ),
              ],
            ),
          ),
          // The composer owns its own card, fields, summary and action; on a
          // page it simply gets the width and the height it needs.
          MusicConsoleDeck(
            panel: panel,
            voice: voice,
            options: options,
            wide: true,
          ),
        ],
      ),
    );
  }
}
