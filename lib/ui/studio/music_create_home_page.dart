import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:songlet_kit/songlet_kit.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../l10n/generated/app_localizations.dart';
import '../../l10n/music_ui_locale.dart';
import '../plates/music_art.dart';
import '../plates/music_booth_layout.dart';
import '../plates/music_test_id.dart';
import '../player/music_lyrics_model.dart';
import '../player/music_work_title.dart';
import '../routing/music_navigation.dart';
import '../routing/music_routes.dart';
import '../settings/music_settings_sheet.dart';
import 'music_inspiration_labels.dart';

/// The home, laid out like a player's "listen now": one featured cover, a row of
/// ideas to scroll, and the songs you already made as list rows. Nothing here
/// is a dashboard — no counters, no tiles, no cards around the content.
class MusicCreateHomePage extends ConsumerStatefulWidget {
  const MusicCreateHomePage({
    super.key,
    this.panel,
    this.voice = false,
    this.pick,
    this.options = false,
  });

  final MusicCreatePanel? panel;
  final bool voice;
  final String? pick;
  final bool options;

  @override
  ConsumerState<MusicCreateHomePage> createState() => _HomeState();
}

class _HomeState extends ConsumerState<MusicCreateHomePage> {
  @override
  void initState() {
    super.initState();
    if (widget.pick != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        final slug = widget.pick!;
        if (slug != MusicCreateRoute.custom) {
          final ideas = ref.read(ideasProvider);
          final idea = ideas.where((i) => i.slug == slug).firstOrNull;
          if (idea != null) _pickIdea(idea, open: false);
        }
        _openCompose();
      });
    }
  }

  void _openCompose() => context.open(
    MusicComposeRoute(
      panel: widget.panel,
      voice: widget.voice,
      options: widget.options,
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = SongletColors.of(context);
    final ideas = ref.watch(ideasProvider);
    final works = ref.watch(libraryProvider).value ?? const <MusicWork>[];
    final gutter = MusicWindowClass.of(context) == MusicWindowClass.regular
        ? pageGutter(context)
        : SongletSpace.gutterDense;
    final lead = ideas.isEmpty ? null : ideas.first;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: EdgeInsetsDirectional.only(
            top: SongletSpace.x2,
            bottom: SongletSpace.x16,
          ),
          children: [
            Padding(
              padding: EdgeInsetsDirectional.fromSTEB(
                gutter,
                0,
                gutter,
                SongletSpace.x3,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Text(
                      l10n.navCreate,
                      style: SongletType.largeTitle.copyWith(color: c.ink),
                    ),
                  ),
                  IconButton(
                    onPressed: () => showSettingsSheet(context),
                    icon: const Icon(Icons.person_outline_rounded),
                    iconSize: 26,
                    color: c.ink,
                    tooltip: l10n.navSettings,
                  ),
                ],
              ),
            ),

            // The featured cover, with its title under the picture.
            if (lead != null)
              Padding(
                padding: EdgeInsetsDirectional.symmetric(horizontal: gutter),
                child: MusicTestId(
                  'home.cover',
                  child: _Featured(
                    idea: lead,
                    name: ideaName(context, lead),
                    style: ideaStyle(context, lead),
                    onTap: () => _pickIdea(lead, bench: true),
                  ),
                ),
              ),

            const SizedBox(height: SongletSpace.x6),
            _SectionTitle(
              title: l10n.inspirationHeader,
              action: l10n.commonSeeAll,
              onAction: () => context.open(const MusicPlazaRoute()),
              gutter: gutter,
            ),
            const SizedBox(height: SongletSpace.x3),
            SizedBox(
              height: 196,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: EdgeInsetsDirectional.symmetric(horizontal: gutter),
                clipBehavior: Clip.none,
                itemCount: ideas.length,
                separatorBuilder: (_, _) => const SizedBox(width: 12),
                itemBuilder: (context, i) {
                  final idea = ideas[i];
                  return _IdeaTile(
                    key: ValueKey('tile.${idea.slug}'),
                    idea: idea,
                    name: ideaName(context, idea),
                    style: ideaStyle(context, idea),
                    onTap: () => _pickIdea(idea, bench: true),
                  );
                },
              ),
            ),

            const SizedBox(height: SongletSpace.x6),
            _SectionTitle(
              title: l10n.navLibrary,
              action: works.isEmpty ? null : l10n.commonSeeAll,
              onAction: () => context.open(const MusicCollectionRoute()),
              gutter: gutter,
            ),
            if (works.isEmpty)
              Padding(
                padding: EdgeInsetsDirectional.fromSTEB(
                  gutter,
                  SongletSpace.x2,
                  gutter,
                  0,
                ),
                child: _EmptyRow(
                  title: l10n.libraryEmpty,
                  action: l10n.libraryEmptyAction,
                  onTap: _openCompose,
                ),
              )
            else
              for (final work in works.take(4))
                Padding(
                  padding: const EdgeInsetsDirectional.only(bottom: 2),
                  child: _SongRow(
                    work: work,
                    title: workTitle(l10n, work),
                    gutter: gutter,
                    onTap: () => context.open(
                      work.isReady
                          ? playerRouteFor(work)
                          : MusicWorkRoute(work.id),
                    ),
                  ),
                ),
          ],
        ),
      ),
    );
  }

  void _pickIdea(MusicIdea idea, {bool open = true, bool bench = false}) {
    final locale = ref.read(systemUiLocaleProvider);
    final drafts = ref.read(creationDraftProvider.notifier);
    final inspiration = idea.inspiration;
    if (inspiration != null) {
      drafts.applyInspiration(
        inspiration,
        deviceLanguage: locale.languageCode,
        deviceScript: locale.scriptCode,
      );
    }
    if (!open) return;
    if (bench) {
      context.open(const MusicBenchRoute());
      return;
    }
    _openCompose();
  }
}

/// A section heading: the name at the left, a quiet link at the right.
class _SectionTitle extends StatelessWidget {
  const _SectionTitle({
    required this.title,
    required this.gutter,
    this.action,
    this.onAction,
  });

  final String title;
  final double gutter;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final c = SongletColors.of(context);
    return Padding(
      padding: EdgeInsetsDirectional.fromSTEB(gutter, 0, gutter, 0),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: SongletType.title1.copyWith(
                color: c.ink,
                fontSize: 21,
              ),
            ),
          ),
          if (action != null && onAction != null)
            TextButton(
              onPressed: onAction,
              style: TextButton.styleFrom(
                foregroundColor: c.accent,
                padding: const EdgeInsetsDirectional.symmetric(horizontal: 4),
                minimumSize: const Size(0, 28),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: Text(
                action!,
                style: SongletType.footnote.copyWith(color: c.accent),
              ),
            ),
        ],
      ),
    );
  }
}

/// The featured idea: the picture, then its name and style underneath.
class _Featured extends StatelessWidget {
  const _Featured({
    required this.idea,
    required this.name,
    required this.style,
    required this.onTap,
  });

  final MusicIdea idea;
  final String name;
  final String style;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = SongletColors.of(context);
    final art = MusicSongletArt.idea(idea, const <String>{});
    return GestureDetector(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AspectRatio(
            aspectRatio: 1.5,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: c.surfaceMuted,
                  image: DecorationImage(
                    image: art,
                    fit: BoxFit.cover,
                    onError: (_, _) {},
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            name,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: SongletType.title2.copyWith(color: c.ink),
          ),
          const SizedBox(height: 2),
          Text(
            style,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: SongletType.footnote.copyWith(color: c.inkSecondary),
          ),
        ],
      ),
    );
  }
}

/// One idea in the row: a square cover with the name and style beneath it.
class _IdeaTile extends StatelessWidget {
  const _IdeaTile({
    super.key,
    required this.idea,
    required this.name,
    required this.style,
    required this.onTap,
  });

  final MusicIdea idea;
  final String name;
  final String style;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = SongletColors.of(context);
    final art = MusicSongletArt.idea(idea, const <String>{});
    return MusicTestId(
      'tile.${idea.slug}',
      child: GestureDetector(
        onTap: onTap,
        child: SizedBox(
          width: 148,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox.square(
                dimension: 148,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: c.surfaceMuted,
                      image: DecorationImage(
                        image: art,
                        fit: BoxFit.cover,
                        onError: (_, _) {},
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: SongletType.footnote.copyWith(
                  color: c.ink,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                style,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: SongletType.caption.copyWith(color: c.inkSecondary),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A song as a list row: 52 pt art, the name, the credit line.
class _SongRow extends StatelessWidget {
  const _SongRow({
    required this.work,
    required this.title,
    required this.gutter,
    required this.onTap,
  });

  final MusicWork work;
  final String title;
  final double gutter;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = SongletColors.of(context);
    final art = MusicSongletArt.cover(work);
    return MusicTestId(
      'recent.${work.id}',
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: EdgeInsetsDirectional.fromSTEB(
            gutter,
            SongletSpace.x2,
            gutter - 4,
            SongletSpace.x2,
          ),
          child: Row(
            children: [
              SizedBox.square(
                dimension: 52,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: c.surfaceMuted,
                      image: art == null
                          ? null
                          : DecorationImage(
                              image: art,
                              fit: BoxFit.cover,
                              onError: (_, _) {},
                            ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: SongletType.body.copyWith(color: c.ink),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      [
                        work.recipient.isEmpty ? l10n.appTagline : work.recipient,
                        clockLabel(workDuration(work), l10n.localeName),
                      ].join(' · '),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: SongletType.caption.copyWith(
                        color: c.inkSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                size: 20,
                color: c.inkTertiary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The empty state of the list: one row that invites the first song.
class _EmptyRow extends StatelessWidget {
  const _EmptyRow({
    required this.title,
    required this.action,
    required this.onTap,
  });

  final String title;
  final String action;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = SongletColors.of(context);
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsetsDirectional.symmetric(vertical: 14),
        child: Row(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: c.surfaceMuted,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Icon(Icons.add_rounded, color: c.inkSecondary),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: SongletType.body.copyWith(color: c.ink)),
                  Text(
                    action,
                    style: SongletType.caption.copyWith(color: c.accent),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
