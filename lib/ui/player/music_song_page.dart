import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:songlet_kit/songlet_kit.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../l10n/generated/app_localizations.dart';
import '../plates/music_art.dart';
import '../plates/music_booth_layout.dart';
import '../plates/music_test_id.dart';
import '../studio/music_create_labels.dart';
import '../mv/music_mv_entry.dart';
import '../routing/music_navigation.dart';
import '../routing/music_routes.dart';
import 'music_lyrics_model.dart';
import 'music_playback_binding.dart';
import 'music_work_actions.dart';
import 'music_work_title.dart';

/// P09 — the full song, staged as a record sleeve rather than a form: the
/// cover fills the top of the screen with the title printed over it, and the
/// deck — scrubber, movements, transport — sits directly under the print, so
/// the first thing after the artwork is the thing you came to do.
///
/// Sections under the waveform, section jumps, shuffle and repeat, synced
/// lyrics, Download · Share · License · Regenerate, and the music-video entry
/// (docs/ui P19) with the automatic video (P23) follow below.
class MusicSongPage extends ConsumerStatefulWidget {
  const MusicSongPage({super.key, required this.workId});

  final String workId;

  @override
  ConsumerState<MusicSongPage> createState() => _SongPageState();
}

class _SongPageState extends ConsumerState<MusicSongPage>
    with MusicWorkPlaybackBinding {
  /// Height of the sleeve at rest (the artwork's own proportion when wide).
  static const double _sleeveHeight = 400;

  @override
  String get workId => widget.workId;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = SongletColors.of(context);
    final work = ref.watch(workByIdProvider(widget.workId));
    final audio = ref.watch(workAudioPathProvider(widget.workId));
    final path = audio.value;
    final playback = ref.watch(playerControllerProvider);
    if (work == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    bindPlayback(work, path);
    final view = MusicPlayerView(work, playback, path);
    final player = ref.read(playerControllerProvider.notifier);
    final duration = view.duration <= 0 ? 1.0 : view.duration;
    final sections = [
      for (final s in work.structure)
        (
          label: sectionName(l10n, s.label),
          start: s.start / duration,
          end: s.end / duration,
        ),
    ];
    final currentSection = view.current ? player.sectionAt(view.position) : -1;
    final region = RegionPresets.byCode(work.region);
    final language = MusicLyricLanguage.fromCode(work.lyricLanguage);
    final gutter = pageGutter(context);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: _sleeveHeight,
            pinned: true,
            backgroundColor: c.canvas,
            surfaceTintColor: Colors.transparent,
            scrolledUnderElevation: 0,
            leadingWidth: 68,
            leading: Padding(
              padding: const EdgeInsetsDirectional.only(start: 16),
              child: Center(
                child: MusicTestId(
                  'nav.back',
                  child: IconCircleButton(
                    icon: Icons.arrow_back_rounded,
                    tooltip: l10n.commonBack,
                    onPressed: () => Navigator.of(context).maybePop(),
                  ),
                ),
              ),
            ),
            actions: [
              Padding(
                padding: const EdgeInsetsDirectional.only(end: 12),
                child: Center(
                  child: IconCircleButton(
                    icon: Icons.more_horiz_rounded,
                    tooltip: l10n.commonMore,
                    onPressed: () => showWorkMenu(work),
                  ),
                ),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              collapseMode: CollapseMode.parallax,
              background: _Sleeve(
                work: work,
                title: workTitle(l10n, work),
                catalogue: work.isClip ? 'A1 · LYRIA 3' : 'A1 · LYRIA 3.5',
                meta: [
                  clockLabel(view.duration, l10n.localeName),
                  workGenre(l10n, work),
                  if (language != null)
                    languageName(l10n, language)
                  else if (region != null)
                    countryName(l10n, region.code),
                ].join('  ·  '),
                badgeLabel: l10n.playerAiGenerated,
                gutter: gutter,
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsetsDirectional.fromSTEB(
                gutter,
                SongletSpace.x4,
                gutter,
                SongletSpace.x8,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // The video the length panel asked for (docs/ui P23).
                  MusicAutoVideoBanner(workId: work.id),
                  if (path == null)
                    audio.isLoading
                        ? const MusicAudioLoading()
                        : const MusicMissingAudio()
                  else ...[
                    MusicTestId(
                      'player.scrubber',
                      child: WaveformScrubber(
                        bars: waveformBars(work.id),
                        progress: view.fraction,
                        elapsedLabel: clockLabel(
                          view.position,
                          l10n.localeName,
                        ),
                        totalLabel: clockLabel(view.duration, l10n.localeName),
                        semanticsLabel: l10n.playerPosition,
                        playhead: PlayheadStyle.line,
                        labelFor: (f) =>
                            clockLabel(f * view.duration, l10n.localeName),
                        onSeek: (f) => player.seek(f * view.duration),
                      ),
                    ),
                    if (sections.isNotEmpty) ...[
                      const SizedBox(height: SongletSpace.x2),
                      MusicTestId(
                        'player.sections',
                        child: SectionTrack(
                          sections: sections,
                          current: currentSection,
                          onSelect: (i) =>
                              player.seek(work.structure[i].start),
                        ),
                      ),
                    ],
                    const SizedBox(height: SongletSpace.x2),
                    MusicTestId(
                      'player.toggle',
                      child: PlaybackControls(
                        playing: view.playing,
                        onPlayPause: () => player.toggle(path),
                        labels: (
                          play: l10n.playerPlay,
                          pause: l10n.playerPause,
                          previous: l10n.playerPrevSection,
                          next: l10n.playerNextSection,
                          shuffle: l10n.playerShuffle,
                          repeat: l10n.playerRepeat,
                        ),
                        onPrevious: sections.isEmpty
                            ? null
                            : () => player.jumpSection(-1),
                        onNext: sections.isEmpty
                            ? null
                            : () => player.jumpSection(1),
                        onShuffle: sections.length < 2
                            ? null
                            : () => player.setShuffle(
                                shuffle: !playback.shuffle,
                              ),
                        shuffle: playback.shuffle,
                        onRepeat: () => player.setLoop(loop: !playback.loop),
                        repeat: playback.loop,
                      ),
                    ),
                  ],
                  if (!work.isInstrumental && view.lines.isNotEmpty) ...[
                    const SizedBox(height: SongletSpace.x5),
                    // The printed sheet is one tap away: the player keeps a
                    // reading glimpse, the page keeps the whole song.
                    SectionHeader(
                      index: '02',
                      title: l10n.detailLyrics,
                      trailing: l10n.commonSeeAll,
                      onTrailing: () =>
                          context.open(MusicLyricsRoute(work.id)),
                      bottom: SongletSpace.x2,
                    ),
                    SyncedLyricsView(
                      lines: lyricLineViews(
                        view.lines,
                        withTimes: false,
                        locale: l10n.localeName,
                      ),
                      active: view.activeLine,
                      onTapLine: path == null
                          ? null
                          : (i) => player.seek(view.lines[i].start ?? 0),
                    ),
                  ],
                  const SizedBox(height: SongletSpace.x5),
                  Row(
                    children: [
                      for (final (id, icon, label, onTap) in [
                        (
                          'download',
                          Icons.download_rounded,
                          l10n.actionDownload,
                          () => context.open(MusicDownloadRoute(work.id)),
                        ),
                        (
                          'share',
                          Icons.ios_share_rounded,
                          l10n.actionShare,
                          () => context.open(MusicShareRoute(work.id)),
                        ),
                        (
                          'license',
                          Icons.description_outlined,
                          l10n.actionLicense,
                          () => context.open(MusicDownloadRoute(work.id)),
                        ),
                        (
                          'regenerate',
                          Icons.autorenew_rounded,
                          l10n.actionRegenerate,
                          () => MusicWorkActions(context, ref)
                              .anotherVersion(work),
                        ),
                      ])
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsetsDirectional.symmetric(
                              horizontal: SongletSpace.x1,
                            ),
                            child: MusicTestId(
                              'player.$id',
                              child: ActionTile(
                                icon: icon,
                                label: label,
                                onPressed: onTap,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: SongletSpace.x4),
                  // Music video (PRD ch.15, docs/ui P19): this song's video, or
                  // the hub.
                  MusicMvEntryCard(work: work),
                  const SizedBox(height: SongletSpace.x4),
                  Text(
                    l10n.playerProvenance,
                    textAlign: TextAlign.center,
                    style: SongletType.footnote.copyWith(
                      color: c.inkSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The sleeve: the cover full bleed, scrimmed at the foot, with the title, the
/// catalogue mark and the credits printed over it in cream.
class _Sleeve extends StatelessWidget {
  const _Sleeve({
    required this.work,
    required this.title,
    required this.catalogue,
    required this.meta,
    required this.badgeLabel,
    required this.gutter,
  });

  final MusicWork work;
  final String title;
  final String catalogue;
  final String meta;
  final String badgeLabel;
  final double gutter;

  /// Where the scrim starts, × height.
  static const double _scrimStart = 0.3;

  @override
  Widget build(BuildContext context) {
    final c = SongletColors.of(context);
    final art = MusicSongletArt.cover(work);
    return Stack(
      fit: StackFit.expand,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            color: c.accentSoft,
            image: art == null
                ? null
                : DecorationImage(image: art, fit: BoxFit.cover),
          ),
        ),
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: AlignmentDirectional.topCenter,
              end: AlignmentDirectional.bottomCenter,
              stops: const [_scrimStart, 1],
              colors: [c.artScrim.withValues(alpha: 0), c.artScrim],
            ),
          ),
        ),
        Padding(
          padding: EdgeInsetsDirectional.fromSTEB(
            gutter,
            SongletSpace.x4,
            gutter,
            SongletSpace.x5,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              AiGeneratedBadge(label: badgeLabel, compact: true),
              const SizedBox(height: SongletSpace.x3),
              Text(
                title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: SongletType.masthead.copyWith(
                  color: c.onArt,
                  fontSize: 38,
                  letterSpacing: -1.6,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                meta,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: SongletType.folio.copyWith(
                  color: c.onArt.withValues(alpha: 0.86),
                  fontSize: 10,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                catalogue,
                style: SongletType.eyebrow.copyWith(
                  color: c.onArt.withValues(alpha: 0.7),
                  fontSize: 9.5,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
