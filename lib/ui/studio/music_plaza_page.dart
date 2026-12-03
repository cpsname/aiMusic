import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:songlet_kit/songlet_kit.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../l10n/generated/app_localizations.dart';
import '../../l10n/music_ui_locale.dart';
import '../plates/music_art.dart';
import '../plates/music_booth_layout.dart';
import '../plates/music_test_id.dart';
import '../routing/music_navigation.dart';
import '../routing/music_routes.dart';
import 'music_create_labels.dart';
import 'music_inspiration_labels.dart';

/// An occasion wire (`birthday`) as the localized name.
String _occasionName(AppLocalizations l10n, String wire) =>
    occasionName(l10n, MusicOccasion.fromWire(wire));

/// The plaza: every idea as a card you can browse, filter and start from.
///
/// A page of its own rather than a strip on the home — the home answers "what
/// do I do now", the plaza answers "what could I make".
class MusicPlazaPage extends ConsumerStatefulWidget {
  const MusicPlazaPage({super.key});

  @override
  ConsumerState<MusicPlazaPage> createState() => _PlazaState();
}

class _PlazaState extends ConsumerState<MusicPlazaPage> {
  String _filter = 'all';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = SongletColors.of(context);
    final ideas = ref.watch(ideasProvider);
    final gutter = MusicWindowClass.of(context) == MusicWindowClass.regular
        ? pageGutter(context)
        : SongletSpace.gutterDense;
    final occasions = <String>{};
    for (final idea in ideas) {
      final wire = idea.inspiration?.occasionWire;
      if (wire != null) occasions.add(wire);
    }
    final sortedOccasions = occasions.toList()..sort();
    final shown = _filter == 'all'
        ? ideas
        : ideas.where((i) => i.inspiration?.occasionWire == _filter).toList();

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsetsDirectional.fromSTEB(
                  gutter,
                  SongletSpace.x3,
                  gutter,
                  SongletSpace.x2,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            l10n.inspirationHeader,
                            style: SongletType.masthead.copyWith(color: c.ink),
                          ),
                        ),
                        MusicTestId(
                          'plaza.close',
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
                    const SizedBox(height: SongletSpace.x3),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          _Chip(
                            label: l10n.libraryFilterAll,
                            selected: _filter == 'all',
                            onTap: () => setState(() => _filter = 'all'),
                          ),
                          for (final wire in sortedOccasions)
                            Padding(
                              padding: const EdgeInsetsDirectional.only(
                                start: SongletSpace.x2,
                              ),
                              child: _Chip(
                                label: _occasionName(l10n, wire),
                                selected: _filter == wire,
                                onTap: () =>
                                    setState(() => _filter = wire),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: EdgeInsetsDirectional.fromSTEB(
                gutter,
                SongletSpace.x3,
                gutter,
                SongletSpace.x10,
              ),
              sliver: SliverGrid.builder(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: SongletSpace.x3,
                  crossAxisSpacing: SongletSpace.x3,
                  childAspectRatio: 0.78,
                ),
                itemCount: shown.length,
                itemBuilder: (context, i) {
                  final idea = shown[i];
                  return _PlazaCard(
                    key: ValueKey('plaza.${idea.slug}'),
                    idea: idea,
                    name: ideaName(context, idea),
                    style: ideaStyle(context, idea),
                    onTap: () => _start(idea),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _start(MusicIdea idea) async {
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
    if (!mounted) return;
    // Step two of the flow: the workbench, where the ingredients are laid out.
    context.open(const MusicBenchRoute());
  }
}

class _Chip extends StatelessWidget {
  const _Chip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = SongletColors.of(context);
    return Material(
      color: selected ? c.ink : Colors.transparent,
      borderRadius: BorderRadius.circular(SongletRadius.pill),
      child: InkWell(
        borderRadius: BorderRadius.circular(SongletRadius.pill),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: SongletSpace.x3,
            vertical: SongletSpace.x2,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(SongletRadius.pill),
            border: Border.all(color: c.ink, width: 1.5),
          ),
          child: Text(
            label,
            style: SongletType.eyebrow.copyWith(
              color: selected ? c.surface : c.ink,
              fontSize: 11,
            ),
          ),
        ),
      ),
    );
  }
}

/// One idea on the plaza: the photo, the name, and the style printed under it.
class _PlazaCard extends StatelessWidget {
  const _PlazaCard({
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
      'plaza.card.${idea.slug}',
      child: Material(
        color: c.surface,
        borderRadius: BorderRadius.circular(SongletRadius.card),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(SongletRadius.card),
              border: Border.all(color: c.ink, width: 1.5),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      DecoratedBox(
                        decoration: BoxDecoration(
                          color: c.accentSoft,
                          image: DecorationImage(
                            image: art,
                            fit: BoxFit.cover,
                            onError: (_, _) {},
                          ),
                        ),
                      ),
                      Align(
                        alignment: AlignmentDirectional.topEnd,
                        child: Padding(
                          padding: const EdgeInsetsDirectional.all(
                            SongletSpace.x2,
                          ),
                          child: Container(
                            width: 28,
                            height: 28,
                            decoration: BoxDecoration(
                              color: c.highlight,
                              shape: BoxShape.circle,
                              border: Border.all(color: c.ink, width: 1.5),
                            ),
                            child: Icon(
                              Icons.add_rounded,
                              size: 16,
                              color: c.onHighlight,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(
                    SongletSpace.x3,
                    SongletSpace.x2,
                    SongletSpace.x3,
                    SongletSpace.x3,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: SongletType.title3.copyWith(
                          color: c.ink,
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        style,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: SongletType.eyebrow.copyWith(
                          color: c.inkSecondary,
                          fontSize: 9,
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
    );
  }
}
