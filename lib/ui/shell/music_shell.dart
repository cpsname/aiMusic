import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../l10n/generated/app_localizations.dart';
import '../plates/music_booth_layout.dart';
import '../plates/music_test_id.dart';
import '../routing/music_navigation.dart';
import '../routing/music_routes.dart';

/// The shell: a floating dock over the canvas — home, the plaza of ideas, and
/// the collection — plus the round key that starts a song. Settings lives
/// behind the profile key on the home, not in the dock.
///
/// Compact widths get the dock; regular widths get the same sections stacked
/// as a margin rail.
class MusicShell extends StatelessWidget {
  const MusicShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  void _select(int index) =>
      shell.goBranch(index, initialLocation: index == shell.currentIndex);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final destinations = [
      (id: 'nav.create', label: l10n.navCreate, icon: Icons.brush_outlined),
      (id: 'nav.library', label: l10n.navLibrary, icon: Icons.library_music_outlined),
      (id: 'nav.settings', label: l10n.navSettings, icon: Icons.tune_outlined),
    ];
    // The dock's own three destinations: two of them are pages above the
    // sections, so they are pushed rather than switched.
    final dock = <({String id, String label, IconData icon, bool selected, VoidCallback onTap})>[
      (
        id: 'nav.create',
        label: l10n.navCreate,
        icon: Icons.home_outlined,
        selected: shell.currentIndex == 0,
        onTap: () => _select(0),
      ),
      (
        id: 'nav.plaza',
        label: l10n.inspirationHeader,
        icon: Icons.dashboard_customize_outlined,
        selected: false,
        onTap: () => context.open(const MusicPlazaRoute()),
      ),
      (
        id: 'nav.collection',
        label: l10n.navLibrary,
        icon: Icons.album_outlined,
        selected: false,
        onTap: () => context.open(const MusicCollectionRoute()),
      ),
    ];
    // Tab bar and rail are chrome: capped like UIKit's (chromeMaxTextScale).
    Widget chrome(Widget bar) => MediaQuery.withClampedTextScaling(
      maxScaleFactor: SongletType.chromeMaxTextScale,
      child: bar,
    );

    if (MusicWindowClass.of(context) == MusicWindowClass.regular) {
      return Scaffold(
        body: PaperBackground(
          child: SafeArea(
            child: Row(
              children: [
                chrome(
                  _MarginRail(
                    currentIndex: shell.currentIndex,
                    onSelected: _select,
                    destinations: destinations,
                  ),
                ),
                Expanded(child: shell),
              ],
            ),
          ),
        ),
      );
    }
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: PaperBackground(child: SafeArea(bottom: false, child: shell)),
      // A floating capsule over the canvas, with the round key that starts a
      // song beside it — the sections no longer sit in a bar on the edge.
      bottomNavigationBar: chrome(_FloatingDock(items: dock)),
    );
  }
}

/// Section folio: 01, 02, 03.
String _folio(int index) => (index + 1).toString().padLeft(2, '0');

/// The dock: a dark capsule with three destinations, and the round action that
/// opens the writing page.
class _FloatingDock extends StatelessWidget {
  const _FloatingDock({required this.items});

  final List<
    ({String id, String label, IconData icon, bool selected, VoidCallback onTap})
  >
  items;

  @override
  Widget build(BuildContext context) {
    final c = SongletColors.of(context);
    return SafeArea(
      top: false,
      minimum: const EdgeInsets.only(bottom: SongletSpace.x2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              color: c.surface,
              borderRadius: BorderRadius.circular(SongletRadius.pill),
              border: Border.all(color: c.hairline),
              boxShadow: [
                BoxShadow(
                  color: c.ink.withValues(alpha: 0.08),
                  blurRadius: 24,
                  offset: const Offset(0, 10),
                  spreadRadius: -6,
                ),
              ],
            ),
            child: Padding(
              padding: const EdgeInsetsDirectional.all(SongletSpace.x1),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (final item in items)
                    _DockItem(
                      id: item.id,
                      label: item.label,
                      icon: item.icon,
                      selected: item.selected,
                      onTap: item.onTap,
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(width: SongletSpace.x2),
          MusicTestId(
            'nav.newSong',
            child: Semantics(
              button: true,
              label: items.first.label,
              child: Material(
                color: c.accent,
                shape: const CircleBorder(),
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: () => context.open(const MusicComposeRoute()),
                  child: SizedBox.square(
                    dimension: 56,
                    child: Icon(
                      Icons.add_rounded,
                      color: c.onAccent,
                      size: 26,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// One section of the dock: its glyph and name, in a paper chip when current.
class _DockItem extends StatelessWidget {
  const _DockItem({
    required this.id,
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String id;
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = SongletColors.of(context);
    final fg = selected ? c.onAccent : c.inkSecondary;
    return MusicTestId(
      id,
      child: Semantics(
        button: true,
        selected: selected,
        label: label,
        excludeSemantics: true,
        child: Material(
          color: selected ? c.accent : Colors.transparent,
          borderRadius: BorderRadius.circular(SongletRadius.pill),
          child: InkWell(
            borderRadius: BorderRadius.circular(SongletRadius.pill),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsetsDirectional.symmetric(
                horizontal: SongletSpace.x3,
                vertical: SongletSpace.x2,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, size: SongletSize.iconMd, color: fg),
                  const SizedBox(height: 2),
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: SongletType.eyebrow.copyWith(
                      color: fg,
                      fontSize: 9.5,
                      letterSpacing: 0.4,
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

/// Regular widths: the same sections stacked along the leading margin.
class _MarginRail extends StatelessWidget {
  const _MarginRail({
    required this.currentIndex,
    required this.onSelected,
    required this.destinations,
  });

  final int currentIndex;
  final ValueChanged<int> onSelected;
  final List<({String id, String label, IconData icon})> destinations;

  @override
  Widget build(BuildContext context) {
    final c = SongletColors.of(context);
    return Container(
      width: 96,
      decoration: BoxDecoration(
        border: BorderDirectional(end: BorderSide(color: c.ink)),
      ),
      child: Column(
        children: [
          const Padding(
            padding: EdgeInsetsDirectional.symmetric(vertical: SongletSpace.x5),
            child: SongletMark(size: SongletSize.brandMark),
          ),
          Container(height: SongletSize.rule, color: c.hairline),
          for (var i = 0; i < destinations.length; i++)
            _RailTab(
              id: destinations[i].id,
              folio: _folio(i),
              label: destinations[i].label,
              selected: i == currentIndex,
              onTap: () => onSelected(i),
            ),
          const Spacer(),
        ],
      ),
    );
  }
}

class _RailTab extends StatelessWidget {
  const _RailTab({
    required this.id,
    required this.folio,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String id;
  final String folio;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = SongletColors.of(context);
    return MusicTestId(
      id,
      child: Semantics(
        button: true,
        selected: selected,
        label: label,
        excludeSemantics: true,
        child: Material(
          color: selected ? c.accent : Colors.transparent,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsetsDirectional.symmetric(
                vertical: SongletSpace.x3,
              ),
              child: Column(
                children: [
                  Text(
                    folio,
                    style: SongletType.folio.copyWith(
                      color: selected ? c.onAccent : c.inkTertiary,
                      fontSize: 10,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    label,
                    textAlign: TextAlign.center,
                    style: SongletType.eyebrow.copyWith(
                      color: selected ? c.onAccent : c.inkTertiary,
                      fontSize: 9.5,
                      letterSpacing: 0.8,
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
