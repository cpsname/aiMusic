import 'package:commerce_kit/commerce_kit.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:infra_core/infra_core.dart';
import 'package:intl/intl.dart';
import 'package:songlet_kit/songlet_kit.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../l10n/generated/app_localizations.dart';
import '../../l10n/music_ui_locale.dart';
import '../plates/music_appearance.dart';
import '../plates/music_external_links.dart';
import '../plates/music_messages.dart';
import '../plates/music_booth_layout.dart';
import '../plates/music_test_id.dart';
import '../studio/music_create_labels.dart';
import '../routing/music_navigation.dart';
import '../routing/music_routes.dart';
import 'music_ui_language_sheet.dart';

/// P14 — settings (no prototype; composed from the design system, ADR-0009):
/// the profile (credits and the account ID, with a copy button),
/// upgrade, interface and default lyrics
/// languages, "About generation" (App Review
/// 5.1.2(i), PRD §9.4) and the legal links.
class MusicSettingsPage extends ConsumerWidget {
  const MusicSettingsPage({super.key, this.inSheet = false});

  /// True when the page is drawn inside the drawer: the head then offers a
  /// close key and the body drops its own top inset.
  final bool inSheet;

  Future<void> _pickLanguage(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final current = ref.read(lyricLanguagePreferenceProvider);
    final picked = await showModalBottomSheet<({MusicLyricLanguage? language})>(
      context: context,
      isScrollControlled: true,
      useRootNavigator: true,
      builder: (context) => SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight:
                MediaQuery.sizeOf(context).height *
                SongletSize.pickerSheetFactor,
          ),
          child: ListView(
            shrinkWrap: true,
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: SongletSpace.gutter,
            ),
            children: [
              OptionRow(
                title: l10n.settingsLyricsLanguageAuto,
                dense: true,
                selected: current == null,
                onTap: () => Navigator.pop(context, (language: null)),
              ),
              for (final language in MusicLyricLanguage.values)
                OptionRow(
                  title: languageName(l10n, language),
                  dense: true,
                  selected: current == language,
                  onTap: () => Navigator.pop(context, (language: language)),
                ),
            ],
          ),
        ),
      ),
    );
    if (picked != null) {
      await ref
          .read(lyricLanguagePreferenceProvider.notifier)
          .set(picked.language);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = SongletColors.of(context);
    final language = ref.watch(lyricLanguagePreferenceProvider);
    final uiPreference = ref.watch(uiLanguagePreferenceProvider);
    final uiLocale = ref.watch(uiLocaleProvider);
    final version = ref.watch(deviceProfileProvider).value?.appVersion ?? '';
    final legal = effectiveLegalInfo(
      server: ref.watch(legalInfoProvider),
      env: ref.watch(envConfigProvider),
    );
    void open(String url) =>
        openExternalUrl(context, url, errorMessage: l10n.commonLinkError);

    return Scaffold(
      body: MusicBoothFrame(
        header: inSheet
            ? Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.settingsTitle,
                      style: SongletType.largeTitle.copyWith(color: c.ink),
                    ),
                  ),
                  MusicTestId(
                    'settings.close',
                    child: IconButton.filled(
                      onPressed: () => Navigator.of(context).maybePop(),
                      icon: const Icon(Icons.close_rounded),
                      style: IconButton.styleFrom(
                        backgroundColor: c.ink,
                        foregroundColor: c.surface,
                      ),
                    ),
                  ),
                ],
              )
            : BrandHeader(title: l10n.settingsTitle),
        children: [
          const _ProfileGroup(),
          const SizedBox(height: SongletSpace.x6),
          MusicTestId(
            'settings.upgrade',
            child: ObsButton(
              label: l10n.settingsUpgrade,
              icon: Icons.arrow_outward_rounded,
              onPressed: () => context.openPaywall(MusicPaywallReason.upgrade),
            ),
          ),
          const SizedBox(height: SongletSpace.x6),
          SettingsGroup(
            index: '02',
            title: l10n.settingsSectionAppearance,
            children: [
              Padding(
                padding: const EdgeInsetsDirectional.symmetric(vertical: 12),
                child: Row(
                  children: [
                    for (final mode in MusicAppearance.values)
                      Expanded(
                        child: Padding(
                          padding: EdgeInsetsDirectional.only(
                            end: mode == MusicAppearance.values.last ? 0 : 8,
                          ),
                          child: _AppearanceOption(
                            mode: mode,
                            selected:
                                ref.watch(appearancePreferenceProvider) ==
                                mode,
                            onTap: () => ref
                                .read(appearancePreferenceProvider.notifier)
                                .select(mode),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: SongletSpace.x6),
          SettingsGroup(
            index: '03',
            title: l10n.settingsSectionLanguage,
            children: [
              MusicTestId(
                'settings.uiLanguage',
                child: SettingsRow(
                  icon: Icons.language_rounded,
                  title: l10n.settingsAppLanguage,
                  value: uiPreference == null
                      ? l10n.settingsLanguageSystemValue(
                          uiLanguageName(uiLocale),
                        )
                      : uiLanguageName(uiPreference),
                  onTap: () => showModalBottomSheet<void>(
                    context: context,
                    isScrollControlled: true,
                    useRootNavigator: true,
                    builder: (_) => const UiLanguageSheet(),
                  ),
                ),
              ),
              MusicTestId(
                'settings.language',
                child: SettingsRow(
                  icon: Icons.translate_rounded,
                  title: l10n.settingsLyricsLanguage,
                  subtitle: l10n.settingsLyricsLanguageHint,
                  value: language == null
                      ? l10n.settingsLyricsLanguageAuto
                      : languageName(l10n, language),
                  onTap: () => _pickLanguage(context, ref),
                ),
              ),
            ],
          ),
          const SizedBox(height: SongletSpace.x6),
          SettingsGroup(
            index: '04',
            title: l10n.settingsSectionAbout,
            children: [
              MusicTestId(
                'settings.about',
                child: SettingsRow(
                  icon: Icons.auto_awesome_outlined,
                  title: l10n.aboutTitle,
                  onTap: () => context.open(const MusicAboutRoute()),
                ),
              ),
              if (legal.termsUrl case final url? when url.isNotEmpty)
                SettingsRow(
                  icon: Icons.description_outlined,
                  title: l10n.settingsTerms,
                  onTap: () => open(url),
                ),
              if (legal.privacyUrl case final url? when url.isNotEmpty)
                SettingsRow(
                  icon: Icons.privacy_tip_outlined,
                  title: l10n.settingsPrivacy,
                  onTap: () => open(url),
                ),
            ],
          ),
          // DEV debug builds only: `devKeychainResetAvailable` is a
          // compile-time constant, so elsewhere this entry is not built at all.
          if (devKeychainResetAvailable) ...[
            const SizedBox(height: SongletSpace.x6),
            const _DevTools(),
          ],
          if (version.isNotEmpty) ...[
            const SizedBox(height: SongletSpace.x6),
            Text(
              l10n.settingsVersion(version),
              textAlign: TextAlign.center,
              style: SongletType.footnote.copyWith(color: c.inkSecondary),
            ),
          ],
        ],
      ),
    );
  }
}

/// One of the three appearance choices: a glyph, the name, and an accent edge
/// when it is the one in force.
class _AppearanceOption extends StatelessWidget {
  const _AppearanceOption({
    required this.mode,
    required this.selected,
    required this.onTap,
  });

  final MusicAppearance mode;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = SongletColors.of(context);
    final label = switch (mode) {
      MusicAppearance.white => l10n.appearanceLight,
      MusicAppearance.black => l10n.appearanceDark,
      MusicAppearance.clay => l10n.appearanceClay,
    };
    final icon = switch (mode) {
      MusicAppearance.white => Icons.light_mode_rounded,
      MusicAppearance.black => Icons.dark_mode_rounded,
      MusicAppearance.clay => Icons.palette_outlined,
    };
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? c.accentSoft : c.surfaceMuted,
        borderRadius: BorderRadius.circular(SongletRadius.control),
        child: InkWell(
          borderRadius: BorderRadius.circular(SongletRadius.control),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsetsDirectional.symmetric(vertical: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(SongletRadius.control),
              border: Border.all(
                color: selected ? c.accent : c.hairline,
                width: selected ? 1.5 : 1,
              ),
            ),
            child: Column(
              children: [
                Icon(icon, size: 20, color: selected ? c.accent : c.inkSecondary),
                const SizedBox(height: 4),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: SongletType.caption.copyWith(
                    color: selected ? c.accent : c.inkSecondary,
                    fontWeight: FontWeight.w600,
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

/// Profile: the account's credits (`credits_available`, server truth — "—"
/// while unknown) and its account ID, the UUID of the device session (`abid`,
/// also StoreKit's `appAccountToken`), shown in full with a one-tap copy for
/// support requests.
class _ProfileGroup extends ConsumerWidget {
  const _ProfileGroup();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final credits = ref.watch(musicEntitlementProvider).value?.creditsAvailable;
    final accountId = ref.watch(appAccountTokenProvider);
    Future<void> copy(String id) async {
      await Clipboard.setData(ClipboardData(text: id));
      ref.read(messageControllerProvider).success(l10n.commonCopied);
    }

    return SettingsGroup(
      index: '01',
      title: l10n.settingsSectionProfile,
      children: [
        MusicTestId(
          'settings.credits',
          child: SettingsRow(
            icon: Icons.toll_outlined,
            title: l10n.settingsCredits,
            value: credits == null
                ? '—'
                : NumberFormat.decimalPattern(l10n.localeName).format(credits),
          ),
        ),
        MusicTestId(
          'settings.accountId',
          child: SettingsRow(
            icon: Icons.badge_outlined,
            title: l10n.settingsAccountId,
            subtitle: accountId ?? '—',
            onTap: accountId == null ? null : () => copy(accountId),
            trailing: accountId == null
                ? null
                : MusicTestId(
                    'settings.copyAccountId',
                    child: IconButton(
                      tooltip: l10n.settingsCopyAccountId,
                      icon: const Icon(Icons.copy_rounded),
                      onPressed: () => copy(accountId),
                    ),
                  ),
          ),
        ),
      ],
    );
  }
}

/// DEV-only tools (built only when [devKeychainResetAvailable]): deleting the
/// app's Keychain keys, behind an explicit confirmation.
class _DevTools extends ConsumerWidget {
  const _DevTools();

  Future<void> _resetKeychain(BuildContext context, WidgetRef ref) async {
    final reset = ref.read(devKeychainResetProvider);
    if (reset == null) return;
    final l10n = AppLocalizations.of(context);
    final c = SongletColors.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.devKeychainResetConfirmTitle),
        content: Text(l10n.devKeychainResetConfirmBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.commonCancel),
          ),
          MusicTestId(
            'settings.dev.keychainReset.confirm',
            child: TextButton(
              onPressed: () => Navigator.pop(context, true),
              style: TextButton.styleFrom(foregroundColor: c.danger),
              child: Text(l10n.commonDelete),
            ),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    final messages = ref.read(messageControllerProvider);
    try {
      await reset.run();
      messages.success(l10n.devKeychainResetDone);
    } on Object catch (error, stackTrace) {
      final failure = ref.read(errorHandlerProvider).handle(error, stackTrace);
      messages.show(failureMessage(l10n, failure));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (ref.watch(devKeychainResetProvider) == null) {
      return const SizedBox.shrink();
    }
    final l10n = AppLocalizations.of(context);
    return SettingsGroup(
      title: l10n.devSectionTitle,
      children: [
        MusicTestId(
          'settings.dev.keychainReset',
          child: SettingsRow(
            icon: Icons.key_off_outlined,
            title: l10n.devKeychainReset,
            subtitle: l10n.devKeychainResetHint,
            destructive: true,
            onTap: () => _resetKeychain(context, ref),
          ),
        ),
      ],
    );
  }
}
