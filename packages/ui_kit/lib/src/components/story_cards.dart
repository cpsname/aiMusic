import 'package:flutter/material.dart';

import '../obs_button.dart';
import '../tokens/songlet_colors.dart';
import '../tokens/songlet_metrics.dart';
import '../tokens/songlet_type.dart';
import 'songlet_mark.dart';
import 'surface_card.dart';

/// Icon + title + body card (docs/ui P15).
class FeatureCard extends StatelessWidget {
  const FeatureCard({
    super.key,
    required this.icon,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final c = SongletColors.of(context);
    return SurfaceCard(
      child: MergeSemantics(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: SongletSize.thumbnail,
              child: Icon(
                icon,
                color: c.accent,
                size: SongletSize.iconXl + SongletSpace.x3,
              ),
            ),
            const SizedBox(width: SongletSpace.x4),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: SongletType.headline.copyWith(color: c.ink),
                  ),
                  const SizedBox(height: SongletSpace.x1),
                  Text(
                    body,
                    style: SongletType.subhead.copyWith(color: c.inkSecondary),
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

/// Accent statement banner with the mark (P15 "Every song you share is
/// labeled AI generated.").
class HighlightBanner extends StatelessWidget {
  const HighlightBanner({super.key, required this.message});

  final String message;

  /// Opacity of the divider between the mark and the message.
  static const double _dividerAlpha = 0.4;

  @override
  Widget build(BuildContext context) {
    final c = SongletColors.of(context);
    return Semantics(
      container: true,
      label: message,
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsetsDirectional.all(SongletSpace.x5),
        decoration: BoxDecoration(
          gradient: c.actionGradient,
          borderRadius: SongletRadius.cardAll,
        ),
        child: IntrinsicHeight(
          child: Row(
            children: [
              SongletMark(
                size: SongletSize.thumbnail + SongletSpace.x6,
                tile: false,
                color: c.onAccent,
              ),
              VerticalDivider(
                color: c.onAccent.withValues(alpha: _dividerAlpha),
                width: SongletSpace.x8,
              ),
              Expanded(
                child: Text(
                  message,
                  style: SongletType.title3.copyWith(
                    color: c.onAccent,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Seasonal hero (docs/ui P16): the art as a plate, the season set over its
/// lower edge in cream, and the one action printed on the paper under it.
class FestivalHero extends StatelessWidget {
  const FestivalHero({
    super.key,
    required this.kicker,
    required this.title,
    required this.subtitle,
    required this.body,
    required this.ctaLabel,
    required this.onCta,
    required this.art,
  });

  final String kicker;
  final String title;
  final String subtitle;
  final String body;
  final String ctaLabel;
  final VoidCallback onCta;
  final ImageProvider art;

  /// Kept for the catalog tests; the hero now sets its title at masthead size.
  static const double heroTitleScale = 1.4;

  /// Art plate proportion (photos are shot 4:3 for this landing).
  static const double artAspect = 4 / 3;

  /// Where the scrim starts, × height.
  static const double _scrimStart = 0.35;

  @override
  Widget build(BuildContext context) {
    final c = SongletColors.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AspectRatio(
          aspectRatio: artAspect,
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: SongletRadius.thumbAll,
              border: Border.all(color: c.hairline),
            ),
            child: ClipRRect(
              borderRadius: const BorderRadius.all(
                Radius.circular(SongletRadius.thumb),
              ),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image(image: art, fit: BoxFit.cover, excludeFromSemantics: true),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: AlignmentDirectional.topCenter,
                        end: AlignmentDirectional.bottomCenter,
                        stops: const [_scrimStart, 1],
                        colors: [
                          c.artScrim.withValues(alpha: 0),
                          c.artScrim,
                        ],
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsetsDirectional.all(SongletSpace.x4),
                    child: Align(
                      alignment: AlignmentDirectional.bottomStart,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            kicker,
                            style: SongletType.eyebrow.copyWith(
                              color: c.onArt.withValues(alpha: 0.85),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: SongletType.masthead.copyWith(
                              color: c.onArt,
                              fontSize: 40,
                              letterSpacing: -1.8,
                            ),
                          ),
                          Text(
                            subtitle,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: SongletType.title3.copyWith(
                              color: c.onArt,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: SongletSpace.x3),
        Text(
          body,
          style: SongletType.subhead.copyWith(
            color: c.inkSecondary,
            height: 1.5,
          ),
        ),
        const SizedBox(height: SongletSpace.x4),
        ObsButton(
          label: ctaLabel,
          icon: Icons.arrow_forward_rounded,
          onPressed: onCta,
        ),
      ],
    );
  }
}

/// Occasion entry of the festival grid (docs/ui P16): a square plate, the name
/// and its hint, closed by a hairline — the same index language as the library,
/// not a grid of cards.
class OccasionCard extends StatelessWidget {
  /// Plate side (the grid gives each entry a little more width than this).
  static const double plate = 52;

  /// Art width ÷ height, kept for the catalog tests.
  static const double artAspect = 0.75;

  /// Most lines of the occasion hint.
  static const int hintMaxLines = 2;

  const OccasionCard({
    super.key,
    required this.image,
    required this.title,
    required this.hint,
    required this.onTap,
  });

  final ImageProvider image;
  final String title;
  final String hint;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = SongletColors.of(context);
    return Semantics(
      container: true,
      button: true,
      label: title,
      excludeSemantics: true,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          child: DecoratedBox(
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: c.hairline)),
            ),
            child: Padding(
              padding: const EdgeInsetsDirectional.symmetric(
                vertical: SongletSpace.x3,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  SizedBox.square(
                    dimension: plate,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: SongletRadius.thumbAll,
                        border: Border.all(color: c.hairline),
                      ),
                      child: ClipRRect(
                        borderRadius: const BorderRadius.all(
                          Radius.circular(SongletRadius.thumb),
                        ),
                        child: Image(image: image, fit: BoxFit.cover),
                      ),
                    ),
                  ),
                  const SizedBox(width: SongletSpace.x3),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: SongletType.title3.copyWith(
                            color: c.ink,
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 1),
                        Text(
                          hint,
                          maxLines: hintMaxLines,
                          overflow: TextOverflow.ellipsis,
                          style: SongletType.caption.copyWith(
                            color: c.inkSecondary,
                            height: 1.35,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: SongletSpace.x1),
                  Icon(
                    Icons.arrow_forward_rounded,
                    size: SongletSize.iconXs,
                    color: c.inkTertiary,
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

/// Wide link card with a leading round glyph (P16 "Songs in your language").
class LinkCard extends StatelessWidget {
  const LinkCard({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = SongletColors.of(context);
    return SurfaceCard(
      onTap: onTap,
      padding: const EdgeInsetsDirectional.all(SongletSpace.x4),
      child: MergeSemantics(
        child: Row(
          children: [
            Container(
              width: SongletSize.controlHeight,
              height: SongletSize.controlHeight,
              decoration: BoxDecoration(
                color: c.accentSoft,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: c.accent),
            ),
            const SizedBox(width: SongletSpace.x4),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: SongletType.headline.copyWith(color: c.ink),
                  ),
                  Text(
                    subtitle,
                    style: SongletType.footnote.copyWith(color: c.inkSecondary),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: c.inkSecondary),
          ],
        ),
      ),
    );
  }
}
