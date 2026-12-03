import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:songlet_kit/songlet_kit.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../l10n/generated/app_localizations.dart';
import '../plates/music_art.dart';
import '../plates/music_booth_layout.dart';
import '../plates/music_test_id.dart';
import '../player/music_lyrics_model.dart';
import '../player/music_work_title.dart';
import '../routing/music_navigation.dart';
import '../routing/music_routes.dart';

/// The collection: how much you have made, in numbers, and every song under it.
///
/// A dashboard rather than a list — the library index is still there for
/// filtering by occasion; this page answers "what have I made at all".
class MusicCollectionPage extends ConsumerWidget {
  const MusicCollectionPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = SongletColors.of(context);
    final library = ref.watch(libraryProvider);
    final gutter = MusicWindowClass.of(context) == MusicWindowClass.regular
        ? pageGutter(context)
        : SongletSpace.gutterDense;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: library.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, _) => Center(
            child: Text(l10n.libraryEmpty, style: SongletType.title3),
          ),
          data: (works) {
            final seconds = works.fold<int>(
              0,
              (sum, w) => sum + workDuration(w).round(),
            );
            final occasions = {
              for (final w in works) w.occasion,
            }.length;
            final days = _LastSevenDays(works);
            return ListView(
              padding: EdgeInsetsDirectional.fromSTEB(
                gutter,
                SongletSpace.x3,
                gutter,
                SongletSpace.x10,
              ),
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.navLibrary,
                        style: SongletType.masthead.copyWith(color: c.ink),
                      ),
                    ),
                    MusicTestId(
                      'collection.close',
                      child: IconButton.filledTonal(
                        onPressed: () => Navigator.of(context).maybePop(),
                        icon: const Icon(Icons.close_rounded),
                        style: IconButton.styleFrom(
                          backgroundColor: c.ink,
                          foregroundColor: c.surface,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: SongletSpace.x4),

                // The two figures that matter, on one dark plate.
                Container(
                  padding: const EdgeInsetsDirectional.all(SongletSpace.x4),
                  decoration: BoxDecoration(
                    color: c.ink,
                    borderRadius: BorderRadius.circular(SongletRadius.card),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.library_music_outlined,
                            size: 16,
                            color: c.highlight,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            '${works.length}',
                            style: SongletType.numeral.copyWith(
                              color: c.highlight,
                              fontSize: 46,
                            ),
                          ),
                          const Spacer(),
                          Icon(
                            Icons.local_fire_department_outlined,
                            size: 16,
                            color: c.surface.withValues(alpha: 0.8),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            clockLabel(seconds.toDouble(), l10n.localeName),
                            style: SongletType.title2.copyWith(
                              color: c.surface,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: SongletSpace.x3),
                      Row(
                        children: [
                          for (final day in days)
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsetsDirectional.only(
                                  end: 4,
                                ),
                                child: Column(
                                  children: [
                                    Container(
                                      height: 8.0 + day.count * 14,
                                      decoration: BoxDecoration(
                                        color: day.count == 0
                                            ? c.surface.withValues(alpha: 0.15)
                                            : c.highlight,
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: SongletSpace.x3),
                Row(
                  children: [
                    Expanded(
                      child: _Tile(
                        value: '$occasions',
                        icon: Icons.local_florist_outlined,
                        background: c.surface,
                      ),
                    ),
                    const SizedBox(width: SongletSpace.x3),
                    Expanded(
                      child: _Tile(
                        value: '${works.where((w) => w.isReady).length}',
                        icon: Icons.check_circle_outline,
                        background: c.highlightSoft,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: SongletSpace.x5),
                for (final work in works)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(
                      bottom: SongletSpace.x2,
                    ),
                    child: _SongRow(
                      work: work,
                      title: workTitle(l10n, work),
                      onTap: () => context.open(
                        work.isReady
                            ? playerRouteFor(work)
                            : MusicWorkRoute(work.id),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// Counts of the works made on each of the last seven days.
List<({int count})> _LastSevenDays(List<MusicWork> works) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  return [
    for (var i = 6; i >= 0; i--)
      (
        count: works
            .where((w) {
              final d = w.createdAt.toLocal();
              return DateTime(d.year, d.month, d.day) ==
                  today.subtract(Duration(days: i));
            })
            .length,
      ),
  ];
}

class _Tile extends StatelessWidget {
  const _Tile({
    required this.value,
    required this.icon,
    required this.background,
  });

  final String value;
  final IconData icon;
  final Color background;

  @override
  Widget build(BuildContext context) {
    final c = SongletColors.of(context);
    return Container(
      height: 98,
      padding: const EdgeInsetsDirectional.all(SongletSpace.x3),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(SongletRadius.card),
        border: Border.all(color: c.ink, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Icon(icon, size: 16, color: c.inkSecondary),
          Text(value, style: SongletType.numeral.copyWith(color: c.ink)),
        ],
      ),
    );
  }
}

class _SongRow extends StatelessWidget {
  const _SongRow({
    required this.work,
    required this.title,
    required this.onTap,
  });

  final MusicWork work;
  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = SongletColors.of(context);
    final art = MusicSongletArt.cover(work);
    return MusicTestId(
      'collection.work.${work.id}',
      child: Material(
        color: c.surface,
        borderRadius: BorderRadius.circular(SongletRadius.card),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsetsDirectional.all(SongletSpace.x2),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(SongletRadius.card),
              border: Border.all(color: c.ink, width: 1.5),
            ),
            child: Row(
              children: [
                SizedBox.square(
                  dimension: 44,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(SongletRadius.thumb),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: c.accentSoft,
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
                const SizedBox(width: SongletSpace.x3),
                Expanded(
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: SongletType.title3.copyWith(
                      color: c.ink,
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                Text(
                  clockLabel(
                    workDuration(work),
                    AppLocalizations.of(context).localeName,
                  ),
                  style: SongletType.folio.copyWith(
                    color: c.inkSecondary,
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
