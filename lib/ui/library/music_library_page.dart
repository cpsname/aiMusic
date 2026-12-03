import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:infra_core/infra_core.dart';
import 'package:intl/intl.dart';
import 'package:songlet_kit/songlet_kit.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../l10n/generated/app_localizations.dart';
import '../plates/music_art.dart';
import '../plates/music_error_retry_view.dart';
import '../plates/music_booth_layout.dart';
import '../plates/music_test_id.dart';
import '../studio/music_create_labels.dart';
import '../player/music_lyrics_model.dart';
import '../player/music_work_actions.dart';
import '../player/music_work_title.dart';
import '../routing/music_navigation.dart';
import '../routing/music_routes.dart';

/// P12 — the library (PRD F10): songs grouped by occasion, filter chips, inline
/// play, Preview / Full badges, the sync status; [occasion] set = that
/// occasion's "See all" list.
class MusicLibraryPage extends ConsumerStatefulWidget {
  const MusicLibraryPage({super.key, this.occasion});

  final MusicOccasion? occasion;

  @override
  ConsumerState<MusicLibraryPage> createState() => _LibraryPageState();
}

class _LibraryPageState extends ConsumerState<MusicLibraryPage> {
  /// Filter chips shown before "More".
  static const int visibleFilters = 3;

  /// Songs per section before "See all".
  static const int sectionPreview = 2;

  MusicOccasion? _filter;

  @override
  void initState() {
    super.initState();
    _filter = widget.occasion;
  }

  Future<void> _more(List<MusicOccasion> hidden) async {
    final l10n = AppLocalizations.of(context);
    final picked = await showModalBottomSheet<MusicOccasion>(
      context: context,
      builder: (context) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            for (final o in hidden)
              ListTile(
                leading: Icon(occasionIcon(o)),
                title: Text(
                  o == MusicOccasion.custom
                      ? l10n.libraryJustBecause
                      : occasionName(l10n, o),
                ),
                onTap: () => Navigator.pop(context, o),
              ),
          ],
        ),
      ),
    );
    if (picked != null) setState(() => _filter = picked);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final library = ref.watch(libraryProvider);
    final grouped = ref.watch(libraryByOccasionProvider);
    final occasions = grouped.keys.toList();
    final pushed = widget.occasion != null;
    final gutter = pageGutter(context);

    final header = pushed
        ? const MusicLinerHeader(showBrand: false)
        : BrandHeader(title: l10n.navLibrary, meta: '${library.value?.length ?? 0}');

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: library.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stackTrace) => MusicErrorRetryView(
            failure: ref.read(errorHandlerProvider).handle(error, stackTrace),
            onRetry: () => ref.invalidate(libraryProvider),
          ),
          data: (works) {
            if (works.isEmpty || occasions.isEmpty) {
              return Column(
                children: [
                  Padding(
                    padding: EdgeInsetsDirectional.fromSTEB(
                      gutter,
                      SongletSpace.x3,
                      gutter,
                      0,
                    ),
                    child: header,
                  ),
                  Expanded(
                    child: Center(
                      child: MusicTestId(
                        'library.empty',
                        child: EmptyState(
                          icon: Icons.library_music_outlined,
                          title: l10n.libraryEmpty,
                          message: l10n.aboutSubtitle,
                          actionLabel: l10n.libraryEmptyAction,
                          onAction: () => context.goTo(const MusicCreateRoute()),
                        ),
                      ),
                    ),
                  ),
                ],
              );
            }
            final filter = _filter;
            final shown = filter == null
                ? occasions
                : [if (grouped.containsKey(filter)) filter];
            final chips = [null, ...occasions];
            final visible = chips.take(visibleFilters + 1).toList();
            final hidden = occasions.skip(visibleFilters).toList();
            return ListView(
              padding: EdgeInsetsDirectional.fromSTEB(
                gutter,
                SongletSpace.x3,
                gutter,
                SongletSpace.x8,
              ),
              children: [
                header,
                const SizedBox(height: SongletSpace.x4),
                if (!pushed)
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        for (final o in visible)
                          Padding(
                            padding: const EdgeInsetsDirectional.only(
                              end: SongletSpace.x2,
                            ),
                            child: MusicTestId(
                              'library.filter.${o?.wire ?? 'all'}',
                              child: PillChip(
                                label: o == null
                                    ? l10n.libraryFilterAll
                                    : _groupName(l10n, o),
                                selected: filter == o,
                                onTap: () => setState(() => _filter = o),
                              ),
                            ),
                          ),
                        if (hidden.isNotEmpty)
                          PillChip(
                            label: l10n.commonMore,
                            trailingIcon: Icons.expand_more_rounded,
                            selected: filter != null && hidden.contains(filter),
                            onTap: () => _more(hidden),
                          ),
                      ],
                    ),
                  ),
                if (shown.isEmpty)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(
                      top: SongletSpace.x8,
                    ),
                    child: Text(
                      l10n.libraryNoMatch,
                      textAlign: TextAlign.center,
                    ),
                  ),
                for (final occasion in shown) ...[
                  const SizedBox(height: SongletSpace.x6),
                  _OccasionBand(
                    name: _groupName(l10n, occasion),
                    count: grouped[occasion]!.length,
                    trailing:
                        filter == null &&
                            grouped[occasion]!.length > sectionPreview
                        ? l10n.commonSeeAll
                        : null,
                    onTrailing: () =>
                        context.open(MusicLibraryRoute(occasion: occasion)),
                  ),
                  const SizedBox(height: SongletSpace.x3),
                  _Wall(
                    works: filter == null
                        ? grouped[occasion]!.take(sectionPreview).toList()
                        : grouped[occasion]!,
                  ),
                ],
              ],
            );
          },
        ),
      ),
    );
  }

  static String _groupName(AppLocalizations l10n, MusicOccasion occasion) =>
      occasion == MusicOccasion.custom
      ? l10n.libraryJustBecause
      : occasionName(l10n, occasion);
}

/// The occasion band over a wall of sleeves: the name set large, its count in
/// mono, and the link to the whole group — a shop shelf, not a list heading.
class _OccasionBand extends StatelessWidget {
  const _OccasionBand({
    required this.name,
    required this.count,
    this.trailing,
    this.onTrailing,
  });

  final String name;
  final int count;
  final String? trailing;
  final VoidCallback? onTrailing;

  @override
  Widget build(BuildContext context) {
    final c = SongletColors.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        Flexible(
          child: Text(
            name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: SongletType.title1.copyWith(
              color: c.ink,
              fontSize: 26,
              fontWeight: FontWeight.w800,
              letterSpacing: -1.0,
            ),
          ),
        ),
        const SizedBox(width: SongletSpace.x2),
        Text(
          count.toString().padLeft(2, '0'),
          style: SongletType.folio.copyWith(
            color: c.accent,
            fontSize: 11,
          ),
        ),
        const Spacer(),
        if (trailing != null && onTrailing != null)
          TextButton(
            onPressed: onTrailing,
            style: TextButton.styleFrom(
              foregroundColor: c.inkSecondary,
              padding: const EdgeInsetsDirectional.symmetric(horizontal: 4),
              minimumSize: const Size(0, SongletSize.minTap * 0.7),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: Text(
              trailing!,
              style: SongletType.eyebrow.copyWith(
                color: c.inkSecondary,
                fontSize: 9.5,
              ),
            ),
          ),
      ],
    );
  }
}

/// A wall of sleeves, two to a row: the cover carries the name, the status and
/// the actions. Nothing here is a list row.
class _Wall extends StatelessWidget {
  const _Wall({required this.works});

  final List<MusicWork> works;

  @override
  Widget build(BuildContext context) {
    const columns = 2;
    final rows = <Widget>[];
    for (var i = 0; i < works.length; i += columns) {
      final slice = works.skip(i).take(columns).toList();
      rows.add(
        Padding(
          padding: const EdgeInsetsDirectional.only(bottom: 6),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var c = 0; c < columns; c++) ...[
                if (c > 0) const SizedBox(width: 6),
                Expanded(
                  child: c < slice.length
                      ? _PlateTile(work: slice[c])
                      : const AspectRatio(aspectRatio: 1),
                ),
              ],
            ],
          ),
        ),
      );
    }
    return Column(children: rows);
  }
}

/// A song on the wall: the sleeve, its name printed over the foot, the status
/// in mono at the head, and the key for its actions.
class _PlateTile extends ConsumerWidget {
  const _PlateTile({required this.work});

  final MusicWork work;

  Future<void> _actions(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final choice = await showModalBottomSheet<String>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (work.isReady) ...[
              ListTile(
                leading: const Icon(Icons.ios_share_rounded),
                title: Text(l10n.actionShare),
                onTap: () => Navigator.pop(context, 'share'),
              ),
              ListTile(
                leading: const Icon(Icons.download_rounded),
                title: Text(l10n.actionDownload),
                onTap: () => Navigator.pop(context, 'download'),
              ),
            ],
            ListTile(
              leading: const Icon(Icons.info_outline_rounded),
              title: Text(l10n.actionDetails),
              onTap: () => Navigator.pop(context, 'details'),
            ),
            ListTile(
              leading: Icon(
                Icons.delete_outline_rounded,
                color: SongletColors.of(context).danger,
              ),
              title: Text(
                l10n.commonDelete,
                style: TextStyle(color: SongletColors.of(context).danger),
              ),
              onTap: () => Navigator.pop(context, 'delete'),
            ),
          ],
        ),
      ),
    );
    if (!context.mounted) return;
    switch (choice) {
      case 'share':
        context.open(MusicShareRoute(work.id));
      case 'download':
        context.open(MusicDownloadRoute(work.id));
      case 'details':
        context.open(MusicWorkRoute(work.id));
      case 'delete':
        await MusicWorkActions(context, ref).delete(work);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = SongletColors.of(context);
    final path = ref.watch(workAudioPathProvider(work.id)).value;
    final playback = ref.watch(playerControllerProvider);
    final playing =
        path != null && playback.isCurrent(path) && playback.isPlaying;
    final title = workTitle(l10n, work);
    final cover = MusicSongletArt.cover(work);
    final status = switch (work.status) {
      MusicWorkStatus.pending => l10n.libraryPending,
      MusicWorkStatus.failed => l10n.libraryFailed,
      MusicWorkStatus.ready => work.isClip
          ? l10n.libraryPreviewBadge
          : l10n.librarySongBadge,
    };
    final hasVideo =
        ref.watch(mvStatusOfWorkProvider(work.id)) !=
        MusicWorkVideoStatus.none;
    return MusicTestId(
      'library.work.${work.id}',
      child: AspectRatio(
        aspectRatio: 1,
        child: Semantics(
          container: true,
          button: true,
          label: title,
          onTapHint: l10n.libraryPlay(title),
          excludeSemantics: true,
          child: Material(
            color: c.surfaceMuted,
            shape: RoundedRectangleBorder(
              borderRadius: SongletRadius.thumbAll,
              side: BorderSide(color: c.ink, width: 1.5),
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () => context.open(
                work.isReady ? playerRouteFor(work) : MusicWorkRoute(work.id),
              ),
              onLongPress: () => _actions(context, ref),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: c.accentSoft,
                      image: cover == null
                          ? null
                          : DecorationImage(
                              image: cover,
                              fit: BoxFit.cover,
                              onError: (_, _) {},
                            ),
                    ),
                  ),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: AlignmentDirectional.topCenter,
                        end: AlignmentDirectional.bottomCenter,
                        stops: const [0.35, 1],
                        colors: [
                          c.artScrim.withValues(alpha: 0.15),
                          c.artScrim,
                        ],
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsetsDirectional.all(8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: _Stamp(
                                label: status,
                                tone: work.isReady
                                    ? (work.isClip
                                          ? c.onArt
                                          : c.success)
                                    : c.warning,
                                playing: playing,
                              ),
                            ),
                            if (hasVideo) ...[
                              const SizedBox(width: 5),
                              Icon(
                                Icons.movie_outlined,
                                size: 12,
                                color: c.onArt.withValues(alpha: 0.9),
                              ),
                            ],
                            const Spacer(),
                            if (path != null)
                              _PlateKey(
                                icon: playing
                                    ? Icons.pause_rounded
                                    : Icons.play_arrow_rounded,
                                tooltip: l10n.libraryPlay(title),
                                background: c.onArt,
                                foreground: c.ink,
                                onPressed: () => ref
                                    .read(playerControllerProvider.notifier)
                                    .toggle(path),
                              ),
                            const SizedBox(width: 4),
                            _PlateKey(
                              icon: Icons.more_horiz_rounded,
                              tooltip: l10n.libraryActions(title),
                              background: c.artScrim.withValues(alpha: 0.55),
                              foreground: c.onArt,
                              onPressed: () => _actions(context, ref),
                            ),
                          ],
                        ),
                        const Spacer(),
                        Text(
                          title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: SongletType.title3.copyWith(
                            color: c.onArt,
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            height: 1.2,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          [
                            clockLabel(workDuration(work), l10n.localeName),
                            DateFormat.yMMMd(
                              l10n.localeName,
                            ).format(work.createdAt.toLocal()),
                          ].join('  ·  '),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: SongletType.folio.copyWith(
                            color: c.onArt.withValues(alpha: 0.75),
                            fontSize: 8.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A small round key printed on the sleeve for play and the actions sheet.
class _PlateKey extends StatelessWidget {
  const _PlateKey({
    required this.icon,
    required this.tooltip,
    required this.background,
    required this.foreground,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final Color background;
  final Color foreground;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: background,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onPressed,
          child: SizedBox.square(
            dimension: 26,
            child: Icon(icon, size: 15, color: foreground),
          ),
        ),
      ),
    );
  }
}

/// The status as a printed mark on the sleeve: a small square and mono type.
class _Stamp extends StatelessWidget {
  const _Stamp({
    required this.label,
    required this.tone,
    required this.playing,
  });

  final String label;
  final Color tone;
  final bool playing;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(width: 3, height: 3, color: tone),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: SongletType.stamp.copyWith(
              color: tone,
              fontSize: 8,
              letterSpacing: 0.6,
            ),
          ),
        ),
        if (playing) ...[
          const SizedBox(width: 4),
          Icon(Icons.graphic_eq_rounded, size: 11, color: tone),
        ],
      ],
    );
  }
}



