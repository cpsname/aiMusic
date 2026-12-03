import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:songlet_kit/songlet_kit.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../l10n/generated/app_localizations.dart';
import '../plates/music_booth_layout.dart';
import '../plates/music_test_id.dart';
import '../studio/music_create_labels.dart';
import 'music_lyrics_model.dart';
import 'music_work_title.dart';

/// The lyric sheet, full screen: the song's words set as a printed page —
/// section marks in mono, the lines in the reading serif, nothing else on the
/// paper. Reached from the player's lyric section.
///
/// Read-only by design: seeking stays on the player, where the position is
/// known. The page is a place to *read* the song, not a second transport.
class MusicLyricsPage extends ConsumerWidget {
  const MusicLyricsPage({super.key, required this.workId});

  final String workId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = SongletColors.of(context);
    final work = ref.watch(workByIdProvider(workId));
    final gutter = pageGutter(context);
    if (work == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final blocks = lyricBlocks(
      work.lyrics,
      work.structure,
    ).where((b) => b.lines.isNotEmpty).toList();
    final language = MusicLyricLanguage.fromCode(work.lyricLanguage);

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: MusicTestId(
          'lyrics.page',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _Bar(title: l10n.detailLyrics, backLabel: l10n.commonBack),
              Expanded(
                child: ListView(
                  padding: EdgeInsetsDirectional.fromSTEB(
                    gutter,
                    SongletSpace.x3,
                    gutter,
                    SongletSpace.x10,
                  ),
                  children: [
                    Text(
                      workTitle(l10n, work),
                      style: SongletType.largeTitle.copyWith(color: c.ink),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      [
                        clockLabel(
                          workDuration(work),
                          l10n.localeName,
                        ),
                        workGenre(l10n, work),
                        if (language != null) languageName(l10n, language),
                      ].join('  ·  '),
                      style: SongletType.folio.copyWith(
                        color: c.inkSecondary,
                        fontSize: 10,
                      ),
                    ),
                    const SizedBox(height: SongletSpace.x4),
                    const StaffDivider(accentFirst: true),
                    const SizedBox(height: SongletSpace.x5),
                    if (blocks.isEmpty)
                      Text(
                        l10n.detailLyrics,
                        style: SongletType.lede.copyWith(
                          color: c.inkTertiary,
                        ),
                      )
                    else
                      for (final (index, block) in blocks.indexed) ...[
                        if (index > 0) const SizedBox(height: SongletSpace.x5),
                        _Block(block: block),
                      ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A section of the sheet: its mark in mono above the lines.
class _Block extends StatelessWidget {
  const _Block({required this.block});

  final MusicLyricBlock block;

  @override
  Widget build(BuildContext context) {
    final c = SongletColors.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (block.label.isNotEmpty) ...[
          Text(
            block.label,
            style: SongletType.eyebrow.copyWith(
              color: c.accent,
              fontSize: 10,
            ),
          ),
          const SizedBox(height: 4),
        ],
        for (final line in block.lines)
          Padding(
            padding: const EdgeInsetsDirectional.only(bottom: 2),
            child: Text(
              line,
              style: SongletType.lede.copyWith(
                color: c.ink,
                fontSize: 20,
                height: 1.55,
              ),
            ),
          ),
      ],
    );
  }
}

/// The page's own bar: a keyed back control and the sheet's name in mono.
class _Bar extends StatelessWidget {
  const _Bar({required this.title, required this.backLabel});

  final String title;
  final String backLabel;

  @override
  Widget build(BuildContext context) {
    final c = SongletColors.of(context);
    return Container(
      height: SongletSize.minTap + SongletSpace.x3,
      decoration: BoxDecoration(
        color: c.canvas,
        border: Border(bottom: BorderSide(color: c.ink)),
      ),
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: SongletSpace.x2,
      ),
      child: Row(
        children: [
          MusicTestId(
            'nav.back',
            child: IconCircleButton(
              icon: Icons.arrow_back_rounded,
              tooltip: backLabel,
              onPressed: () => Navigator.of(context).maybePop(),
            ),
          ),
          const SizedBox(width: SongletSpace.x2),
          Text(
            title,
            style: SongletType.eyebrow.copyWith(color: c.inkSecondary),
          ),
        ],
      ),
    );
  }
}
