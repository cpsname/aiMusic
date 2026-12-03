import 'package:flutter/material.dart';
import 'package:ui_kit/ui_kit.dart';

import 'music_settings_page.dart';

/// Settings as a drawer rather than a page: it rises from the bottom over
/// whatever you were doing, and closes back onto it. The full page still exists
/// for deep links (`/settings`); from the app itself, the avatar opens this.
Future<void> showSettingsSheet(BuildContext context) {
  final height = MediaQuery.sizeOf(context).height;
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useRootNavigator: true,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) => Padding(
      padding: EdgeInsetsDirectional.only(top: height * 0.08),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: SongletColors.of(sheetContext).canvas,
          borderRadius: const BorderRadius.vertical(
            top: Radius.circular(SongletRadius.sheet),
          ),
        ),
        child: const ClipRRect(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(SongletRadius.sheet),
          ),
          child: MusicSettingsPage(inSheet: true),
        ),
      ),
    ),
  );
}
