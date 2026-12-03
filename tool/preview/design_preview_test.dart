import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:songlet_kit/songlet_kit.dart';

import '../../test/pages/page_goldens_test.dart' show pageCases;
import '../../test/support/music_harness.dart';

/// Renders every prototype page to a PNG so the interface can be audited on a
/// host without the iOS fonts. Run with:
///
///     flutter test tool/preview/design_preview_test.dart --update-goldens
///
/// The images land next to this file in `design-preview/`.
void main() {
  setUp(mockNativeChannels);

  for (final page in pageCases) {
    testWidgets('${page.id} preview', (tester) async {
      final env = MusicTestEnv();
      page.setup?.call(env);
      await pumpRoute(
        tester,
        page.location,
        env: env,
        overrides: page.overrides,
        device: page.device ?? MusicTestDevice.iPhone17Pro,
      );
      await page.prepare?.call(tester);
      await settleFrames(tester);
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('design-preview/${page.id}.png'),
      );
    });
  }

  // Pages added after the prototype set have no PageCase; render them here.
  testWidgets('P31 lyrics preview', (tester) async {
    final env = MusicTestEnv()
      ..addWork(sampleClip(id: 'song-1', model: MusicSongModel.fullSong));
    await pumpRoute(tester, '/library/works/song-1/lyrics', env: env);
    await settleFrames(tester);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('design-preview/P31-lyrics.png'),
    );
  });

  testWidgets('P32 compose preview', (tester) async {
    await pumpRoute(tester, '/create/compose', env: MusicTestEnv());
    await settleFrames(tester);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('design-preview/P32-compose.png'),
    );
  });

  testWidgets('P33 plaza preview', (tester) async {
    await pumpRoute(tester, '/plaza', env: MusicTestEnv());
    await settleFrames(tester);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('design-preview/P33-plaza.png'),
    );
  });

  testWidgets('P35 bench preview', (tester) async {
    final env = MusicTestEnv();
    await pumpRoute(tester, '/create/bench', env: env);
    await settleFrames(tester);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('design-preview/P35-bench.png'),
    );
  });

  // Chinese captures: the product ships zh first, and the look has to be
  // judged in the language it will be read in.
  testWidgets('P01 zh preview', (tester) async {
    await pumpRoute(
      tester,
      '/create',
      env: MusicTestEnv(),
      locale: const Locale('zh'),
    );
    await settleFrames(tester);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('design-preview/P01-zh.png'),
    );
  });

  testWidgets('P12 zh preview', (tester) async {
    final env = MusicTestEnv()
      ..addWork(sampleClip(id: 'clip-1'))
      ..addWork(sampleClip(id: 'song-1', model: MusicSongModel.fullSong));
    await pumpRoute(tester, '/library', env: env, locale: const Locale('zh'));
    await settleFrames(tester);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('design-preview/P12-zh.png'),
    );
  });

  // Dark runs: the appearance preference under `ThemeMode.system`, driven by
  // the platform brightness the harness sets.
  testWidgets('P01 zh dark preview', (tester) async {
    await pumpRoute(
      tester,
      '/create',
      env: MusicTestEnv(),
      locale: const Locale('zh'),
      brightness: Brightness.dark,
    );
    await settleFrames(tester);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('design-preview/P01-zh-dark.png'),
    );
  });

  testWidgets('P30 zh dark preview', (tester) async {
    await pumpRoute(
      tester,
      '/settings',
      env: MusicTestEnv(),
      locale: const Locale('zh'),
      brightness: Brightness.dark,
    );
    await settleFrames(tester);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('design-preview/P30-zh-dark.png'),
    );
  });

  testWidgets('P34 collection preview', (tester) async {
    final env = MusicTestEnv()
      ..addWork(sampleClip(id: 'clip-1'))
      ..addWork(sampleClip(id: 'song-1', model: MusicSongModel.fullSong));
    await pumpRoute(tester, '/collection', env: env);
    await settleFrames(tester);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('design-preview/P34-collection.png'),
    );
  });
}
