// presentation/itinerary_detail_screen.dart — Full itinerary view with map.
//
// Layout (CustomScrollView so pull-to-refresh works over the whole page):
//   Cover hero   — full-bleed image, at least 240px (taller for a long title)
//                  + back / share / flag (non-owner) /
//                  edit-details / edit-pencil chrome; ✓ to leave edit mode;
//                  a tap on the cover opens it full screen
//   Owner row    — avatar, the viewer's own rating, community average
//   Meta chips   — duration, cost, stop count
//   Recommended period — best travel window + why note
//   Description  — optional free-text
//   Itinerary annotations — trip-wide notes as chips
//   List/Map toggle — arrange, bookmark and route buttons
//   Map section  — OSM map with stop markers and polyline (ODbL requires attribution)
//   Stop list    — interleaved stops + segments (read & edit mode)
//
// Edit-mode state machine:
//   _editMode = false → read-only view; the owner can still long-press any
//                       section to jump straight to its editor (LongPressToEdit)
//   _editMode = true  → interleaved list with inline edit/delete buttons and
//                       inline separators between stops
//   _arrangement != null (inside edit mode) → arrange mode: the stop list is
//                       ArrangeTripView, everything else on the page is inert,
//                       and the header's ✓ saves the whole arrangement at once
//   Edit mode is this device holding the edit claim, wherever it was taken —
//   editing from a stop's page claims the trip, and this screen follows.
//
// Mutations are immediate — every stop/segment/annotation change PATCHes on
// save from its own form or sheet. Arrange mode is the one deferred edit: the
// order of tracks and alternatives, and which track a stop is in, change
// locally until Save sends them in one request.
//
// Back-button guard (PopScope):
//   While in edit mode the system back button exits edit mode instead of
//   navigating away. Nothing is unsaved at that point, so nothing is asked —
//   except in arrange mode, where Back leaves arranging and asks before
//   discarding an unsaved arrangement.
//
// OSM attribution is required by the ODbL license and is always visible.

import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ntripi/core/api/api_client.dart';
import 'package:ntripi/core/cache/image_cache.dart';
import 'package:ntripi/core/providers/long_press_hint_provider.dart';
import 'package:ntripi/core/router/navigation_ext.dart';
import 'package:ntripi/core/services/segment_orphan_service.dart';
import 'package:ntripi/core/services/sfx_service.dart';
import 'package:ntripi/core/text/text_limits.dart';
import 'package:ntripi/core/ui/app_theme.dart';
import 'package:ntripi/core/ui/confirm_dialog.dart';
import 'package:ntripi/core/ui/destructive_actions.dart';
import 'package:ntripi/features/itineraries/data/itinerary_repository.dart';
import 'package:ntripi/features/itineraries/data/google_embed_urls.dart';
import 'package:ntripi/features/itineraries/data/maps_launcher_service.dart';
import 'package:ntripi/features/itineraries/domain/map_point.dart';
import 'package:ntripi/features/itineraries/domain/trip_length.dart';
import 'package:ntripi/features/itineraries/domain/trip_route.dart';
import 'package:ntripi/features/itineraries/presentation/widgets/google_map_embed.dart';
import 'package:ntripi/features/itineraries/providers/places_providers.dart';
import 'package:ntripi/features/itineraries/domain/annotation.dart';
import 'package:ntripi/features/itineraries/domain/edit_lock.dart';
import 'package:ntripi/features/itineraries/domain/itinerary.dart';
import 'package:ntripi/features/itineraries/providers/saved_itineraries_provider.dart';
import 'package:ntripi/features/itineraries/domain/itinerary_annotation.dart';
import 'package:ntripi/features/itineraries/domain/transit_segment.dart';
import 'package:ntripi/features/itineraries/domain/order_by_distance.dart';
import 'package:ntripi/features/itineraries/domain/trip_arrangement.dart';
import 'package:ntripi/features/itineraries/domain/recommended_period.dart';
import 'package:ntripi/features/itineraries/presentation/annotation_screen.dart';
import 'package:ntripi/features/itineraries/presentation/recommended_period_screen.dart';
import 'package:ntripi/features/profile/presentation/open_profile.dart';
import 'package:ntripi/features/profile/providers/profile_provider.dart';
import 'package:ntripi/shared/widgets/duration_picker_sheet.dart';
import 'package:ntripi/shared/utils/duration_format.dart';
import 'package:ntripi/shared/utils/markdown_plain_text.dart';
import 'package:ntripi/shared/models/user.dart';
import 'package:ntripi/features/itineraries/domain/stop.dart';
import 'package:ntripi/features/itineraries/presentation/widgets/itinerary_unavailable_view.dart';
import 'package:ntripi/features/itineraries/presentation/widgets/annotation_chip.dart';
import 'package:ntripi/features/itineraries/presentation/widgets/edit_pencil_button.dart';
import 'package:ntripi/features/itineraries/presentation/widgets/leg_thoughts.dart';
import 'package:ntripi/features/itineraries/presentation/widgets/long_press_to_edit.dart';
import 'package:ntripi/features/itineraries/presentation/widgets/markdown_notes_editor.dart';
import 'package:ntripi/features/itineraries/presentation/widgets/rate_itinerary_dialog.dart';
import 'package:ntripi/features/itineraries/presentation/widgets/route_start_sheet.dart';
import 'package:ntripi/features/reports/domain/report_target.dart';
import 'package:ntripi/features/reports/presentation/report_content_sheet.dart';
import 'package:ntripi/features/itineraries/presentation/widgets/parallel_stop_group.dart';
import 'package:ntripi/features/itineraries/presentation/widgets/segment_card.dart';
import 'package:ntripi/features/itineraries/presentation/widgets/share_link_action.dart';
import 'package:ntripi/features/itineraries/presentation/widgets/arrange_trip_view.dart';
import 'package:ntripi/features/itineraries/presentation/widgets/order_by_distance_sheet.dart';
import 'package:ntripi/shared/widgets/content_column.dart';
import 'package:ntripi/shared/widgets/editorial_widgets.dart';
import 'package:ntripi/shared/widgets/field_help.dart';
import 'package:ntripi/shared/widgets/fullscreen_image_viewer.dart';
import 'package:ntripi/shared/widgets/loaders.dart';
import 'package:ntripi/core/connectivity/connectivity_service.dart';
import 'package:ntripi/shared/widgets/markdown_edit_screen.dart';
import 'package:ntripi/shared/widgets/appeal_sheet.dart';
import 'package:ntripi/shared/widgets/moderation_hidden_banner.dart';
import 'package:ntripi/shared/widgets/offline_gate.dart';
import 'package:ntripi/shared/widgets/reload_report.dart';
import 'package:ntripi/shared/widgets/saving_overlay.dart';
import 'package:ntripi/shared/widgets/shadow_divider.dart';
import 'package:ntripi/features/itineraries/presentation/widgets/leg_form_dialog.dart';
import 'package:ntripi/features/itineraries/presentation/widgets/edit_lock_banner.dart';
import 'package:ntripi/features/itineraries/providers/edit_lock_provider.dart';
import 'package:ntripi/features/itineraries/providers/itinerary_providers.dart';
import 'package:ntripi/features/itineraries/providers/order_by_distance_provider.dart';
import 'package:ntripi/features/translation/presentation/translatable_text.dart';
import 'package:ntripi/features/translation/providers/translation_providers.dart';
import 'package:ntripi/l10n/app_localizations.dart';
import 'package:ntripi/shared/widgets/itinerary_cover_placeholder.dart';
import 'package:ntripi/shared/widgets/text_rules.dart';
import 'package:ntripi/shared/widgets/visibility_badge.dart';

class ItineraryDetailScreen extends ConsumerStatefulWidget {
  // Test key: the Map view when no stop can be placed on it.
  static const tripMapEmptyKey = Key('itineraryDetail.tripMapEmpty');
  // Test key: the Map view's map, which opens the trip in Google Maps.
  static const tripMapKey = Key('itineraryDetail.tripMap');

  final String itineraryId;
  // Set only when navigated here right after creation → auto-show the add-stop hint once.
  final bool justCreated;

  const ItineraryDetailScreen({
    super.key,
    required this.itineraryId,
    this.justCreated = false,
  });

  @override
  ConsumerState<ItineraryDetailScreen> createState() =>
      _ItineraryDetailScreenState();
}

class _ItineraryDetailScreenState extends ConsumerState<ItineraryDetailScreen> {
  bool _editMode = false;
  // ✓ or Back was pressed while a save was running: the page waits for it
  // under SavingOverlay, then leaves edit mode (_requestExitEditMode).
  bool _exitPending = false;
  // The best-time PATCH is the one inline save on this screen with no editor of
  // its own to spin in: the picker pops on Done and the write happens here, so
  // without this the row just sits on the old value until the response lands.
  bool _savingPeriod = false;
  // The same for the recommended time to spend, picked on the wheel sheet.
  bool _savingTime = false;
  // Active parallel-stop index per track (trackId → page index).
  final Map<String, int> _activeParallelByTrack = {};
  // GlobalKey per track widget: a group's State (its page index) survives the
  // list rebuilding around it.
  final Map<String, GlobalKey> _trackKeys = {};
  // Arrange mode: the trip as it is being rearranged; null when not arranging.
  // Screen state, not a provider — nothing unsaved outlives the screen.
  TripArrangement? _arrangement;
  // The trip's stamp when arranging began. Another one means the trip changed
  // underneath, and the arrangement no longer describes it.
  DateTime? _arrangedFrom;
  // The arrangement's one request is on its way.
  bool _savingArrangement = false;
  // Order by distance, worked out only on the tap. Each piece names the
  // arrangement it was made for, so whatever ends arrange mode or changes the
  // arrangement makes it moot without clearing it by hand; a newer run (or a
  // cancel) makes an older answer moot through the counter.
  int _orderRun = 0;
  TripArrangement? _orderingFor;
  ({TripArrangement from, DistanceOrder order})? _suggestion;
  final GlobalKey _editDetailsButtonKey = GlobalKey();
  // Anchors the one-time long-press tip at the Edit pencil, the affordance the
  // gesture shortcuts past.
  final GlobalKey _enterEditButtonKey = GlobalKey();
  // Attached to the Share button: an iPad's share popup and the web's menu
  // point at it.
  final GlobalKey _shareButtonKey = GlobalKey();
  bool _longPressHintShown = false; // one-shot guard within this screen's life
  bool _firstStopFormOpened = false; // one-shot guard for the just-created auto-open
  bool _openSoundPlayed = false; // one-shot guard for the open-itinerary cue
  bool _closeCuePlayed = false; // one-shot guard: the two close paths overlap
  //start with map hidden on mobile to avoid unnecessary API calls and improve performance, since the map is less likely to be used on mobile and can be accessed via a button
  bool _mapVisible = false;
  // Polls who holds the edit claim. There is no push channel, so a banner that
  // never re-asks would show a person who finished editing ten minutes ago.
  Timer? _lockPoll;
  // The lock notifier this screen is attached to — held in a field because
  // dispose() must not touch ref (.claude/rules/flutter/core.md), and
  // re-pointed from build() if an invalidation (sign-out) swaps the instance.
  EditLockNotifier? _lockNotifier;

  @override
  void initState() {
    super.initState();
    final lockNotifier = ref.read(editLockProvider(widget.itineraryId).notifier);
    _lockNotifier = lockNotifier;
    lockNotifier.attach();
    // A claim this device already holds is an editing session in progress —
    // the screen was rebuilt under it (router.go() after deleting a stop), so
    // resume it rather than show read mode over a live heartbeat.
    _editMode = ref.read(editLockProvider(widget.itineraryId)).holdsClaim;
    // Immediately, then on an interval: the first read is what makes the
    // banner correct on arrival, and the interval is only the worst case.
    unawaited(_pollLock());
    _lockPoll = Timer.periodic(
      kEditLockPollInterval,
      (_) => unawaited(_pollLock()),
    );
  }

  @override
  void dispose() {
    _lockPoll?.cancel();
    // Not a release: dispose also runs when a router.go() rebuilds this screen
    // under a stop form, and dropping the claim on the way into an editor is
    // exactly backwards. detach() hands it back only if no screen re-attaches
    // within the grace period — before, the heartbeat simply kept running.
    _lockNotifier?.detach();
    super.dispose();
  }

  /// Ask the server who holds the claim. Silent on failure — a banner that
  /// could not refresh is better than an error over something nobody asked for.
  Future<void> _pollLock() async {
    if (!mounted) return;
    // A backgrounded app has nobody to show the banner to.
    final lifecycle = WidgetsBinding.instance.lifecycleState;
    if (lifecycle != null && lifecycle != AppLifecycleState.resumed) return;
    // Our own heartbeat is fresher than any poll while we hold it.
    if (ref.read(editLockProvider(widget.itineraryId)).holdsClaim) return;
    await ref.read(editLockProvider(widget.itineraryId).notifier).peek();
  }

  /// Enter edit mode — which means claiming the server-side edit lock first.
  ///
  /// Nothing local decides this. If somebody else holds the claim the server
  /// says so and the banner appears instead; the screen stays in read mode,
  /// which is the honest state when no write would be accepted.
  Future<void> _enterEditMode({bool takeover = false}) async {
    final notifier = ref.read(editLockProvider(widget.itineraryId).notifier);
    // Already ours (a screen rebuilt by router.go(), or a claim taken from the
    // stop page): asking again only earned a 423 saying we were editing
    // "elsewhere" — from this very device.
    if (!takeover && ref.read(editLockProvider(widget.itineraryId)).holdsClaim) {
      if (mounted) setState(() => _editMode = true);
      return;
    }
    bool claimed;
    try {
      claimed = await notifier.acquire(takeover: takeover);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(extractErrorMessage(e, AppLocalizations.of(context)!)),
        ),
      );
      return;
    }
    if (!mounted || !claimed) return;
    setState(() => _editMode = true);
  }

  /// Ask before displacing a live claim. Takeover is never silent: the other
  /// device loses the ability to save without being told, so the person doing
  /// it should at least know that is what they are doing.
  Future<void> _confirmTakeOver(EditLock holder) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await ConfirmDialog.show(
      context,
      title: holder.isYou ? l10n.editLockYouElsewhere : l10n.editLockTakeOver,
      message: holder.isYou
          ? l10n.editLockMoveHereMessage
          : l10n.editLockLostMessage(holder.displayLabel),
      confirmLabel:
          holder.isYou ? l10n.editLockMoveHere : l10n.editLockTakeOver,
    );
    if (confirmed == true && mounted) await _enterEditMode(takeover: true);
  }

  // Opens the shared markdown editor for the description. It persists inline via
  // onSave (showing a spinner and surfacing errors itself), so it only returns
  // after a successful save. updateHeader mutates the provider in place, so the
  // row here rebuilds with the new text — no explicit refresh needed.
  Future<void> _editDescription(String? current) async {
    // Reached from the read-mode long-press too, and its PATCH needs a claim —
    // same round trip as _editRecommendedPeriod, before the user types.
    if (!_editMode) await _enterEditMode();
    if (!mounted || !_editMode) return;
    final l10n = AppLocalizations.of(context)!;
    await editMarkdownField(
      context,
      initialText: current ?? '',
      title: l10n.descriptionLabel,
      helpTitle: l10n.descriptionLabel,
      helpMessage: l10n.descriptionHelp,
      rules: const TextRules(TextLimits.itineraryDescription),
      onSave: (value) => ref
          .read(itineraryDetailProvider(widget.itineraryId).notifier)
          .updateHeader({'description': value.isEmpty ? null : value}),
    );
  }

  // The PATCH below needs X-Edit-Lock and the picker never claims one itself,
  // so the round trip has to happen before it opens — same rule as
  // _openStopForm. Reached from the read-mode long-press without this, the save
  // 428s after the user has already done the work.
  Future<void> _editRecommendedPeriod(RecommendedPeriod? current) async {
    if (!_editMode) await _enterEditMode();
    if (!mounted || !_editMode) return;
    final picked = await Navigator.push<RecommendedPeriod>(
      context,
      MaterialPageRoute(
        builder: (_) => RecommendedPeriodScreen(initial: current),
      ),
    );
    if (picked == null || !mounted) return;
    setState(() => _savingPeriod = true);
    try {
      await ref
          .read(itineraryDetailProvider(widget.itineraryId).notifier)
          .updateHeader(picked.toPayload());
    } on Exception catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(extractErrorMessage(
                e as dynamic, AppLocalizations.of(context)!))),
      );
    } finally {
      // finally, not the success path: every exit has to clear the spinner, and
      // `on Exception` does not catch an Error — one of those would otherwise
      // leave the row spinning at a value it is no longer saving.
      if (mounted) setState(() => _savingPeriod = false);
    }
  }

  // The recommended time to spend, on the duration wheels. The PATCH needs a
  // claim and the sheet never takes one — the same round trip as
  // _editRecommendedPeriod, before the user picks. All wheels at zero clears it.
  Future<void> _editRecommendedTime(int? current) async {
    if (!_editMode) await _enterEditMode();
    if (!mounted || !_editMode) return;
    final initial = durationPartsOf(current);
    // No minutes wheel: a whole trip's minimum is days and hours.
    final picked = await showDurationPickerSheet(
      context: context,
      title: AppLocalizations.of(context)!.recommendedTimeLabel,
      days: initial.days,
      hours: initial.hours,
    );
    if (picked == null || !mounted) return;
    final minutes = minutesOrNull(picked);
    // Done on the value already saved writes nothing — and moves no ETag.
    if (minutes == current) return;
    setState(() => _savingTime = true);
    try {
      await ref
          .read(itineraryDetailProvider(widget.itineraryId).notifier)
          .updateHeader({'recommended_duration_min': minutes});
    } on Exception catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(extractErrorMessage(
                e as dynamic, AppLocalizations.of(context)!))),
      );
    } finally {
      // As in _editRecommendedPeriod: every exit clears the spinner.
      if (mounted) setState(() => _savingTime = false);
    }
  }

  // Opens the add-stop form — but claims the edit lock first, because the form
  // never claims one itself. Pushed without a claim it looks editable and then
  // 428s on save, so the round trip has to happen here; if the claim is refused
  // the banner is the honest answer and no form opens at all.
  Future<void> _openStopForm() async {
    if (!_editMode) await _enterEditMode();
    if (!mounted || !_editMode) return;
    context.push('/itineraries/${widget.itineraryId}/stops/new');
  }

  // Opens the Edit Itinerary form. Same reasoning as _openStopForm: the form
  // never claims a lock itself, and its PATCH needs one exactly as much as a
  // stop edit does, so the claim has to happen before the push or Save 428s.
  //
  // A `true` result means the user removed themselves as an editor in there —
  // the claim and the pencil are both gone, so leave edit mode. The trip
  // already says can_edit false (EditorsNotifier.leave), so nothing reloads.
  Future<void> _openDetailsForm() async {
    if (!_editMode) await _enterEditMode();
    if (!mounted || !_editMode) return;
    final left =
        await context.push<bool>('/itineraries/${widget.itineraryId}/edit');
    if (!mounted || left != true) return;
    _exitEditMode();
  }

  // Owner tapped the placeholder cover: point them at the Edit details button
  // (which opens the form holding CoverImageField). Anchor is only laid out in
  // read mode — skip silently in edit mode, same as the add-stop hint.
  void _showAddCoverHint() {
    final ctx = _editDetailsButtonKey.currentContext;
    if (ctx == null) return;
    final l10n = AppLocalizations.of(context)!;
    showFieldHelp(
      ctx,
      title: l10n.addCoverImage,
      message: l10n.addCoverHintMessage,
      pointer: true, // draw a beak pointing up at the Edit details button
    );
  }

  // Long-press has no visible affordance, so owners get told about it once.
  // Anchor is only laid out in read mode — skip silently otherwise, same as
  // the add-cover hint.
  void _maybeShowLongPressHint() {
    if (_longPressHintShown || _editMode) return;
    if (ref.read(longPressHintSeenProvider)) return;
    final ctx = _enterEditButtonKey.currentContext;
    if (ctx == null) return;
    _longPressHintShown = true;
    final l10n = AppLocalizations.of(context)!;
    showFieldHelp(
      ctx,
      title: l10n.longPressEditHintTitle,
      message: l10n.longPressEditHintMessage,
      pointer: true, // draw a beak pointing up at the Edit pencil
    );
    ref.read(longPressHintSeenProvider.notifier).markSeen();
  }

  /// Leave edit mode and give the claim back, so the next editor does not wait
  /// out a timeout for a session that is over.
  void _exitEditMode() {
    setState(() {
      _editMode = false;
      _arrangement = null;
    });
    unawaited(ref.read(editLockProvider(widget.itineraryId).notifier).release());
  }

  /// What ✓ and Back do in edit mode: leave it — but never under a save.
  ///
  /// A running write carries this device's claim. Handing the claim back then
  /// made the server refuse the write after the card showing its spinner had
  /// gone, so the change was lost without a word. Instead the page says it is
  /// saving and takes no more edits until every write has landed, then leaves;
  /// a write that failed keeps it in edit mode, under that write's own error.
  Future<void> _requestExitEditMode() async {
    if (_exitPending) return;
    final notifier =
        ref.read(itineraryDetailProvider(widget.itineraryId).notifier);
    if (!notifier.hasWritesInFlight) {
      _exitEditMode();
      return;
    }
    setState(() => _exitPending = true);
    final saved = await notifier.writesSettled();
    if (!mounted) return;
    setState(() => _exitPending = false);
    if (saved) {
      if (_editMode) _exitEditMode();
      return;
    }
    // After the failed write's own error, which its caller shows — and the only
    // word on it when that caller's screen (the stop page) has already gone.
    await Future<void>.delayed(Duration.zero);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content:
          Text(AppLocalizations.of(context)!.editModeStayedAfterFailedSave),
    ));
  }

  /// Closing cue — the mirror of the open cue above.
  ///
  /// Called from both ways out (the header back button and the PopScope), which
  /// overlap on the ordinary case: the button pops, and the pop then fires the
  /// PopScope. The latch is what makes that one cue instead of a stutter.
  ///
  /// Deliberately NOT in dispose(): the widget ref is backed by BuildContext and
  /// must not be touched there, and dispose also runs when a router.go() tears
  /// this screen down — which is exactly what deleting an itinerary does, so the
  /// fold would play over the delete cue.
  void _playCloseCue() {
    if (_closeCuePlayed) return;
    _closeCuePlayed = true;
    ref.read(sfxServiceProvider).play(Sfx.closeItinerary);
  }

  /// The way out from the header back button and from the error state.
  ///
  /// Reached via go() after create / stop-delete, or opened by a notification,
  /// so there may be nothing on the stack to pop — and popOr's go() branch never
  /// reaches the PopScope, which is why the cue is fired here too.
  void _leave() {
    _playCloseCue();
    context.popOr('/itineraries');
  }

  /// Enter arrange mode on the trip as it stands.
  void _startArranging(Itinerary itinerary) {
    setState(() {
      _arrangement = TripArrangement.of(itinerary.tracks);
      _arrangedFrom = itinerary.updatedAt;
    });
  }

  /// Order by distance is working out [_arrangement]'s order.
  bool get _ordering =>
      _orderingFor != null && identical(_orderingFor, _arrangement);

  /// The suggested order on screen, if it is still for [_arrangement].
  DistanceOrder? get _preview {
    final suggestion = _suggestion;
    if (suggestion == null || !identical(suggestion.from, _arrangement)) {
      return null;
    }
    return suggestion.order;
  }

  /// Order by distance: worked out now, never before the tap. Says why when
  /// no choice is better; otherwise asks only what changes the answer and
  /// previews it. Nothing is applied to the arrangement.
  Future<void> _orderByDistance(Itinerary itinerary) async {
    final arrangement = _arrangement;
    if (arrangement == null || _ordering || _savingArrangement) return;
    final run = ++_orderRun;
    bool moot() =>
        !mounted || run != _orderRun || !identical(_arrangement, arrangement);
    setState(() => _orderingFor = arrangement);
    final choices = await ref.read(orderByDistanceSolverProvider)(
        arrangement, itinerary.segments,
        isCancelled: moot);
    if (!mounted || moot()) return;
    setState(() => _orderingFor = null);
    if (choices == null) return;

    final l10n = AppLocalizations.of(context)!;
    final reason = choices.reason;
    if (reason != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(switch (reason) {
          NoOrderReason.tooFewLocated =>
            l10n.orderByDistanceTooFewLocated(choices.located, choices.total),
          NoOrderReason.alreadyInOrder => l10n.orderByDistanceAlreadyInOrder,
        }),
      ));
      return;
    }
    var choice =
        const OrderChoice(keepStart: true, keepEnd: true, keepLegs: true);
    // No question whose answer changes the order: nothing to ask.
    if (choices.startMatters || choices.endMatters || choices.legsMatter) {
      final asked = await showOrderByDistanceSheet(context,
          choices: choices, arrangement: arrangement);
      if (asked == null || !mounted || moot()) return;
      choice = asked;
    }
    final order = choices.resultFor(choice);
    if (order == null) return;
    setState(() => _suggestion = (from: arrangement, order: order));
  }

  /// Back while the order is worked out, and the preview's Cancel: arrange
  /// mode exactly as it was.
  void _cancelOrderByDistance() => setState(() {
        _orderRun++;
        _orderingFor = null;
        _suggestion = null;
      });

  /// ✕ and Back in arrange mode: back to edit mode, asking first when the
  /// arrangement holds something unsaved.
  Future<void> _leaveArrangement() async {
    // Back over Order by distance ends that, and only that.
    if (_preview != null || _ordering) {
      _cancelOrderByDistance();
      return;
    }
    final arrangement = _arrangement;
    if (arrangement == null || _savingArrangement) return;
    if (arrangement.isDirty) {
      final l10n = AppLocalizations.of(context)!;
      final discard = await confirmDestructiveAction(
        context: context,
        title: l10n.discardChangesTitle,
        message: l10n.discardReorderMessage,
        confirmLabel: l10n.discardButton,
      );
      if (!discard || !mounted) return;
    }
    setState(() => _arrangement = null);
  }

  /// Save the arrangement: one request carries the layout and deletes the
  /// transit links it breaks, after the user has confirmed those. Order by
  /// distance's Save passes its [suggested] order, whose deleted links the
  /// sheet and the preview have already named ([orphansConfirmed]).
  Future<void> _saveArrangement(
    Itinerary itinerary, {
    TripArrangement? suggested,
    bool orphansConfirmed = false,
  }) async {
    final arrangement = suggested ?? _arrangement;
    if (arrangement == null || _savingArrangement) return;
    if (!arrangement.isDirty) {
      // A suggestion that is the saved trip again: nothing to send.
      if (suggested != null) setState(() => _arrangement = null);
      return;
    }
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    final orphaned = computeOrphansForLayout(
        layout: arrangement.tracks, segments: itinerary.segments);
    if (orphaned.isNotEmpty && !orphansConfirmed) {
      String name(String stopId) =>
          arrangement.stop(stopId)?.placeName ?? l10n.unnamedStop;
      final lines = orphaned
          .map((seg) => '• ${name(seg.fromStopId)} → ${name(seg.toStopId)}')
          .join('\n');
      final confirmed = await confirmDestructiveAction(
        context: context,
        title: l10n.reorderOrphanTitle,
        message: l10n.reorderOrphanMessage(orphaned.length, lines),
        confirmLabel: l10n.save,
      );
      if (!confirmed || !mounted) return;
    }

    setState(() => _savingArrangement = true);
    try {
      await ref
          .read(itineraryDetailProvider(widget.itineraryId).notifier)
          .applyArrangement(
            layout: arrangement.toLayoutJson(),
            segmentIdsToDelete:
                orphaned.isEmpty ? null : [for (final s in orphaned) s.id],
          );
    } on ItineraryStaleException {
      if (!mounted) return;
      setState(() => _savingArrangement = false);
      messenger.showSnackBar(
          SnackBar(content: Text(l10n.itineraryChangedElsewhere)));
      return;
    } on EditLockLostException catch (e) {
      // No snackbar: the lock banner above the arrangement says why Save went
      // grey and offers the claim back, and the arrangement stays as it is.
      ref
          .read(editLockProvider(widget.itineraryId).notifier)
          .markLost(e.holder);
      if (mounted) setState(() => _savingArrangement = false);
      return;
    } on Exception catch (e) {
      // The arrangement stays on screen, to be saved again.
      if (!mounted) return;
      setState(() => _savingArrangement = false);
      messenger.showSnackBar(
          SnackBar(content: Text(extractErrorMessage(e as dynamic, l10n))));
      return;
    }
    if (!mounted) return;
    setState(() {
      _savingArrangement = false;
      _arrangement = null;
      // Each track opens on the alternative the arrangement put first.
      _activeParallelByTrack.clear();
    });
    messenger.showSnackBar(SnackBar(content: Text(l10n.orderSavedMessage)));
  }

  // Persist inline via onSaveAsync so the annotation screen shows its own save
  // spinner and stays open (text intact) on failure, instead of popping first
  // and persisting here — which used to discard the edit on a failed save.
  Future<void> _addItineraryAnnotation() async {
    await showAnnotationScreen(
      context,
      onSaveAsync: (result) => ref
          .read(itineraryDetailProvider(widget.itineraryId).notifier)
          .addItineraryAnnotation({
        'content': result.content,
        'type': result.type.name,
      }),
    );
  }

  Future<void> _editItineraryAnnotation(ItineraryAnnotation annotation) async {
    // The read-mode long-press lands here; without a claim the save 428s.
    if (!_editMode) await _enterEditMode();
    if (!mounted || !_editMode) return;
    await showAnnotationScreen(
      context,
      isEdit: true,
      initialContent: annotation.content,
      initialType: annotation.type,
      onSaveAsync: (result) => ref
          .read(itineraryDetailProvider(widget.itineraryId).notifier)
          .updateItineraryAnnotation(annotation.id,
              content: result.content, type: result.type),
    );
  }

  Future<void> _deleteItineraryAnnotation(
      ItineraryAnnotation annotation) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await confirmDestructiveAction(
      context: context,
      title: l10n.deleteAnnotationTitle,
      message: l10n.deleteAnnotationMessage,
      confirmLabel: l10n.delete,
    );
    if (!confirmed || !mounted) return;
    try {
      await ref
          .read(itineraryDetailProvider(widget.itineraryId).notifier)
          .deleteItineraryAnnotation(annotation.id);
    } on Exception catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(extractErrorMessage(
                e as dynamic, AppLocalizations.of(context)!))),
      );
    }
  }

  // stop is passed so the screen can show the stop context card.
  Future<void> _addAnnotation(Stop stop) async {
    await showAnnotationScreen(
      context,
      stopName:
          stop.placeName ?? AppLocalizations.of(context)!.stopFallbackName,
      stopSubtitle: stop.placeAddress,
      onSaveAsync: (result) => ref
          .read(itineraryDetailProvider(widget.itineraryId).notifier)
          .addAnnotation(stop.id, {
        'content': result.content,
        'type': result.type.name,
      }),
    );
  }

  Future<void> _editAnnotation(Stop stop, Annotation annotation) async {
    await showAnnotationScreen(
      context,
      isEdit: true,
      initialContent: annotation.content,
      initialType: annotation.type,
      stopName:
          stop.placeName ?? AppLocalizations.of(context)!.stopFallbackName,
      stopSubtitle: stop.placeAddress,
      onSaveAsync: (result) => ref
          .read(itineraryDetailProvider(widget.itineraryId).notifier)
          .updateAnnotation(stop.id, annotation.id,
              content: result.content, type: result.type),
    );
  }

  Future<void> _deleteAnnotation(String stopId, Annotation annotation) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await confirmDestructiveAction(
      context: context,
      title: l10n.deleteAnnotationTitle,
      message: l10n.deleteAnnotationMessage,
      confirmLabel: l10n.delete,
    );
    if (!confirmed || !mounted) return;
    try {
      await ref
          .read(itineraryDetailProvider(widget.itineraryId).notifier)
          .deleteAnnotation(stopId, annotation.id);
    } on Exception catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(extractErrorMessage(
                e as dynamic, AppLocalizations.of(context)!))),
      );
    }
  }

  Future<void> _confirmDeleteSegment(TransitSegment segment) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await confirmDestructiveAction(
      context: context,
      title: l10n.removeTransitTitle,
      message: l10n.removeTransitMessage,
      confirmLabel: l10n.removeButton,
    );
    if (!confirmed || !mounted) return;
    try {
      await ref
          .read(itineraryDetailProvider(widget.itineraryId).notifier)
          .deleteSegment(segment.id);
    } on Exception catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(extractErrorMessage(
                e as dynamic, AppLocalizations.of(context)!))),
      );
    }
  }

  Future<void> _addSegmentWithLeg(String fromStopId, String toStopId) async {
    final legData = await LegFormDialog.show(context);
    if (!mounted || legData == null) return;
    final data = <String, dynamic>{
      'from_stop_id': fromStopId,
      'to_stop_id': toStopId,
      'legs': [
        {...legData, 'position': 1},
      ],
    };
    try {
      await ref
          .read(itineraryDetailProvider(widget.itineraryId).notifier)
          .createSegment(data);
    } on Exception catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(extractErrorMessage(
                e as dynamic, AppLocalizations.of(context)!))),
      );
    }
  }

  Future<void> _toggleSaved(Itinerary itinerary) async {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    final notifier = ref.read(savedItinerariesProvider.notifier);
    final wasSaved = ref.read(isItinerarySavedProvider(itinerary.id));
    try {
      if (wasSaved) {
        await notifier.unsave(itinerary.id);
      } else {
        await notifier.save(itinerary);
      }
    } catch (e) {
      // Notifier already reverted the optimistic state — just surface the error.
      if (mounted) {
        messenger.showSnackBar(
          SnackBar(content: Text(extractErrorMessage(e, l10n))),
        );
      }
    }
  }

  Future<void> _openRouteInGoogleMaps(List<MapPoint> points) async {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    final start = await showRouteStartSheet(context);
    if (start == null || !mounted) return;
    final truncated = await ref
        .read(mapsLauncherServiceProvider)
        .openRoute(points, start: start);
    if (truncated && mounted) {
      messenger.showSnackBar(SnackBar(
        content:
            Text(l10n.routeTruncated(MapsLauncherService.maxRouteStops(start))),
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    final nt = context.nt;
    final l10n = AppLocalizations.of(context)!;
    // An invalidation (sign-out) builds a fresh notifier; attach to that one so
    // dispose() detaches from the instance that is actually alive.
    final lockNotifier = ref.watch(editLockProvider(widget.itineraryId).notifier);
    if (!identical(lockNotifier, _lockNotifier)) {
      _lockNotifier = lockNotifier..attach();
    }
    final itineraryAsync =
        ref.watch(itineraryDetailProvider(widget.itineraryId));
    final currentUserId = ref.watch(myProfileProvider).value?.id;
    final isOwner = currentUserId != null &&
        itineraryAsync.value?.userId == currentUserId;
    // Owner OR a granted editor. `can_edit` is the server's answer; ownership
    // is OR-ed in because it is the one case the client can derive for itself,
    // and a payload without the key (a summary, or a backend older than this
    // feature) must not take the owner's own pencil away.
    //
    // A rendering hint either way — the server re-derives it on every write, so
    // a stale true costs a clean 403 rather than a bad save. isOwner survives
    // beside it for what editing does NOT include: deleting the trip, who can
    // see it, the cover, the editor list.
    final mayEdit = isOwner || (itineraryAsync.value?.canEdit ?? false);
    final lockSession = ref.watch(editLockProvider(widget.itineraryId));
    // A claim taken elsewhere — the stop page, while this screen was covered —
    // is this screen's edit mode too, or the user comes back to read mode over
    // a live heartbeat. Only the acquire edge: a lost claim keeps edit mode so
    // the banner can offer it back, and exiting already clears it.
    ref.listen(editLockProvider(widget.itineraryId), (previous, next) {
      if (next.holdsClaim && !(previous?.holdsClaim ?? false) && !_editMode) {
        setState(() => _editMode = true);
      }
    });

    final ownerUserId = itineraryAsync.value?.userId ?? '';

    return PopScope(
      canPop: !_editMode,
      onPopInvokedWithResult: (didPop, _) {
        // didPop false means canPop refused it — an edit-mode exit or a
        // cancelled predictive-back swipe, neither of which is a close.
        if (didPop) {
          _playCloseCue();
          return;
        }
        unawaited(_arrangement != null
            ? _leaveArrangement()
            : _requestExitEditMode());
      },
      child: Scaffold(
        backgroundColor: nt.surface,
        // Waiting out a save before leaving edit mode: no new edit may start
        // under a claim about to be handed back, and the wait says why.
        body: SavingOverlay(
          saving: _exitPending || _savingArrangement,
          message: _exitPending ? l10n.editModeLeaveAfterSave : null,
          child: SafeArea(
          top: false, // cover hero extends behind status bar
          child: ContentColumn(
              child: itineraryAsync.when(
                loading: () => const Center(child: NTripiRouteLoader()),
                // A trip you may not see, or one that is gone, is an answer —
                // asking again cannot change it, so it gets no Retry. Mostly
                // reached from a shared link.
                error: (error, _) => switch (itineraryUnavailableFrom(error)) {
                  final reason? => ItineraryUnavailableView(
                      reason: reason,
                      // No hero here; edit mode's Back goes through the PopScope.
                      onBack: _editMode ? null : _leave,
                    ),
                  null => Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          extractErrorMessage(
                              error as dynamic, AppLocalizations.of(context)!),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        FilledButton(
                          onPressed: () => reportReloads(context, [
                            ref
                                .read(itineraryDetailProvider(widget.itineraryId)
                                    .notifier)
                                .refresh(),
                          ]),
                          child: Text(l10n.retry),
                        ),
                        // No hero here; edit mode's Back goes through the PopScope.
                        if (!_editMode) ...[
                          const SizedBox(height: 8),
                          OutlinedButton(
                            onPressed: _leave,
                            child: Text(l10n.goBack),
                          ),
                        ],
                      ],
                    ),
                  ),
                },
                data: (itinerary) {
                  final allStops = itinerary.stops;
                  final tracks = itinerary.tracks;
                  final canEdit = mayEdit && _editMode;
                  // Arrange mode lives inside edit mode; rights lost end it too.
                  final arrangement = canEdit ? _arrangement : null;
                  final preview = arrangement == null ? null : _preview;
                  final ordering = arrangement != null && _ordering;
                  // Nothing on this page can change the trip while arranging, so
                  // this is defence: an arrangement of another version of the trip
                  // would save stops and tracks the user never saw.
                  if (arrangement != null &&
                      !_savingArrangement &&
                      itinerary.updatedAt != _arrangedFrom) {
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      if (!mounted || _arrangement == null) return;
                      setState(() => _arrangement = null);
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                          content: Text(l10n.itineraryChangedElsewhere)));
                    });
                  }
                  // Someone else holds the claim — this same person on another
                  // device included. Absent while WE hold it: the banner is
                  // about being blocked, and blocking yourself is not news.
                  final lockBanner = mayEdit &&
                          !lockSession.holdsClaim &&
                          lockSession.lock != null
                      ? EditLockBanner(
                          lock: lockSession.lock!,
                          // The owner never waits out the timeout.
                          canTakeOverNow: isOwner || lockSession.canTakeOverNow,
                          isOwner: isOwner,
                          busy: lockSession.busy,
                          onTakeOver: () => _confirmTakeOver(lockSession.lock!),
                        )
                      : null;
                  // One toggle swaps the header, every trip-wide note and the
                  // thoughts in every transit card.
                  final TranslationAnchor translationAnchor =
                      (contentType: 'itinerary', contentId: itinerary.id);
                  final translationMembers = [
                    TranslationMember(
                      contentType: 'itinerary',
                      contentId: itinerary.id,
                      sourceLang: itinerary.sourceLang,
                      fields: {
                        'title': itinerary.title,
                        'description': itinerary.description,
                        'recommended_period_note':
                            itinerary.recommendedPeriod?.note,
                      },
                    ),
                    for (final a in itinerary.annotations)
                      TranslationMember(
                        contentType: 'itinerary_annotation',
                        contentId: a.id,
                        sourceLang: a.sourceLang,
                        fields: {'content': a.content},
                      ),
                    ...legThoughtsMembers(
                        itinerary.segments.expand((s) => s.legs)),
                  ];

                  // Freshly created + still empty → drop the owner straight into
                  // the first-stop form. Pushed from here rather than from the
                  // create form so this screen stays underneath: the stop form's
                  // save AND discard paths both pop back onto it, and the detail
                  // provider is already loaded, so addStop's If-Match is not ''.
                  if (widget.justCreated &&
                      isOwner &&
                      tracks.isEmpty &&
                      !_editMode &&
                      !_firstStopFormOpened) {
                    _firstStopFormOpened = true; // set now so we schedule exactly once
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      if (mounted) unawaited(_openStopForm());
                    });
                  }

                  // Opening cue. The screen always mounts with _editMode =
                  // false and the pencil that sets it needs a rendered screen,
                  // so the first successful load IS "opened in view mode" —
                  // there is no reachable edit-mode case to exclude here.
                  // Skipped for justCreated: that branch pushes the stop form
                  // on this same frame, over which a cue would be nonsense.
                  if (!_openSoundPlayed && !widget.justCreated) {
                    _openSoundPlayed = true; // set now so we schedule exactly once
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      if (mounted) ref.read(sfxServiceProvider).play(Sfx.openItinerary);
                    });
                  }

                  // Only teach the gesture once there is something to press —
                  // on an empty itinerary the tip would point at nothing, and
                  // it must not pre-empt the add-cover hint on a fresh trip.
                  final hasLongPressTarget = tracks.isNotEmpty ||
                      itinerary.annotations.isNotEmpty ||
                      itinerary.recommendedPeriod != null ||
                      (itinerary.description?.isNotEmpty ?? false) ||
                      (itinerary.coverImageUrl?.isNotEmpty ?? false);
                  // Wait a frame so the Edit pencil the tip points at exists.
                  if (mayEdit &&
                      !_editMode &&
                      !_longPressHintShown &&
                      hasLongPressTarget) {
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      if (mounted) _maybeShowLongPressHint();
                    });
                  }

                  final segmentByFromStop = {
                    for (final seg in itinerary.segments) seg.fromStopId: seg,
                  };
                  // Keyed by toStopId so read mode can look up the inbound
                  // segment and show it before the destination stop.
                  final segmentByToStop = {
                    for (final seg in itinerary.segments) seg.toStopId: seg,
                  };
                  // One point per track — the alternative on screen — for both
                  // the route link and the route map, so they draw one trip.
                  final route = tripRoute(tracks, _activeParallelByTrack);
                  final routePoints = route.points;
                  final mapsOn =
                      ref.watch(placesConfigProvider).value?.googleMaps ??
                          false;

                  // Build interleaved list from tracks (server already sorted by rank).
                  List<Widget> buildInterleavedList() {
                    final items = <Widget>[];
                    for (var i = 0; i < tracks.length; i++) {
                      final track = tracks[i];
                      final trackStops = track.stops;
                      if (trackStops.isEmpty) continue;
                      final hasNextTrack = i < tracks.length - 1;
                      final nextTrack = hasNextTrack ? tracks[i + 1] : null;
                      final trackIndex = i + 1;

                      // Divider between stop groups (not before the first).
                      if (items.isNotEmpty) {
                        items.add(const ShadowDivider(
                            height: 1, indent: 14, endIndent: 14));
                      }

                      // READ MODE: show the inbound transit BEFORE this stop
                      // (i.e. the segment that arrives at the active parallel).
                      // Edit mode keeps the transit below the origin stop (handled
                      // by getSegment inside ParallelStopGroup below).
                      if (!canEdit && i > 0) {
                        final activeIdx = _activeParallelByTrack[track.id] ?? 0;
                        final activeStop = trackStops.length > activeIdx
                            ? trackStops[activeIdx]
                            : trackStops.first;
                        final inbound = segmentByToStop[activeStop.id];
                        if (inbound != null) {
                          items.add(LongPressToEdit(
                            // Transit has no standalone form — leg rows only
                            // become tappable once the list is in edit mode.
                            onEdit: mayEdit ? _enterEditMode : null,
                            child: SegmentCard(
                              key: ValueKey('seg-in-${inbound.id}'),
                              segment: inbound,
                              currency: itinerary.currency,
                              itineraryId: widget.itineraryId,
                              // no onEdit/onDelete → renders as compact _TransitRow
                              translationAnchor: translationAnchor,
                              translate: !_editMode,
                            ),
                          ));
                        }
                      }

                      items.add(ParallelStopGroup(
                        key:
                            _trackKeys.putIfAbsent(track.id, () => GlobalKey()),
                        stops: trackStops,
                        currency: itinerary.currency,
                        itineraryId: widget.itineraryId,
                        editMode: canEdit,
                        trackIndex: trackIndex,
                        getSegment: (fromStopId) {
                          // Read mode: transit is rendered before the destination
                          // stop in buildInterleavedList, not inside the group.
                          if (!canEdit) return null;
                          final seg = segmentByFromStop[fromStopId];
                          if (seg == null) return null;
                          if (nextTrack != null) {
                            final nextIdx =
                                _activeParallelByTrack[nextTrack.id] ?? 0;
                            final nextStop = nextTrack.stops.length > nextIdx
                                ? nextTrack.stops[nextIdx]
                                : nextTrack.stops.first;
                            if (seg.toStopId != nextStop.id) return null;
                          }
                          return seg;
                        },
                        onViewStop: (stop) => context.push(
                          '/itineraries/${widget.itineraryId}/stops/${stop.id}',
                        ),
                        onAddParallel: canEdit
                            ? (trackId) => context.push(
                                  '/itineraries/${widget.itineraryId}/stops/new',
                                  extra: {'trackId': trackId},
                                )
                            : null,
                        onEditStop: canEdit
                            ? (stop) => context.push(
                                  '/itineraries/${widget.itineraryId}/stops/${stop.id}/edit',
                                )
                            : null,
                        // Flip the list into edit mode first so returning from
                        // the form lands on the editable list, not read mode.
                        onLongPressEditStop: mayEdit && !_editMode
                            ? (stop) async {
                                // Awaited: pushed at once, a refused claim still
                                // opened a form that could only fail on Save.
                                await _enterEditMode();
                                if (!context.mounted || !_editMode) return;
                                context.push(
                                  '/itineraries/${widget.itineraryId}/stops/${stop.id}/edit',
                                );
                              }
                            : null,
                        onAddAnnotation:
                            canEdit ? (stop) => _addAnnotation(stop) : null,
                        onEditAnnotation: canEdit
                            ? (stop, a) => _editAnnotation(stop, a)
                            : null,
                        onDeleteAnnotation: canEdit
                            ? (stop, a) => _deleteAnnotation(stop.id, a)
                            : null,
                        onEditSegment: canEdit
                            ? (seg) => context.push(
                                  '/itineraries/${widget.itineraryId}/segments/${seg.id}/edit',
                                )
                            : null,
                        onDeleteSegment: canEdit ? _confirmDeleteSegment : null,
                        onAddTransit: canEdit && nextTrack != null
                            ? (fromStopId) {
                                final nextIdx =
                                    _activeParallelByTrack[nextTrack.id] ?? 0;
                                final toStop = nextTrack.stops.length > nextIdx
                                    ? nextTrack.stops[nextIdx]
                                    : nextTrack.stops.first;
                                return _addSegmentWithLeg(
                                    fromStopId, toStop.id);
                              }
                            : null,
                        onPageChanged: (idx) => setState(() {
                          _activeParallelByTrack[track.id] = idx;
                        }),
                        onAddStopBefore: canEdit && i == 0
                            ? () async {
                                context.push(
                                  '/itineraries/${widget.itineraryId}/stops/new',
                                  extra: {'beforeTrackId': track.id},
                                );
                              }
                            : null,
                        onAddStopAfter: canEdit
                            ? () async {
                                final router = GoRouter.of(context);
                                // SEGMENT ORPHAN CHECK: inserting a new track
                                // between track[i] and track[i+1] hides any
                                // segment connecting their stops (it still
                                // exists but is no longer between adjacent
                                // tracks). Warn the user and offer deletion.
                                if (nextTrack != null) {
                                  final nextStopIds =
                                      nextTrack.stops.map((s) => s.id).toSet();
                                  final orphaned = trackStops
                                      .map((s) => segmentByFromStop[s.id])
                                      .whereType<TransitSegment>()
                                      .where((seg) =>
                                          nextStopIds.contains(seg.toStopId))
                                      .toList();

                                  if (orphaned.isNotEmpty) {
                                    final n = orphaned.length;
                                    final confirmed =
                                        await confirmDestructiveAction(
                                      context: context,
                                      title: l10n.deleteOrphanSegmentsTitle(n),
                                      message:
                                          l10n.deleteOrphanSegmentsMessage(n),
                                      confirmLabel: l10n.deleteAndContinue,
                                    );

                                    if (!confirmed || !mounted) return;

                                    final notifier = ref.read(
                                      itineraryDetailProvider(
                                              widget.itineraryId)
                                          .notifier,
                                    );
                                    for (final seg in orphaned) {
                                      await notifier.deleteSegment(seg.id);
                                    }
                                    if (!mounted) return;
                                  }
                                }

                                router.push(
                                  '/itineraries/${widget.itineraryId}/stops/new',
                                  extra: {
                                    'afterTrackId': track.id,
                                    if (nextTrack != null)
                                      'beforeTrackId': nextTrack.id,
                                  },
                                );
                              }
                            : null,
                      ));
                    }
                    return items;
                  }

                  // Resolve absolute cover URL once.
                  final coverUrl = itinerary.coverImageUrl != null
                      ? absoluteImageUrl(itinerary.coverImageUrl!)
                      : null;

                  return RefreshIndicator(
                    // A reload would change the trip under the arrangement.
                    notificationPredicate: (notification) =>
                        arrangement == null &&
                        defaultScrollNotificationPredicate(notification),
                    onRefresh: () async {
                      // Offline: skip entirely — evicting the cover would
                      // delete an image the device can't re-download.
                      if (!isOnlineNow(ref)) return;
                      // A cover replaced from another device keeps its URL:
                      // clear the cached copy first so the reload shows it.
                      await ref
                          .read(imageCacheEvictionProvider)
                          .evict([coverUrl]);
                      if (!context.mounted) return;
                      // The trip stays on screen, "view more"s open, while it
                      // reloads; a failure that kept it is a SnackBar.
                      await reportReloads(context, [
                        ref
                            .read(itineraryDetailProvider(widget.itineraryId)
                                .notifier)
                            .refresh(),
                      ]);
                    },
                    child: CustomScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      slivers: [
                        // ── Everything above the stop list ─────────────────
                        // Dimmed and deaf to touch while arranging: the only
                        // things left to do are arrange, save or leave.
                        _InertWhileArranging(
                          arranging: arrangement != null,
                          slivers: [
                            // ── Cover hero (full-bleed, at least 240px) ────────
                            SliverToBoxAdapter(
                              child: _CoverHero(
                                coverUrl: coverUrl,
                                itinerary: itinerary,
                                canEdit: mayEdit,
                                editMode: _editMode,
                                editDetailsButtonKey: _editDetailsButtonKey,
                                enterEditButtonKey: _enterEditButtonKey,
                                onCoverTap: isOwner ? _showAddCoverHint : null,
                                onBack: _leave,
                                shareButtonKey: _shareButtonKey,
                                onShare: itinerary.visibility !=
                                        ItineraryVisibility.onlyMe
                                    ? () => shareLink(
                                          _shareButtonKey.currentContext ?? context,
                                          ref,
                                          ref
                                              .read(shareServiceProvider)
                                              .itineraryLink(itinerary, l10n),
                                        )
                                    : null,
                                onReport: mayEdit
                                    ? null
                                    : () => showReportContentSheet(
                                        context,
                                        ref,
                                        ReportTarget.itinerary(widget.itineraryId),
                                      ),
                                // mayEdit: the form behind this button renders a
                                // reduced set for an editor — title, currency and
                                // best time to visit, all of which the server
                                // already accepts from them — and hides every
                                // owner-only control rather than the whole screen.
                                onEditDetails: mayEdit ? _openDetailsForm : null,
                                onEnterEdit:
                                    mayEdit && !_editMode ? _enterEditMode : null,
                                onExitEdit: mayEdit && _editMode
                                    ? _requestExitEditMode
                                    : null,
                                // Long-press anywhere on the hero is a shortcut to
                                // the same screen the tune button opens — so it
                                // carries the same gate.
                                onLongPressEdit:
                                    mayEdit && !_editMode ? _openDetailsForm : null,
                              ),
                            ),

                            // ── Someone else is editing ────────────────────────
                            // Shown to anyone who could edit but currently cannot.
                            // While arranging it sits above the arrangement instead.
                            if (lockBanner != null && arrangement == null)
                              SliverToBoxAdapter(
                                child: Padding(
                                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                                  child: lockBanner,
                                ),
                              ),

                            // ── Moderator-hidden notice (author only) ──────────
                            // The server only sends hidden=true to the owner, so
                            // the isOwner check is defense in depth.
                            if (isOwner && itinerary.hidden)
                              SliverToBoxAdapter(
                                child: ModerationHiddenBanner(
                                  message: l10n.hiddenBannerMessage,
                                  onAppeal: () => showAppealSheet(
                                    context,
                                    targetType: 'itinerary',
                                    targetId: itinerary.id,
                                  ),
                                ),
                              ),

                            // ── Owner row ──────────────────────────────────────
                            if (ownerUserId.isNotEmpty)
                              SliverToBoxAdapter(
                                child: ref
                                    .watch(userProfileProvider(ownerUserId))
                                    .when(
                                      loading: () => const OwnerRowSkeleton(),
                                      error: (_, __) => const SizedBox.shrink(),
                                      data: (owner) => _OwnerRow(
                                        owner: owner,
                                        itinerary: itinerary,
                                        itineraryId: widget.itineraryId,
                                      ),
                                    ),
                              ),

                            // ── Meta chips ─────────────────────────────────────
                            SliverToBoxAdapter(
                              child: Padding(
                                padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
                                child: Wrap(
                                  spacing: 6,
                                  runSpacing: 4,
                                  children: [
                                    _DetailMetaChip(
                                      icon: Icons.schedule_rounded,
                                      label: TripLength.of(itinerary)
                                          .compact(l10n),
                                    ),
                                    _DetailMetaChip(
                                      icon: Icons.payments_rounded,
                                      label: itinerary.formattedCost(l10n),
                                    ),
                                    _DetailMetaChip(
                                      icon: Icons.location_on_rounded,
                                      label: l10n.stopCount(allStops.length),
                                    ),
                                  ],
                                ),
                              ),
                            ),

                            // ── Recommended period ─────────────────────────────
                            // Own row rather than a 4th meta chip: the "why" note
                            // is the useful half and needs more than a pill.
                            if (canEdit)
                              SliverToBoxAdapter(
                                child: Padding(
                                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                                  child: _RecommendedPeriodEditRow(
                                    period: itinerary.recommendedPeriod,
                                    saving: _savingPeriod,
                                    onTap: () => _editRecommendedPeriod(
                                        itinerary.recommendedPeriod),
                                  ),
                                ),
                              )
                            else if (itinerary.recommendedPeriod != null)
                              SliverToBoxAdapter(
                                child: Padding(
                                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                                  child: LongPressToEdit(
                                    onEdit: mayEdit
                                        ? () => _editRecommendedPeriod(
                                            itinerary.recommendedPeriod)
                                        : null,
                                    child: _RecommendedPeriodRow(
                                      period: itinerary.recommendedPeriod!,
                                      itineraryId: itinerary.id,
                                    ),
                                  ),
                                ),
                              ),

                            // ── Recommended time to spend ──────────────────────
                            // Edit mode only: a reader sees it as the length
                            // chip above ("3d+").
                            if (canEdit)
                              SliverToBoxAdapter(
                                child: Padding(
                                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                                  child: _RecommendedTimeEditRow(
                                    minutes: itinerary.recommendedDurationMin,
                                    saving: _savingTime,
                                    onTap: () => _editRecommendedTime(
                                        itinerary.recommendedDurationMin),
                                  ),
                                ),
                              ),

                            // ── Description ────────────────────────────────────
                            // In edit mode the description is a tappable row that
                            // opens the shared markdown editor.
                            if (canEdit)
                              SliverToBoxAdapter(
                                child: Padding(
                                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                                  child: _DescriptionEditRow(
                                    description: itinerary.description,
                                    onTap: () =>
                                        _editDescription(itinerary.description),
                                  ),
                                ),
                              )
                            else if (itinerary.description != null &&
                                itinerary.description!.isNotEmpty)
                              SliverToBoxAdapter(
                                child: Padding(
                                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                                  child: LongPressToEdit(
                                    onEdit: mayEdit
                                        ? () =>
                                            _editDescription(itinerary.description)
                                        : null,
                                    child: _DescriptionRow(
                                      description: itinerary.description!,
                                      itineraryId: itinerary.id,
                                    ),
                                  ),
                                ),
                              ),

                            // ── See translation ────────────────────────────────
                            // Under the description, so it precedes the trip-wide
                            // notes it also covers. Read mode only, and never on a
                            // trip under takedown: the server refuses it even to
                            // its owner, the only reader who can still open it.
                            if (!_editMode && !itinerary.hidden)
                              SliverToBoxAdapter(
                                child: TranslationToggle(
                                  anchor: translationAnchor,
                                  members: translationMembers,
                                  padding:
                                      const EdgeInsets.fromLTRB(16, 10, 16, 0),
                                ),
                              ),

                            // ── Itinerary annotations ──────────────────────────
                            if (itinerary.annotations.isNotEmpty || canEdit)
                              SliverToBoxAdapter(
                                child: Padding(
                                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Text(
                                            l10n.annotationsSection,
                                            style: TextStyle(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w700,
                                              color: nt.text2,
                                              letterSpacing: 0.6,
                                            ),
                                          ),
                                          if (canEdit) ...[
                                            const Spacer(),
                                            // Tinted pill matching the stop-card "Add note" affordance.
                                            OfflineGate(
                                              builder: (online) => GestureDetector(
                                              onTap: online
                                                  ? _addItineraryAnnotation
                                                  : null,
                                              child: Container(
                                                padding: const EdgeInsets.symmetric(
                                                    horizontal: 8, vertical: 4),
                                                decoration: BoxDecoration(
                                                  color: nt.editBlueTint,
                                                  borderRadius:
                                                      BorderRadius.circular(NtripiRadius.pill),
                                                  border: Border.all(
                                                      color: nt.editBlue.withValues(
                                                          alpha: 0.13)),
                                                ),
                                                child: Row(
                                                  mainAxisSize: MainAxisSize.min,
                                                  children: [
                                                    Icon(Icons.add_rounded,
                                                        size: 13, color: nt.editBlue),
                                                    const SizedBox(width: 3),
                                                    Text(
                                                      l10n.addAnnotationButton,
                                                      style: TextStyle(
                                                          fontSize: 12,
                                                          color: nt.editBlue),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              ),
                                            ),
                                          ],
                                        ],
                                      ),
                                      if (itinerary.annotations.isEmpty)
                                        Padding(
                                          padding: const EdgeInsets.only(
                                              top: 4, bottom: 4),
                                          child: Text(
                                            l10n.noAnnotationsYet,
                                            style: TextStyle(
                                                color: nt.text3, fontSize: 13),
                                          ),
                                        )
                                      else
                                        Padding(
                                          padding: const EdgeInsets.only(top: 8),
                                          child: Wrap(
                                            spacing: 6,
                                            runSpacing: 6,
                                            children: itinerary.annotations
                                                .map(
                                                  (a) => TranslatableText(
                                                    // An open note stays open
                                                    // when one before it goes.
                                                    key: ValueKey(a.id),
                                                    anchor: translationAnchor,
                                                    contentType:
                                                        'itinerary_annotation',
                                                    contentId: a.id,
                                                    field: 'content',
                                                    original: a.content,
                                                    enabled: !_editMode,
                                                    builder: (context, content) =>
                                                        AnnotationChip(
                                                          annotation: Annotation(
                                                            id: a.id,
                                                            stopId: a.itineraryId,
                                                            type: a.type,
                                                            // The translation in read
                                                            // mode; editing works on
                                                            // the outer `a`.
                                                            content: content,
                                                            createdAt: a.createdAt,
                                                            updatedAt: a.updatedAt,
                                                          ),
                                                          onEdit: canEdit
                                                              ? () =>
                                                                  _editItineraryAnnotation(
                                                                      a)
                                                              : null,
                                                          onDelete: canEdit
                                                              ? () =>
                                                                  _deleteItineraryAnnotation(
                                                                      a)
                                                              : null,
                                                          // Built from the outer `a`:
                                                          // the adapted Annotation above
                                                          // carries the itinerary id in
                                                          // its stopId field.
                                                          onReport: mayEdit
                                                              ? null
                                                              : () =>
                                                                  showReportContentSheet(
                                                                    context,
                                                                    ref,
                                                                    ReportTarget
                                                                        .itineraryAnnotation(
                                                                      widget.itineraryId,
                                                                      a.id,
                                                                    ),
                                                                  ),
                                                          onLongPressEdit: mayEdit &&
                                                                  !_editMode
                                                              ? () =>
                                                                  _editItineraryAnnotation(
                                                                      a)
                                                              : null,
                                                        ),
                                                  ),
                                                )
                                                .toList(),
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                              ),
                          ],
                        ),

                        // ── List / Map toggle ──────────────────────────────
                        SliverToBoxAdapter(
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    arrangement != null
                                        ? l10n.arrangeStops
                                        : _mapVisible
                                            ? l10n.mapSection
                                            : canEdit
                                                ? l10n.editStopsButton
                                                : l10n.stopsList,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                      color: nt.text2,
                                      letterSpacing: 0.6,
                                    ),
                                  ),
                                ),
                                // Arrange mode: leave it, or save it — the
                                // save takes the place of the button that
                                // opened it.
                                // The preview's own bar holds Cancel / Save
                                // instead, and both wait while the order is
                                // worked out.
                                if (arrangement != null && preview != null)
                                  const SizedBox.shrink()
                                else if (arrangement != null) ...[
                                  IconButton(
                                    onPressed:
                                        ordering ? null : _leaveArrangement,
                                    tooltip: l10n.cancel,
                                    visualDensity: VisualDensity.compact,
                                    icon: Icon(Icons.close_rounded,
                                        color: nt.text2),
                                  ),
                                  const SizedBox(width: 4),
                                  OfflineGate(
                                    builder: (online) => FilledButton.icon(
                                      onPressed: online &&
                                              !ordering &&
                                              arrangement.isDirty &&
                                              lockSession.holdsClaim
                                          ? () => _saveArrangement(itinerary)
                                          : null,
                                      style: FilledButton.styleFrom(
                                        visualDensity: VisualDensity.compact,
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 12),
                                      ),
                                      icon: const Icon(Icons.check_rounded,
                                          size: 18),
                                      label: Text(l10n.save),
                                    ),
                                  ),
                                ] else if (canEdit &&
                                    TripArrangement.hasAnythingToArrange(
                                        tracks)) ...[
                                  // The one way into reordering tracks and
                                  // alternatives, and moving stops between
                                  // tracks: arrange mode.
                                  EditPencilButton(
                                    icon: Icons.open_with_rounded,
                                    iconSize: 20,
                                    tooltip: l10n.arrangeStops,
                                    onTap: () => _startArranging(itinerary),
                                  ),
                                  const SizedBox(width: 8),
                                ],
                                // Save (bookmark) — non-owners only, hidden in
                                // edit mode. currentUserId guard avoids the owner
                                // briefly seeing it while their profile loads.
                                if (!_editMode &&
                                    currentUserId != null &&
                                    !isOwner) ...[
                                  _BookmarkPillButton(
                                    saved: ref.watch(isItinerarySavedProvider(
                                        widget.itineraryId)),
                                    onTap: () => _toggleSaved(itinerary),
                                  ),
                                  const SizedBox(width: 8),
                                ],
                                // Open the full trajet in Google Maps — the
                                // only map app with multi-stop deep links —
                                // after asking where it starts.
                                // Hidden in edit mode alongside the bookmark.
                                if (!_editMode && routePoints.length >= 2) ...[
                                  _RoutePillButton(
                                    tooltip: l10n.openRouteInMaps,
                                    onTap: () =>
                                        _openRouteInGoogleMaps(routePoints),
                                  ),
                                  const SizedBox(width: 8),
                                ],
                                // List/Map pill toggle — the map is Google's,
                                // so it is there only while the server can draw
                                // one.
                                if (arrangement == null && mapsOn)
                                  _SegmentToggle(
                                    showMap: _mapVisible,
                                    onChanged: (showMap) =>
                                        setState(() => _mapVisible = showMap),
                                  ),
                              ],
                            ),
                          ),
                        ),

                        // ── Map ────────────────────────────────────────────
                        // Google's route through the stops on screen: the only
                        // map a Google place can be drawn on (never on OSM).
                        if (_mapVisible && arrangement == null && mapsOn)
                          SliverToBoxAdapter(
                            child: _TripRouteMap(
                              route: route,
                              // What the route arrow opens; one place, which
                              // has no arrow, opens that place.
                              onOpen: switch (routePoints.length) {
                                0 => null,
                                1 => () => ref
                                    .read(mapsLauncherServiceProvider)
                                    .openPoint(routePoints.single),
                                _ => () => _openRouteInGoogleMaps(routePoints),
                              },
                            ),
                          ),

                        // ── Stop list, arrangement or empty state ──────────
                        if (arrangement != null)
                          SliverToBoxAdapter(
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  // A lost claim is why Save went grey, and
                                  // taking it back keeps the arrangement.
                                  if (lockBanner != null)
                                    Padding(
                                      padding: const EdgeInsets.only(bottom: 8),
                                      child: lockBanner,
                                    ),
                                  // Order by distance: the preview's bar over
                                  // the suggestion, else the button — from
                                  // three tracks, since with two the start is
                                  // fixed and nothing can move.
                                  if (preview != null)
                                    OfflineGate(
                                      builder: (online) => SuggestedOrderBar(
                                        order: preview,
                                        onCancel: _cancelOrderByDistance,
                                        onSave: online &&
                                                !_savingArrangement &&
                                                lockSession.holdsClaim
                                            ? () => _saveArrangement(
                                                  itinerary,
                                                  suggested:
                                                      preview.arrangement,
                                                  orphansConfirmed: true,
                                                )
                                            : null,
                                      ),
                                    )
                                  else if (arrangement.rows.length >= 3)
                                    OrderByDistanceButton(
                                      working: ordering,
                                      onPressed: _savingArrangement
                                          ? null
                                          : () => _orderByDistance(itinerary),
                                      onCancel: _cancelOrderByDistance,
                                    ),
                                  // Nothing moves while the order is worked
                                  // out: the answer is for these rows.
                                  IgnorePointer(
                                    ignoring: ordering,
                                    child: ArrangeTripView(
                                      arrangement:
                                          preview?.arrangement ?? arrangement,
                                      segments: itinerary.segments,
                                      previewWas: preview?.wasNumber,
                                      onChanged: (next) =>
                                          setState(() => _arrangement = next),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          )
                        else if (tracks.isEmpty)
                          SliverToBoxAdapter(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 48),
                              child: _EmptyStopsPlaceholder(
                                text: l10n.noStopsYet,
                                // Owner in either mode gets the one-tap path;
                                // viewers get the placeholder alone.
                                actionLabel: l10n.addFirstStop,
                                onAction: mayEdit ? _openStopForm : null,
                              ),
                            ),
                          )
                        else
                          SliverToBoxAdapter(
                            child: Container(
                              margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                              decoration: BoxDecoration(
                                color: nt.surface,
                                borderRadius: BorderRadius.circular(NtripiRadius.card),
                                border: Border.all(color: nt.border),
                              ),
                              clipBehavior: Clip.antiAlias,
                              child: Column(
                                children: buildInterleavedList(),
                              ),
                            ),
                          ),

                        // ── Rate this trip CTA (read mode) ─────────────────
                        if (!canEdit && tracks.isNotEmpty)
                          SliverToBoxAdapter(
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                              child: _RateCta(
                                itineraryId: widget.itineraryId,
                                itinerary: itinerary,
                                isOwner: isOwner,
                                onEdit: _enterEditMode,
                              ),
                            ),
                          ),

                        const SliverToBoxAdapter(child: SizedBox(height: 80)),
                      ],
                    ),
                  );
                },
              ),
          ),
        ),
        ),
      ),
    );
  }
}

// ─── Info boxes ──────────────────────────────────────────────────────────────
// The two frames Best time to visit and Description share — one for read mode,
// one for edit mode — so a change to one box is a change to both. Copied, the
// edit pair kept a 4 px corner after the field they imitated had moved to 14.

// Read mode: an ink-tinted card with an icon and a small label.
class _InfoBox extends StatelessWidget {
  final IconData icon;
  final String label;

  /// What sits under [label], spacing included.
  final List<Widget> children;

  const _InfoBox({
    required this.icon,
    required this.label,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    final nt = context.nt;

    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      decoration: BoxDecoration(
        // bark (ink), not shadow: a translucent fill must flip per theme, else
        // black-on-dark makes the block vanish against the dark surface.
        color: nt.bark.withValues(alpha: 0.03),
        borderRadius: BorderRadius.circular(NtripiRadius.tile),
        border: Border.all(color: nt.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: nt.forest),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: nt.text2,
                    letterSpacing: 0.4,
                  ),
                ),
                ...children,
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// Edit mode: a bordered, tappable summary that opens the box's editor.
class _EditableInfoBox extends StatelessWidget {
  final String label;
  final String? helpTitle;
  final String? helpMessage;
  final VoidCallback onTap;

  /// The save behind [onTap] is still in flight: the pencil gives way to a
  /// spinner, [child] dims and taps are refused.
  final bool saving;
  final Widget child;

  const _EditableInfoBox({
    required this.label,
    this.helpTitle,
    this.helpMessage,
    required this.onTap,
    this.saving = false,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final nt = context.nt;
    final labelStyle = Theme.of(context).textTheme.bodySmall?.copyWith(
          color: Theme.of(context).colorScheme.primary,
          fontWeight: FontWeight.w500,
        );
    final radius = BorderRadius.circular(NtripiRadius.card);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        // Refused mid-save: a second picker would open on the value being
        // replaced, and its Done would race the PATCH already in flight.
        onTap: saving ? null : onTap,
        borderRadius: radius,
        child: Container(
          decoration: BoxDecoration(
            border: Border.all(color: nt.border),
            borderRadius: radius,
          ),
          padding: const EdgeInsets.fromLTRB(12, 8, 8, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(label, style: labelStyle),
                  if (helpTitle != null && helpMessage != null) ...[
                    const SizedBox(width: 2),
                    // Stays interactive inside the InkWell — its own tap wins.
                    FieldHelpIcon(
                      helpTitle: helpTitle!,
                      helpMessage: helpMessage!,
                      size: 16,
                    ),
                  ],
                  const Spacer(),
                  // Same 18px box as the pencil it stands in for, so the header
                  // does not reflow for the length of the save.
                  if (saving)
                    const NTripiRingLoader(size: 18)
                  else
                    Icon(Icons.edit_outlined, size: 18, color: nt.forest),
                ],
              ),
              const SizedBox(height: 6),
              // Dimmed rather than blanked: the old value is still the true one
              // until the PATCH answers, and an empty row would read as cleared.
              AnimatedOpacity(
                duration: const Duration(milliseconds: 150),
                opacity: saving ? 0.4 : 1,
                child: child,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Description (read-only) ─────────────────────────────────────────────────
// The owner sees _DescriptionEditRow instead.
class _DescriptionRow extends StatelessWidget {
  final String description;
  final String itineraryId;

  const _DescriptionRow({required this.description, required this.itineraryId});

  @override
  Widget build(BuildContext context) {
    return _InfoBox(
      icon: Icons.notes_rounded,
      label: AppLocalizations.of(context)!.descriptionLabel,
      children: [
        const SizedBox(height: 2),
        TranslatableText(
          anchor: (contentType: 'itinerary', contentId: itineraryId),
          contentType: 'itinerary',
          contentId: itineraryId,
          field: 'description',
          original: description,
          // Up to 10,000 characters: about three lines, then "view more".
          builder: (context, text) =>
              FoldedMarkdown(text, maxLines: 3, expandOnTextTap: true),
        ),
      ],
    );
  }
}

// ─── Description edit row ────────────────────────────────────────────────────
// Shown only in edit mode: a tappable summary that opens the shared markdown
// editor.
class _DescriptionEditRow extends StatelessWidget {
  final String? description;
  final VoidCallback onTap;

  const _DescriptionEditRow({required this.description, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final hasText = description != null && description!.trim().isNotEmpty;

    return _EditableInfoBox(
      label: l10n.descriptionLabel,
      helpTitle: l10n.descriptionLabel,
      helpMessage: l10n.descriptionHelp,
      onTap: onTap,
      // A plain preview of the opening lines: the editor shows the rest, and
      // a 10,000-character text drawn in full would push the trip off screen.
      child: hasText
          ? Text(
              markdownPlainText(description!),
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodyMedium,
            )
          : Text(
              l10n.addDescriptionLabel,
              style: TextStyle(color: Theme.of(context).hintColor),
            ),
    );
  }
}

/// The cover's height below the status bar when its title fits at its foot.
const double _coverHeight = 240;

// ─── Cover hero (full-bleed, at least 240 px) ───────────────────────────────
// Back button top-left; share / edit / done top-right (glassmorphism).
// Visibility badge + title + location overlay at the bottom. A title too long
// for that grows the cover rather than climbing into the buttons.
// A tap on the cover opens it full screen in the profile's photo viewer, for
// anyone who can see the trip; the placeholder keeps its own tap.
class _CoverHero extends StatefulWidget {
  final String? coverUrl;
  final Itinerary itinerary;
  // Whether to render the EDIT chrome (tune + pencil) instead of the viewer's
  // flag button. Ownership no longer answers this — an editor gets the pencil
  // and never the flag, which is what keeps the two roles disjoint.
  final bool canEdit;
  final bool editMode;
  // Attached to the Edit details button so the add-cover hint can point at it.
  final GlobalKey editDetailsButtonKey;
  // Attached to the Edit pencil so the long-press tip can point at it.
  final GlobalKey enterEditButtonKey;
  // Attached to the Share button, which the share popup points at.
  final GlobalKey shareButtonKey;
  final VoidCallback onBack;
  final VoidCallback? onShare;
  // Viewer-only (non-owner) report action; null hides the flag button.
  final VoidCallback? onReport;
  // Owner-only: opens the settings form (cover, visibility, editors, delete).
  // Null for a granted editor, which is also what hides the tune button.
  final VoidCallback? onEditDetails;
  final VoidCallback? onEnterEdit;
  final VoidCallback? onExitEdit;
  // Owner-only tap on the placeholder cover (null makes it inert for viewers).
  // A cover that shows opens full screen instead, whoever taps it.
  final VoidCallback? onCoverTap;
  // Owner shortcut in read mode: long-press the hero to open the edit form.
  final VoidCallback? onLongPressEdit;

  const _CoverHero({
    required this.coverUrl,
    required this.itinerary,
    required this.canEdit,
    required this.editMode,
    required this.editDetailsButtonKey,
    required this.enterEditButtonKey,
    required this.shareButtonKey,
    required this.onBack,
    this.onShare,
    this.onReport,
    this.onEditDetails,
    this.onEnterEdit,
    this.onExitEdit,
    this.onCoverTap,
    this.onLongPressEdit,
  });

  @override
  State<_CoverHero> createState() => _CoverHeroState();
}

class _CoverHeroState extends State<_CoverHero> {
  bool _imgError = false;

  @override
  Widget build(BuildContext context) {
    final topPad = MediaQuery.of(context).padding.top;
    final itinerary = widget.itinerary;

    // Cover image or branded trip-map placeholder
    final Widget picture;
    if (widget.coverUrl != null &&
        widget.coverUrl!.isNotEmpty &&
        !_imgError) {
      // A tap opens the cover in the viewer a profile's photo uses, grown
      // out of the tap point; a screen reader's tap opens it from the
      // centre (its TapUpDetails would carry no position).
      picture = Semantics(
        container: true,
        button: true,
        label: AppLocalizations.of(context)!.coverImageLabel,
        onTap: () =>
            showFullscreenImage(context, imageUrl: widget.coverUrl!),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          excludeFromSemantics: true,
          onTapUp: (details) => showFullscreenImage(context,
              imageUrl: widget.coverUrl!,
              sourcePosition: details.globalPosition),
          child: CachedNetworkImage(
            imageUrl: widget.coverUrl!,
            cacheManager: NtripiImageCacheManager(),
            fit: BoxFit.cover,
            errorWidget: (_, __, ___) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (mounted) setState(() => _imgError = true);
              });
              // pill mid-frame — clear of the glass buttons above and the
              // title/badge overlay below
              return const ItineraryCoverPlaceholder(
                  labelAlignment: Alignment(0, 0.1));
            },
          ),
        ),
      );
    } else {
      picture = GestureDetector(
        // opaque: the trip-map CustomPaint doesn't hit-test, so without
        // this only the label pill would register the tap
        behavior: HitTestBehavior.opaque,
        onTap: widget.onCoverTap,
        child: const ItineraryCoverPlaceholder(
            labelAlignment: Alignment(0, 0.1)),
      );
    }

    return LongPressToEdit(
      onEdit: widget.onLongPressEdit,
      // Sized by the chrome and title in flow; the picture fills what they need.
      child: Stack(
        children: [
          Positioned.fill(child: picture),

          // Gradient overlay: dark at top + bottom, transparent in middle.
          // IgnorePointer: a BoxDecoration hit-tests as opaque, which would
          // swallow taps meant for the cover or the placeholder below.
          Positioned.fill(
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: [0.0, 0.3, 0.6, 1.0],
                  colors: [
                    // constant ink scrim — always sits over the cover image
                    NtripiBrand.scrimInk.withValues(alpha: 0.4),
                    NtripiBrand.scrimInk.withValues(alpha: 0),
                    NtripiBrand.scrimInk.withValues(alpha: 0),
                    NtripiBrand.scrimInk.withValues(alpha: 0.7),
                  ],
                ),
              ),
            ),
          ),
          ),

          ConstrainedBox(
            constraints: BoxConstraints(minHeight: _coverHeight + topPad),
            child: Padding(
            padding: EdgeInsets.only(top: topPad),
            child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
          // Top chrome: back button left, actions right
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
            child: Row(
              children: [
                if (widget.editMode) ...[
                  // Leading edge — the opposite end from the pencil that turned
                  // edit mode on, so the two never land under the same thumb.
                  _GlassButton(
                    icon: Icons.check_rounded,
                    onTap: widget.onExitEdit,
                  ),
                  const Spacer(),
                ] else ...[
                  _GlassButton(
                    icon: Icons.arrow_back_rounded,
                    onTap: widget.onBack,
                  ),
                  const Spacer(),
                  if (widget.onShare != null) ...[
                    _GlassButton(
                      key: widget.shareButtonKey,
                      icon: Icons.share_rounded,
                      onTap: widget.onShare,
                    ),
                    const SizedBox(width: 6),
                  ],
                  if (!widget.canEdit && widget.onReport != null) ...[
                    _GlassButton(
                      icon: Icons.flag_outlined,
                      onTap: widget.onReport,
                    ),
                    const SizedBox(width: 6),
                  ],
                  if (widget.canEdit) ...[
                    // Keyed off the callback, not canEdit: this widget renders
                    // what it is given and never infers who may open what.
                    if (widget.onEditDetails != null) ...[
                      _GlassButton(
                        key: widget.editDetailsButtonKey,
                        icon: Icons.tune_rounded,
                        onTap: widget.onEditDetails,
                      ),
                      const SizedBox(width: 6),
                    ],
                    EditPencilButton(
                      key: widget.enterEditButtonKey,
                      onTap: widget.onEnterEdit,
                      iconSize: 22,
                    ),
                  ],
                ],
              ],
            ),
          ),

          // Bottom overlay: visibility badge + title + location
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                VisibilityBadge(visibility: itinerary.visibility, onDark: true),
                const SizedBox(height: 8),
                TranslatableText(
                  anchor: (contentType: 'itinerary', contentId: itinerary.id),
                  contentType: 'itinerary',
                  contentId: itinerary.id,
                  field: 'title',
                  original: itinerary.title,
                  enabled: !widget.editMode,
                  builder: (context, title) => Text(
                    title,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: NtripiBrand.chrome,
                      letterSpacing: -0.3,
                      height: 1.1,
                    ),
                  ),
                ),
              ],
            ),
          ),
            ],
            ),
            ),
          ),
        ],
      ),
    );
  }
}

// Centered place-pin + caption shown when an itinerary has no stops.
// [onAction] adds the owner's call-to-action button; null keeps it inert for viewers.
class _EmptyStopsPlaceholder extends StatelessWidget {
  final String text;
  final String actionLabel;
  final VoidCallback? onAction;

  const _EmptyStopsPlaceholder({
    required this.text,
    required this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    final nt = context.nt;
    return Column(
      children: [
        Icon(Icons.place_outlined, size: 48, color: nt.text3),
        const SizedBox(height: 12),
        Text(text),
        if (onAction != null) ...[
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: onAction,
            icon: const Icon(Icons.add_location_alt_outlined, size: 18),
            label: Text(actionLabel),
            style: FilledButton.styleFrom(
              backgroundColor: nt.forest,
              foregroundColor: nt.surface,
              padding:
                  const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            ),
          ),
        ],
      ],
    );
  }
}

// Small frosted-glass icon button for the hero overlay.
class _GlassButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;

  const _GlassButton({super.key, required this.icon, this.onTap});

  @override
  Widget build(BuildContext context) {
    final nt = context.nt;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          // dark tint ensures visibility against any cover image, incl. white
          color: nt.buttonTransparent,
          borderRadius: BorderRadius.circular(NtripiRadius.icon),
          border: Border.all(color: NtripiBrand.chrome.withValues(alpha: 0.2)),
        ),
        alignment: Alignment.center,
        child: Icon(icon, color: NtripiBrand.chrome, size: 22),
      ),
    );
  }
}

// Visibility badge styled for the dark hero overlay.
// ─── Owner row ────────────────────────────────────────────────────────────────
// Owner avatar + name + personal rating (viewer) + community rating.
// Avatar + name (left) taps → the owner's profile.
// Community rating (right) taps → ratings screen.
// Personal rating (middle) taps → rate dialog.
class _OwnerRow extends ConsumerWidget {
  final User owner;
  final Itinerary itinerary;
  final String itineraryId;

  const _OwnerRow({
    required this.owner,
    required this.itinerary,
    required this.itineraryId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final nt = context.nt;
    final ratingAvg = itinerary.ratingAvg;
    final myRating = ref.watch(myRatingProvider(itineraryId)).value;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
      child: Row(
        children: [
          Expanded(
            // The target hugs the photo and the name, so the empty width
            // before the ratings opens nothing.
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: OpensProfile(
                userId: owner.id,
                circle: false,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AvatarInitials(
                      name: owner.nameForDisplay,
                      avatarUrl: owner.avatarUrl,
                      userId: null, // the photo and the name open it as one
                      size: 36,
                    ),
                    const SizedBox(width: 10),
                    Flexible(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            owner.nameForDisplay,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: nt.bark,
                            ),
                          ),
                          Text(
                            owner.handle,
                            style: TextStyle(fontSize: 11, color: nt.text2),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // ── Viewer's personal rating ────────────────────────────────────
          OfflineGate(
            builder: (online) => GestureDetector(
            onTap: !online
                ? null
                : () => showRateItineraryDialog(
                      context,
                      ref,
                      itineraryId: itineraryId,
                      current: myRating,
                    ),
            child: myRating != null
                ? Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ...List.generate(
                          5,
                          (i) => Icon(
                                i < myRating.stars
                                    ? Icons.star_rounded
                                    : Icons.star_outline_rounded,
                                size: 14,
                                color: i < myRating.stars
                                    ? nt.rating(myRating.stars.toDouble())
                                    : nt.text3,
                              )),
                      const SizedBox(width: 4),
                      Icon(Icons.person_rounded,
                          size: 11, color: nt.forest),
                    ],
                  )
                : Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(NtripiRadius.pill),
                      border: Border.all(color: nt.forest),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.star_rounded,
                            size: 13, color: nt.forest),
                        const SizedBox(width: 4),
                        Text(
                          AppLocalizations.of(context)!.rateIt,
                          style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: nt.forest),
                        ),
                      ],
                    ),
                  ),
            ),
          ),

          const SizedBox(width: 10),
          Container(width: 1.1, height: 8, color: nt.bark),
          const SizedBox(width: 10),
          // ── Community rating ────────────────────────────────────────────
          GestureDetector(
            onTap: () => context.push('/itineraries/$itineraryId/ratings'),
            child: ratingAvg != null
                ? Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.people_rounded,
                          size: 11, color: nt.forest),
                      const SizedBox(width: 4),
                      Icon(Icons.star_rounded,
                          size: 13, color: nt.rating(ratingAvg)),
                      const SizedBox(width: 4),
                      Text(
                        ratingAvg.toStringAsFixed(1),
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: nt.rating(ratingAvg),
                        ),
                      ),
                      Text(
                        ' (${itinerary.ratingCount})',
                        style: TextStyle(
                            fontSize: 11,
                            color: nt.text3,
                            fontWeight: FontWeight.w500),
                      ),
                    ],
                  )
                : Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.star_outline_rounded, size: 14, color: nt.text3),
                      SizedBox(width: 4),
                      Text('—', style: TextStyle(fontSize: 12, color: nt.text3)),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

// ─── Recommended period ───────────────────────────────────────────────────────
// The author's "best time to visit", between the meta chips and the description.
// Read-only variant; the owner sees _RecommendedPeriodEditRow instead.
class _RecommendedPeriodRow extends StatelessWidget {
  final RecommendedPeriod period;
  final String itineraryId;

  const _RecommendedPeriodRow({required this.period, required this.itineraryId});

  @override
  Widget build(BuildContext context) {
    final nt = context.nt;
    final l10n = AppLocalizations.of(context)!;
    final localeName = l10n.localeName;
    final dates = period.dateLabel(localeName);
    final weekdays = period.weekdaysLabel(l10n, localeName);
    final note = period.note?.trim();

    return _InfoBox(
      icon: Icons.event_available_rounded,
      label: l10n.bestTimeToVisit,
      children: [
        // Dates and weekdays are independent — an author may give only one,
        // so each line renders on its own terms.
        if (dates != null) ...[
          const SizedBox(height: 2),
          Text(
            dates,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: nt.bark,
            ),
          ),
        ],
        if (weekdays != null) ...[
          const SizedBox(height: 2),
          Text(
            weekdays,
            style: TextStyle(fontSize: 12.5, color: nt.text2),
          ),
        ],
        if (note != null && note.isNotEmpty) ...[
          const SizedBox(height: 4),
          TranslatableText(
            anchor: (contentType: 'itinerary', contentId: itineraryId),
            contentType: 'itinerary',
            contentId: itineraryId,
            field: 'recommended_period_note',
            // Untrimmed: the same string the toggle's member names.
            original: period.note!,
            // Up to 4,000 characters in the description's markdown: two
            // lines, then "view more".
            builder: (context, text) => FoldedMarkdown(
              text.trim(),
              maxLines: 2,
              expandOnTextTap: true,
              style: TextStyle(fontSize: 12.5, color: nt.text2),
            ),
          ),
        ],
      ],
    );
  }
}

// Edit-mode variant. Always rendered for the owner, even with nothing set —
// otherwise an empty period is invisible and the feature is undiscoverable
// outside the Edit details form.
class _RecommendedPeriodEditRow extends StatelessWidget {
  final RecommendedPeriod? period;
  final VoidCallback onTap;

  /// The PATCH behind [onTap] is still in flight. The row goes on showing the
  /// value the server holds — the edit is not saved yet, and swapping early
  /// would claim otherwise and then quietly swap back if the save failed.
  final bool saving;

  const _RecommendedPeriodEditRow({
    required this.period,
    required this.onTap,
    this.saving = false,
  });

  @override
  Widget build(BuildContext context) {
    final nt = context.nt;
    final l10n = AppLocalizations.of(context)!;
    final localeName = l10n.localeName;
    final dates = period?.dateLabel(localeName);
    final weekdays = period?.weekdaysLabel(l10n, localeName);
    final note = period?.note?.trim();
    final hasAny = period != null && !period!.isEmpty;

    return _EditableInfoBox(
      label: l10n.bestTimeToVisit,
      onTap: onTap,
      saving: saving,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!hasAny)
            Text(
              l10n.addBestTimeToVisit,
              style: TextStyle(color: Theme.of(context).hintColor),
            )
          else ...[
            if (dates != null)
              Text(
                dates,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: nt.bark,
                ),
              ),
            if (weekdays != null)
              Text(weekdays,
                  style: TextStyle(fontSize: 12.5, color: nt.text2)),
            if (note != null && note.isNotEmpty)
              Text(
                markdownPlainText(note),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 12.5, color: nt.text2),
              ),
          ],
        ],
      ),
    );
  }
}

// ─── Recommended time to spend (edit mode) ────────────────────────────────────
// Always rendered in edit mode, like the best-time row: an unset value is what
// makes the feature findable. The length chip shows it to readers.
class _RecommendedTimeEditRow extends StatelessWidget {
  final int? minutes;
  final VoidCallback onTap;

  /// The PATCH behind [onTap] is still in flight; the row keeps showing the
  /// value the server holds until it answers.
  final bool saving;

  const _RecommendedTimeEditRow({
    required this.minutes,
    required this.onTap,
    this.saving = false,
  });

  @override
  Widget build(BuildContext context) {
    final nt = context.nt;
    final l10n = AppLocalizations.of(context)!;
    final minutes = this.minutes;

    return _EditableInfoBox(
      label: l10n.recommendedTimeLabel,
      helpTitle: l10n.recommendedTimeLabel,
      helpMessage: l10n.recommendedTimeHelp,
      onTap: onTap,
      saving: saving,
      child: minutes == null
          ? Text(
              l10n.addRecommendedTime,
              style: TextStyle(color: Theme.of(context).hintColor),
            )
          : Text(
              l10n.recommendedTimeAtLeast(formatDurationLong(minutes, l10n)),
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: nt.bark,
              ),
            ),
    );
  }
}

// ─── Detail meta chip ─────────────────────────────────────────────────────────
class _DetailMetaChip extends StatelessWidget {
  final IconData icon;
  final String label;

  const _DetailMetaChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    final nt = context.nt;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        // bark (ink), not shadow: a translucent fill must flip per theme, else
        // black-on-dark makes the pill vanish against the dark surface.
        color: nt.bark.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(NtripiRadius.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: nt.bark),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: nt.bark,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Route pill button ────────────────────────────────────────────────────────
// Forest-tinted sibling of EditPencilButton — nt.editBlue is reserved for Edit
// affordances, and opening an external map app must stay usable offline.
class _RoutePillButton extends StatelessWidget {
  final VoidCallback onTap;
  final String tooltip;

  const _RoutePillButton({required this.onTap, required this.tooltip});

  @override
  Widget build(BuildContext context) {
    final nt = context.nt;
    return Tooltip(
      message: tooltip,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(NtripiRadius.icon),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: nt.mist,
              borderRadius: BorderRadius.circular(NtripiRadius.icon),
              border: Border.all(color: nt.forest.withValues(alpha: 0.13)),
            ),
            child:
                Icon(Icons.directions_rounded, size: 20, color: nt.forest),
          ),
        ),
      ),
    );
  }
}

// ─── Bookmark pill button ─────────────────────────────────────────────────────
// Sibling of _RoutePillButton — forest/mist so the two adjacent buttons match.
// Gated by OfflineGate because saving is a mutation; filled ⇔ outlined tracks
// the saved state read from isItinerarySavedProvider.
class _BookmarkPillButton extends StatelessWidget {
  final bool saved;
  final VoidCallback onTap;

  const _BookmarkPillButton({required this.saved, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final nt = context.nt;
    final l10n = AppLocalizations.of(context)!;
    return OfflineGate(
      builder: (online) => Tooltip(
        message: saved ? l10n.unsaveItineraryTooltip : l10n.saveItineraryTooltip,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: online ? onTap : null,
            borderRadius: BorderRadius.circular(NtripiRadius.icon),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: nt.mist,
                borderRadius: BorderRadius.circular(NtripiRadius.icon),
                border: Border.all(color: nt.forest.withValues(alpha: 0.13)),
              ),
              child: Icon(
                saved ? Icons.bookmark : Icons.bookmark_border,
                size: 20,
                color: nt.forest,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ─── List / Map pill toggle ───────────────────────────────────────────────────
class _SegmentToggle extends StatelessWidget {
  final bool showMap;
  final void Function(bool showMap) onChanged;

  const _SegmentToggle({required this.showMap, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final nt = context.nt;
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: nt.mist,
        borderRadius: BorderRadius.circular(NtripiRadius.toggle),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _Tab(
              icon: Icons.list_rounded,
              active: !showMap,
              onTap: () => onChanged(false)),
          _Tab(
              icon: Icons.map_rounded,
              active: showMap,
              onTap: () => onChanged(true)),
        ],
      ),
    );
  }
}

class _Tab extends StatelessWidget {
  final IconData icon;
  final bool active;
  final VoidCallback onTap;

  const _Tab({required this.icon, required this.active, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final nt = context.nt;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        width: 36,
        height: 28,
        decoration: BoxDecoration(
          color: active ? nt.surface : Colors.transparent,
          borderRadius: BorderRadius.circular(NtripiRadius.inset),
          boxShadow: active
              ? [
                  BoxShadow(
                    color: nt.shadow.withValues(alpha: 0.08),
                    blurRadius: 2,
                    offset: const Offset(0, 1),
                  )
                ]
              : null,
        ),
        alignment: Alignment.center,
        child: Icon(
          icon,
          size: 16,
          color: active ? nt.forest : nt.text2,
        ),
      ),
    );
  }
}

// ─── Rate this trip CTA ───────────────────────────────────────────────────────
// Owners can't rate their own trip — they get the blue "edit" CTA instead.
class _RateCta extends ConsumerWidget {
  final String itineraryId;
  final Itinerary itinerary;
  final bool isOwner;
  final VoidCallback onEdit;

  const _RateCta({
    required this.itineraryId,
    required this.itinerary,
    required this.isOwner,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final nt = context.nt;
    if (isOwner) {
      return SizedBox(
        width: double.infinity,
        child: FilledButton.icon(
          onPressed: onEdit,
          icon: const Icon(Icons.edit_rounded, size: 18),
          label: Text(AppLocalizations.of(context)!.editYourItinerary),
          style: FilledButton.styleFrom(
            backgroundColor: nt.editBlue,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(NtripiRadius.button)),
          ),
        ),
      );
    }
    final myRating = ref.watch(myRatingProvider(itineraryId)).value;
    return SizedBox(
      width: double.infinity,
      child: OfflineGate(
        builder: (online) => FilledButton.icon(
          onPressed: !online
              ? null
              : () => showRateItineraryDialog(
                    context,
                    ref,
                    itineraryId: itineraryId,
                    current: myRating,
                  ),
          icon: const Icon(Icons.star_rounded, size: 18),
          label: Text(myRating != null
              ? AppLocalizations.of(context)!.updateYourRating
              : AppLocalizations.of(context)!.rateThisTrip),
          style: FilledButton.styleFrom(
            backgroundColor: nt.forest,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(NtripiRadius.button)),
          ),
        ),
      ),
    );
  }
}

/// The trip page above its stop list while arrange mode is on: dimmed, and
/// deaf to touch. Always built, so the sections keep their state either way.
class _InertWhileArranging extends StatelessWidget {
  const _InertWhileArranging({required this.arranging, required this.slivers});

  final bool arranging;
  final List<Widget> slivers;

  @override
  Widget build(BuildContext context) => SliverIgnorePointer(
        ignoring: arranging,
        sliver: SliverAnimatedOpacity(
          opacity: arranging ? 0.35 : 1,
          duration: const Duration(milliseconds: 150),
          sliver: SliverMainAxisGroup(slivers: slivers),
        ),
      );
}


/// The trip page's Map view: Google's directions through one point per track
/// (Maps Embed, free), or the place itself when there is only one. Display
/// only — a tap opens the trip in Google Maps: the route sheet, as the route
/// button does, or the one place. Stops nothing locates (a short link, a place
/// Google lost) are left out and counted.
class _TripRouteMap extends StatelessWidget {
  final TripRoute route;
  final VoidCallback? onOpen;

  const _TripRouteMap({required this.route, required this.onOpen});

  @override
  Widget build(BuildContext context) {
    final nt = context.nt;
    final l10n = AppLocalizations.of(context)!;
    final language = GoogleEmbed.languageOf(context);
    final points = route.points;
    final shown = GoogleEmbed.capRoute(points);
    final Uri? url = switch (shown.length) {
      0 => null,
      1 => GoogleEmbed.point(shown.single, language),
      _ => GoogleEmbed.directions(shown, language),
    };
    final notes = [
      if (points.length > shown.length)
        l10n.routeTruncated(GoogleEmbed.maxRoutePoints),
      if (route.unmapped > 0) l10n.tripMapStopsNotShown(route.unmapped),
    ];
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(NtripiRadius.card),
            child: url == null
                ? Container(
                    key: ItineraryDetailScreen.tripMapEmptyKey,
                    height: 120,
                    color: nt.mist,
                    alignment: Alignment.center,
                    child: Text(l10n.tripMapEmpty,
                        style: TextStyle(fontSize: 13, color: nt.text2)),
                  )
                // One button for a screen reader, as the trip's cover is: the
                // map's own page would only read out Google's frame.
                : Semantics(
                    key: ItineraryDetailScreen.tripMapKey,
                    button: true,
                    label: shown.length == 1
                        ? l10n.linkPreviewOpensInMaps
                        : l10n.openRouteInMaps,
                    onTap: onOpen,
                    excludeSemantics: true,
                    child: GestureDetector(
                      onTap: onOpen,
                      excludeFromSemantics: true,
                      child: GoogleMapEmbed(url: url, height: 200),
                    ),
                  ),
          ),
          for (final note in notes)
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 6, 4, 0),
              child: Text(note,
                  style: TextStyle(fontSize: 12, color: nt.text2)),
            ),
        ],
      ),
    );
  }
}
