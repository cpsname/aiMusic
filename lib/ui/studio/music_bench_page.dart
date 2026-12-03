import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:songlet_kit/songlet_kit.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../l10n/generated/app_localizations.dart';
import '../plates/music_booth_layout.dart';
import '../plates/music_test_id.dart';
import '../routing/music_navigation.dart';
import '../routing/music_routes.dart';
import 'music_create_labels.dart';

/// Step two of the create flow: the workbench.
///
/// Three ingredients are laid out as slots — who it is for, the mood, something
/// remembered — and each is filled from the deck under it. The writing page
/// then only has the sound and the action left. Nothing here is a form row: the
/// slots are the page.
class MusicBenchPage extends ConsumerStatefulWidget {
  const MusicBenchPage({super.key});

  @override
  ConsumerState<MusicBenchPage> createState() => _BenchState();
}

class _BenchState extends ConsumerState<MusicBenchPage> {
  /// Which slot the deck below is filling.
  int _slot = 0;

  final _who = TextEditingController();
  final _memory = TextEditingController();

  @override
  void initState() {
    super.initState();
    final draft = ref.read(creationDraftProvider).draft;
    _who.text = draft?.recipient ?? '';
    _memory.text = draft?.keywords.isEmpty ?? true ? '' : draft!.keywords.first;
  }

  @override
  void dispose() {
    _who.dispose();
    _memory.dispose();
    super.dispose();
  }

  void _writeWho(String value) => ref
      .read(creationDraftProvider.notifier)
      .update((d) => d.copyWith(recipient: value));

  void _writeMemory(String value) => ref
      .read(creationDraftProvider.notifier)
      .update((d) => d.copyWith(keywords: value.isEmpty ? [] : [value]));

  void _writeGenre(String genre) => ref
      .read(creationDraftProvider.notifier)
      .update((d) => d.copyWith(genre: genre));

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = SongletColors.of(context);
    final draft = ref.watch(creationDraftProvider).draft;
    final gutter = MusicWindowClass.of(context) == MusicWindowClass.regular
        ? pageGutter(context)
        : SongletSpace.gutterDense;
    final genre = draft?.genre;
    final occasion = draft?.occasion;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: EdgeInsetsDirectional.fromSTEB(
            gutter,
            SongletSpace.x2,
            gutter,
            SongletSpace.x10,
          ),
          children: [
            Row(
              children: [
                MusicTestId(
                  'bench.back',
                  child: IconButton(
                    onPressed: () => Navigator.of(context).maybePop(),
                    icon: const Icon(Icons.arrow_back_rounded),
                  ),
                ),
                const Spacer(),
                Text(
                  l10n.benchStep.toUpperCase(),
                  style: SongletType.eyebrow.copyWith(color: c.inkTertiary),
                ),
              ],
            ),
            const SizedBox(height: SongletSpace.x2),
            Text(
              l10n.benchTitle,
              style: SongletType.largeTitle.copyWith(color: c.ink),
            ),
            if (occasion != null) ...[
              const SizedBox(height: 6),
              Text(
                occasionName(l10n, occasion),
                style: SongletType.eyebrow.copyWith(color: c.accent),
              ),
            ],
            const SizedBox(height: SongletSpace.x5),

            // The three slots, laid out as physical trays.
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: _Slot(
                    label: l10n.benchWho,
                    active: _slot == 0,
                    onTap: () => setState(() => _slot = 0),
                    child: Theme(
                      data: Theme.of(context).copyWith(
                        inputDecorationTheme: const InputDecorationTheme(
                          filled: false,
                          isDense: true,
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          contentPadding: EdgeInsets.zero,
                        ),
                      ),
                      child: TextField(
                        controller: _who,
                        onChanged: _writeWho,
                        textCapitalization: TextCapitalization.words,
                        style: SongletType.title3.copyWith(color: c.ink),
                        decoration: InputDecoration(
                          isDense: true,
                          filled: false,
                          contentPadding: EdgeInsets.zero,
                          border: InputBorder.none,
                          hintText: l10n.benchEmpty,
                          hintStyle: SongletType.eyebrow.copyWith(
                            color: c.inkTertiary,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: SongletSpace.x2),
                Expanded(
                  child: _Slot(
                    label: l10n.benchMood,
                    active: _slot == 1,
                    onTap: () => setState(() => _slot = 1),
                    child: Text(
                      genre == null ? l10n.benchEmpty : genreName(l10n, genre),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: SongletType.title3.copyWith(
                        color: genre == null ? c.inkTertiary : c.ink,
                        fontSize: 15,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: SongletSpace.x2),
                Expanded(
                  child: _Slot(
                    label: l10n.benchMemory,
                    active: _slot == 2,
                    onTap: () => setState(() => _slot = 2),
                    child: Theme(
                      data: Theme.of(context).copyWith(
                        inputDecorationTheme: const InputDecorationTheme(
                          filled: false,
                          isDense: true,
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          contentPadding: EdgeInsets.zero,
                        ),
                      ),
                      child: TextField(
                        controller: _memory,
                        onChanged: _writeMemory,
                        style: SongletType.title3.copyWith(
                          color: c.ink,
                          fontSize: 15,
                        ),
                        decoration: InputDecoration(
                          isDense: true,
                          filled: false,
                          contentPadding: EdgeInsets.zero,
                          border: InputBorder.none,
                          hintText: l10n.benchEmpty,
                          hintStyle: SongletType.eyebrow.copyWith(
                            color: c.inkTertiary,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: SongletSpace.x5),

            // The mood deck: the app's own genre vocabulary, as chips.
            Text(
              l10n.benchMood,
              style: SongletType.title2.copyWith(color: c.ink),
            ),
            const SizedBox(height: SongletSpace.x3),
            Wrap(
              spacing: SongletSpace.x2,
              runSpacing: SongletSpace.x2,
              children: [
                for (final g in MusicGenre.values)
                  _Chip(
                    label: genreName(l10n, g.label),
                    selected: genre == g.label,
                    onTap: () => _writeGenre(g.label),
                  ),
              ],
            ),
            const SizedBox(height: SongletSpace.x5),

            // The song taking shape: the three ingredients read back, once there
            // is something to read.
            if (_who.text.isNotEmpty ||
                genre != null ||
                _memory.text.isNotEmpty) ...[
              Container(
              padding: const EdgeInsetsDirectional.all(SongletSpace.x4),
              decoration: BoxDecoration(
                color: c.ink,
                borderRadius: BorderRadius.circular(SongletRadius.card),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    occasion == null
                        ? l10n.benchTitle.toUpperCase()
                        : occasionName(l10n, occasion).toUpperCase(),
                    style: SongletType.eyebrow.copyWith(
                      color: c.highlight,
                      fontSize: 9,
                    ),
                  ),
                  const SizedBox(height: SongletSpace.x2),
                  Text(
                    _who.text.isEmpty
                        ? (occasion == null
                              ? l10n.benchTitle
                              : occasionName(l10n, occasion))
                        : _who.text,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: SongletType.title1.copyWith(
                      color: c.surface,
                      fontSize: 26,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    [
                      if (genre != null) genreName(l10n, genre),
                      if (_memory.text.isNotEmpty) _memory.text,
                    ].join('  ·  '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: SongletType.eyebrow.copyWith(
                      color: c.surface.withValues(alpha: 0.72),
                      fontSize: 9.5,
                    ),
                  ),
                ],
              ),
            ),
            ] else
              const SizedBox(height: SongletSpace.x2),
            const SizedBox(height: SongletSpace.x5),

            ObsButton(
              label: l10n.benchNext,
              icon: Icons.arrow_forward_rounded,
              onPressed: () {
                FocusScope.of(context).unfocus();
                context.open(const MusicComposeRoute());
              },
            ),
          ],
        ),
      ),
    );
  }
}

/// One ingredient tray: label at the top, the value under it. The active tray
/// is the one the deck is filling.
class _Slot extends StatelessWidget {
  const _Slot({
    required this.label,
    required this.active,
    required this.onTap,
    required this.child,
  });

  final String label;
  final bool active;
  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = SongletColors.of(context);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 104,
        padding: const EdgeInsetsDirectional.all(SongletSpace.x3),
        decoration: BoxDecoration(
          color: active ? c.surfaceRaised : c.surface,
          borderRadius: BorderRadius.circular(SongletRadius.control),
          border: Border.all(
            color: active ? c.ink : c.hairline,
            width: active ? 1.5 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label.toUpperCase(),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: SongletType.eyebrow.copyWith(
                color: c.inkTertiary,
                fontSize: 8,
              ),
            ),
            const Spacer(),
            child,
          ],
        ),
      ),
    );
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
      color: selected ? c.ink : c.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(SongletRadius.pill),
        side: BorderSide(color: selected ? c.ink : c.hairline),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(SongletRadius.pill),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: SongletSpace.x3,
            vertical: SongletSpace.x2,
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


