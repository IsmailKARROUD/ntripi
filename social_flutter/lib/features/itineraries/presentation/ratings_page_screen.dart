// features/itineraries/presentation/ratings_page_screen.dart
//
// RatingsHubScreen — /itineraries/:id/ratings
//
// Layout (Screen 12 design):
//   1. Overall hero card  — large score + stars + count
//   2. By dimension       — progress-bar rows per sub-dimension
//   3. Your rating        — viewer's stars + Change button
//   4. All raters         — existing list of individual rater tiles

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ntripi/core/router/navigation_ext.dart';
import 'package:ntripi/core/ui/app_theme.dart';
import 'package:ntripi/features/itineraries/domain/dimension_key.dart';
import 'package:ntripi/features/profile/presentation/open_profile.dart';
import 'package:ntripi/features/profile/providers/profile_provider.dart';
import 'package:ntripi/features/reports/domain/report_target.dart';
import 'package:ntripi/features/reports/presentation/ugc_actions.dart';
import 'package:ntripi/features/itineraries/domain/ratings_page.dart';
import 'package:ntripi/features/itineraries/presentation/widgets/markdown_notes_editor.dart';
import 'package:ntripi/features/itineraries/presentation/widgets/rate_itinerary_dialog.dart';
import 'package:ntripi/features/itineraries/providers/itinerary_providers.dart';
import 'package:ntripi/shared/widgets/appeal_sheet.dart';
import 'package:ntripi/shared/widgets/content_column.dart';
import 'package:ntripi/shared/widgets/loaders.dart';
import 'package:ntripi/shared/widgets/moderation_hidden_banner.dart';
import 'package:ntripi/shared/widgets/reload_report.dart';
import 'package:ntripi/shared/widgets/user_avatar.dart';
import 'package:ntripi/features/translation/presentation/translatable_text.dart';
import 'package:ntripi/features/translation/providers/translation_providers.dart';
import 'package:ntripi/l10n/app_localizations.dart';

// Keep the old name exported so the router import doesn't break.
typedef RatingsPageScreen = RatingsHubScreen;

class RatingsHubScreen extends ConsumerWidget {
  final String itineraryId;

  const RatingsHubScreen({super.key, required this.itineraryId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final nt = context.nt;
    final ratingsAsync = ref.watch(ratingsPageProvider(itineraryId));
    // Your own review gets no report action — you don't report yourself.
    final viewerId = ref.watch(myProfileProvider).value?.id;
    final myRating = ref.watch(myRatingProvider(itineraryId)).value;
    final page = ratingsAsync.value;

    return ContentPage(child: Scaffold(
      backgroundColor: nt.surface,
      appBar: AppBar(
        backgroundColor: nt.surface,
        // Explicit: a notification can open this alone, where AppBar draws none.
        leading: BackButton(
          onPressed: () => context.popOr('/itineraries/$itineraryId'),
        ),
        title: Text(AppLocalizations.of(context)!.ratingsTitle),
      ),
      body: RefreshIndicator(
            onRefresh: () => reportReloads(context, [
              ref.read(ratingsPageProvider(itineraryId).notifier).refresh(),
            ]),
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                // A reload keeps the page through any failure but a refusal
                // (ReloadKeepsContent), so an error here is always the answer —
                // even over the page it replaced, which .value still carries.
                if (ratingsAsync.isLoading &&
                    (page == null || ratingsAsync.hasError))
                  const SliverFillRemaining(
                    child: Center(child: NTripiRouteLoader()),
                  )
                else if (ratingsAsync.hasError)
                  SliverFillRemaining(
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.error_outline,
                              size: 48, color: nt.danger),
                          const SizedBox(height: 12),
                          Text(AppLocalizations.of(context)!.couldNotLoadRatings),
                          const SizedBox(height: 8),
                          TextButton(
                            onPressed: () => reportReloads(context, [
                              ref
                                  .read(
                                      ratingsPageProvider(itineraryId).notifier)
                                  .refresh(),
                            ]),
                            child: Text(AppLocalizations.of(context)!.retry),
                          ),
                        ],
                      ),
                    ),
                  )
                else if (page != null) ...[
                  // ── 1. Overall hero ──────────────────────────────────────
                  SliverToBoxAdapter(
                    child: _OverallHero(page: page),
                  ),

                  // ── 2. By dimension ──────────────────────────────────────
                  SliverToBoxAdapter(
                    child: _DimensionSection(
                        itineraryId: itineraryId, page: page),
                  ),

                  // ── 3. Your rating ───────────────────────────────────────
                  SliverToBoxAdapter(
                    child: _YourRatingSection(
                      itineraryId: itineraryId,
                      myRating: myRating,
                      ref: ref,
                    ),
                  ),

                  // ── 4. All raters header ─────────────────────────────────
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                      child: Text(
                        AppLocalizations.of(context)!
                            .allRatersLabel
                            .toUpperCase(),
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: nt.text2,
                          letterSpacing: 0.6,
                        ),
                      ),
                    ),
                  ),

                  // ── 4. Rater tiles ───────────────────────────────────────
                  if (page.ratingCount == 0)
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 40),
                        child: Center(
                          child: Column(
                            children: [
                              Icon(Icons.star_border, size: 56, color: nt.text3),
                              const SizedBox(height: 12),
                              Text(AppLocalizations.of(context)!.noRatingsYet,
                                  style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                      color: nt.bark)),
                            ],
                          ),
                        ),
                      ),
                    )
                  else
                    SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, i) =>
                            RatingListTile(
                              rating: page.ratings[i],
                              viewerId: viewerId,
                            ),
                        childCount: page.ratings.length,
                      ),
                    ),

                  const SliverToBoxAdapter(child: SizedBox(height: 32)),
                ],
              ],
            ),
          ),
    ));
  }
}

// ─── 1. Overall hero card ─────────────────────────────────────────────────────
class _OverallHero extends StatelessWidget {
  final RatingsPage page;
  const _OverallHero({required this.page});

  @override
  Widget build(BuildContext context) {
    final nt = context.nt;
    final score = page.ratingAvg;
    final count = page.ratingCount;

    if (count == 0) {
    final nt = context.nt;
      return Container(
        margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
        padding: const EdgeInsets.fromLTRB(18, 18, 18, 20),
        decoration: BoxDecoration(
          color: nt.surface,
          borderRadius: BorderRadius.circular(NtripiRadius.card),
          border: Border.all(color: nt.border),
        ),
        child: Center(
          child: Column(
            children: [
              Text(AppLocalizations.of(context)!.ratingsOverallLabel,
                  style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: nt.text2,
                      letterSpacing: 0.6)),
              const SizedBox(height: 12),
              Icon(Icons.star_border_rounded, size: 44, color: nt.text3),
              const SizedBox(height: 8),
              Text(AppLocalizations.of(context)!.noRatingsYet,
                  style: TextStyle(fontSize: 13, color: nt.text2)),
            ],
          ),
        ),
      );
    }

    final color = nt.rating(score!);
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 20),
      decoration: BoxDecoration(
        color: nt.surface,
        borderRadius: BorderRadius.circular(NtripiRadius.card),
        border: Border.all(color: nt.border),
      ),
      child: Column(
        children: [
          Text(
            AppLocalizations.of(context)!.ratingsOverallLabel,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: nt.text2,
              letterSpacing: 0.6,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            score.toStringAsFixed(1),
            style: TextStyle(
              fontSize: 44,
              fontWeight: FontWeight.w800,
              color: color,
              letterSpacing: -1,
              height: 1,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(5, (i) {
              final star = i + 1;
              return Icon(
                star <= score.round()
                    ? Icons.star_rounded
                    : Icons.star_outline_rounded,
                size: 18,
                color: star <= score.round() ? color : nt.border,
              );
            }),
          ),
          const SizedBox(height: 6),
          Text(
            AppLocalizations.of(context)!.travelersRatedThis(count),
            style: TextStyle(fontSize: 12, color: nt.text2),
          ),
        ],
      ),
    );
  }
}

// ─── 2. By dimension section ──────────────────────────────────────────────────
class _DimensionSection extends StatelessWidget {
  final String itineraryId;
  final RatingsPage page;

  const _DimensionSection(
      {required this.itineraryId, required this.page});

  (double?, int) _stats(DimensionKey dim) {
    final scores = page.ratings
        .map((r) => r.scoreForDimension(dim))
        .whereType<int>()
        .toList();
    if (scores.isEmpty) return (null, 0);
    return (scores.reduce((a, b) => a + b) / scores.length, scores.length);
  }

  @override
  Widget build(BuildContext context) {
    final nt = context.nt;
    final dims = DimensionKey.values
        .where((d) => d != DimensionKey.overall)
        .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
          child: Text(
            AppLocalizations.of(context)!.byDimensionLabel.toUpperCase(),
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: nt.text2,
              letterSpacing: 0.6,
            ),
          ),
        ),
        Container(
          margin: const EdgeInsets.fromLTRB(16, 0, 16, 0),
          decoration: BoxDecoration(
            color: nt.surface,
            borderRadius: BorderRadius.circular(NtripiRadius.card),
            border: Border.all(color: nt.border),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              for (var i = 0; i < dims.length; i++) ...[
                if (i > 0)
                  const Divider(height: 1, indent: 14, endIndent: 14),
                _DimRow(
                  dim: dims[i],
                  stats: _stats(dims[i]),
                  onTap: _stats(dims[i]).$2 >= 1
                      ? () => context.push(
                            '/itineraries/$itineraryId/ratings/${dims[i].pathSegment}',
                          )
                      : null,
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _DimRow extends StatelessWidget {
  final DimensionKey dim;
  final (double?, int) stats;
  final VoidCallback? onTap;

  const _DimRow(
      {required this.dim, required this.stats, this.onTap});

  @override
  Widget build(BuildContext context) {
    final nt = context.nt;
    final (avg, count) = stats;
    final insufficient = count < 3;

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 13, 16, 13),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: nt.mist,
                    borderRadius: BorderRadius.circular(NtripiRadius.icon),
                  ),
                  alignment: Alignment.center,
                  child: Icon(dim.icon, size: 15, color: nt.forest),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    dim.label(AppLocalizations.of(context)!),
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: nt.bark,
                    ),
                  ),
                ),
                if (avg == null || insufficient)
                  Text(
                    AppLocalizations.of(context)!.notEnoughRatings,
                    style: TextStyle(
                      fontSize: 11,
                      color: nt.text3,
                      fontStyle: FontStyle.italic,
                    ),
                  )
                else
                  Text(
                    avg.toStringAsFixed(1),
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: nt.rating(avg),
                    ),
                  ),
              ],
            ),
            // Progress bar
            Padding(
              padding: const EdgeInsetsDirectional.only(start: 36, top: 6),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(NtripiRadius.pill),
                child: SizedBox(
                  height: 6,
                  child: LinearProgressIndicator(
                    value: (avg != null && !insufficient) ? avg / 5 : 0,
                    backgroundColor: nt.sand,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      (avg != null && !insufficient)
                          ? nt.rating(avg)
                          : nt.text3,
                    ),
                    minHeight: 6,
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsetsDirectional.only(start: 36, top: 3),
              child: Text(
                AppLocalizations.of(context)!.ratingCount(count),
                style: TextStyle(fontSize: 10, color: nt.text3),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── 3. Your rating section ───────────────────────────────────────────────────
class _YourRatingSection extends StatelessWidget {
  final String itineraryId;
  final dynamic myRating; // MyRating?
  final WidgetRef ref;

  const _YourRatingSection({
    required this.itineraryId,
    required this.myRating,
    required this.ref,
  });

  @override
  Widget build(BuildContext context) {
    final nt = context.nt;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
          child: Row(
            children: [
              Icon(Icons.person_rounded, size: 13, color: nt.forest),
              const SizedBox(width: 6),
              Text(
                AppLocalizations.of(context)!.yourRating.toUpperCase(),
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: nt.forest,
                  letterSpacing: 0.6,
                ),
              ),
            ],
          ),
        ),
        Container(
          margin: const EdgeInsets.fromLTRB(16, 0, 16, 0),
          decoration: BoxDecoration(
            // nt.mist tint makes the viewer's own rating visually distinct
            // from the community stats above (which use plain nt.surface).
            color: nt.mist.withValues(alpha: 0.35),
            borderRadius: BorderRadius.circular(NtripiRadius.card),
            border: Border.all(color: nt.forest.withValues(alpha: 0.18)),
          ),
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(16, 14, 14, 14),
            child: myRating != null
                ? Row(
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: List.generate(5, (i) => Icon(
                              i < myRating.stars
                                  ? Icons.star_rounded
                                  : Icons.star_outline_rounded,
                              size: 22,
                              color: i < myRating.stars
                                  ? nt.rating(myRating.stars.toDouble())
                                  : nt.border,
                            )),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: RichText(
                          text: TextSpan(
                            style: TextStyle(
                                fontSize: 13, color: nt.text2),
                            children: [
                              TextSpan(
                                  text:
                                      '${AppLocalizations.of(context)!.youRatedThis} '),
                              TextSpan(
                                text: '${myRating.stars}/5',
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  color: nt.bark,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      GestureDetector(
                        onTap: () => showRateItineraryDialog(
                          context,
                          ref,
                          itineraryId: itineraryId,
                          current: myRating,
                        ),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 7),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(NtripiRadius.button),
                            border: Border.all(color: nt.border, width: 1.5),
                          ),
                          child: Text(
                            AppLocalizations.of(context)!.changeButton,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: nt.bark,
                            ),
                          ),
                        ),
                      ),
                    ],
                  )
                : SizedBox(
                    width: double.infinity,
                    child: TextButton.icon(
                      onPressed: () => showRateItineraryDialog(
                        context,
                        ref,
                        itineraryId: itineraryId,
                        current: null,
                      ),
                      icon: const Icon(Icons.star_rounded, size: 16),
                      label: Text(AppLocalizations.of(context)!.rateThisTrip),
                    ),
                  ),
          ),
        ),
      ],
    );
  }
}

// ─── Shared widgets ───────────────────────────────────────────────────────────

/// Five partially-filled glyphs proportional to the average.
/// Glyph set follows the dimension (people for crowdedness, stars otherwise).
class RatingStarRow extends StatelessWidget {
  final double avg;
  final double size;
  final DimensionKey dimension;

  const RatingStarRow({
    super.key,
    required this.avg,
    this.size = 24,
    this.dimension = DimensionKey.overall,
  });

  @override
  Widget build(BuildContext context) {
    final nt = context.nt;
    final glyphs = dimension.ratingGlyphs;
    final inverted = dimension.invertedRating;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (i) {
        final starValue = i + 1;
        final IconData icon;
        if (inverted) {
          // Uncrowded: fill grows from the right (fewer filled = quieter).
          if (avg <= starValue - 1) {
            icon = glyphs.filled;
          } else if (avg <= starValue - 0.5) {
            icon = glyphs.half;
          } else {
            icon = glyphs.empty;
          }
        } else if (avg >= starValue) {
          icon = glyphs.filled;
        } else if (avg >= starValue - 0.5) {
          icon = glyphs.half;
        } else {
          icon = glyphs.empty;
        }
        return Icon(icon, color: nt.rating(avg), size: size);
      }),
    );
  }
}

/// Distribution bars widget — reused by both hub and dimension screens.
class RatingDistributionBars extends StatelessWidget {
  final Map<int, int> dist;

  const RatingDistributionBars({super.key, required this.dist});

  @override
  Widget build(BuildContext context) {
    final nt = context.nt;
    final total = dist.values.fold(0, (a, b) => a + b);
    return Column(
      children: [5, 4, 3, 2, 1].map((stars) {
        final count = dist[stars] ?? 0;
        final pct = total == 0 ? 0.0 : count / total;
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 3),
          child: Row(
            children: [
              SizedBox(
                width: 24,
                child: Text('$stars★',
                    style: const TextStyle(fontSize: 12),
                    textAlign: TextAlign.end),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: LinearProgressIndicator(
                  value: pct,
                  minHeight: 8,
                  backgroundColor: nt.border,
                  color: nt.rating(stars.toDouble()),
                  borderRadius: BorderRadius.circular(NtripiRadius.pill),
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                width: 28,
                child: Text('$count',
                    style: const TextStyle(fontSize: 12),
                    textAlign: TextAlign.end),
              ),
              const SizedBox(width: 4),
              SizedBox(
                width: 36,
                child: Text(
                  '${(pct * 100).round()}%',
                  style: TextStyle(fontSize: 11, color: nt.text2),
                  textAlign: TextAlign.end,
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}

/// One rater tile.
/// Public because DimensionRatingsScreen shares it — a private class behind a
/// typedef hid that caller from the analyzer, which then flagged `dimension`
/// as never passed.
class RatingListTile extends ConsumerWidget {
  final RatingWithUser rating;
  final DimensionKey dimension;

  /// Null when the viewer wrote this review — you don't report yourself.
  final String? viewerId;

  const RatingListTile({
    super.key,
    required this.rating,
    this.dimension = DimensionKey.overall,
    this.viewerId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final nt = context.nt;
    final l10n = AppLocalizations.of(context)!;
    final user = rating.user;
    final score = rating.scoreForDimension(dimension) ?? rating.score;
    final hasNote = rating.note != null && rating.note!.trim().isNotEmpty;

    final Widget tile = ListTile(
      leading: user.isDeleted
          ? Opacity(
              opacity: 0.5,
              child: CircleAvatar(
                backgroundColor: nt.mist,
                child: Icon(Icons.person_off, color: nt.text3, size: 20),
              ),
            )
          : UserAvatar(
              avatarUrl: user.avatarUrl,
              radius: 20,
              userId: null, // the tile opens the profile
            ),
      title: user.isDeleted
          ? Text(l10n.deletedUser,
              style: TextStyle(fontStyle: FontStyle.italic, color: nt.text3))
          : Text(user.displayNameOrFallback(l10n),
              style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: Text(rating.timeAgo(l10n)),
      // A review is user content like any other, so it needs its own report
      // action — the id is absent only for responses cached before it existed.
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          ...List.generate(5, (i) {
            final glyphs = dimension.ratingGlyphs;
            final inverted = dimension.invertedRating;
            // Uncrowded: fill from the right; tint empties too.
            final filled = inverted ? (i + 1) > score : i < score;
            return Icon(
              filled ? glyphs.filled : glyphs.empty,
              size: 16,
              color: inverted
                  ? nt.rating(score.toDouble())
                  : (filled ? nt.rating(score.toDouble()) : nt.text3),
            );
          }),
          if (rating.id != null &&
              !user.isDeleted &&
              user.userId != viewerId)
            UgcActionsMenu(
              target: ReportTarget.rating(rating.id!),
              authorUserId: user.userId,
              authorUsername: user.username,
            ),
        ],
      ),
      // Your own review opens your Profile tab, not a stranger's view of you.
      onTap: user.isDeleted
          ? null
          : () => openProfile(context, user.userId!),
    );

    // A hidden review is filtered from every other viewer, so if one reaches
    // here it is the viewer's own — the server only sends the real status back
    // to the author.
    final showHiddenBanner = rating.moderationStatus.isVisibleToAuthor;

    final Widget body = hasNote || showHiddenBanner
        ? Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              tile,
              if (hasNote)
                Padding(
                  padding: const EdgeInsetsDirectional.only(
                      start: 72, end: 16, bottom: 4),
                  child: _ReviewNote(
                    note: rating.note!,
                    ratingId: rating.id,
                    sourceLang: rating.sourceLang,
                    translatable: !showHiddenBanner,
                  ),
                ),
              if (showHiddenBanner)
                ModerationHiddenBanner(
                  message: l10n.hiddenReviewMessage,
                  padding:
                      const EdgeInsetsDirectional.only(start: 16, end: 16, bottom: 8),
                  onAppeal: rating.id == null
                      ? null
                      : () => showAppealSheet(
                            context,
                            targetType: 'rating',
                            targetId: rating.id!,
                          ),
                ),
            ],
          )
        : tile;

    return user.isDeleted ? Opacity(opacity: 0.6, child: body) : body;
  }
}

/// One-line preview of a rater's note that expands to full markdown on tap.
/// Each review is its own translation group, with its toggle underneath.
class _ReviewNote extends StatelessWidget {
  final String note;

  /// Null only for a response cached before reviews carried ids: there is
  /// nothing to name in a translation request, so no toggle.
  final String? ratingId;
  final String? sourceLang;

  /// False for the author's own hidden review — content under a takedown is
  /// never sent for translation, not even for its author.
  final bool translatable;

  const _ReviewNote({
    required this.note,
    this.ratingId,
    this.sourceLang,
    this.translatable = true,
  });

  @override
  Widget build(BuildContext context) {
    final id = ratingId;
    if (id == null || !translatable) return _note(context, note);
    final TranslationAnchor anchor = (contentType: 'rating', contentId: id);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        TranslatableText(
          anchor: anchor,
          contentType: 'rating',
          contentId: id,
          field: 'note',
          original: note,
          builder: _note,
        ),
        TranslationToggle(
          anchor: anchor,
          members: [
            TranslationMember(
              contentType: 'rating',
              contentId: id,
              sourceLang: sourceLang,
              fields: {'note': note},
            ),
          ],
          padding: const EdgeInsets.only(top: 4),
        ),
      ],
    );
  }

  /// The note as shown — its original, or the translation. Folded to one line
  /// ending in "…": a tap opens it, still selectable, and a tap anywhere else
  /// folds it.
  Widget _note(BuildContext context, String note) => FoldedMarkdown(
        note,
        maxLines: 1,
        expandOnTextTap: true,
        style: TextStyle(fontSize: 13, height: 1.4, color: context.nt.text2),
      );
}
