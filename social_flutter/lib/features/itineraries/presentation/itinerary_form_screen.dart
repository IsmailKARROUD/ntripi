// presentation/itinerary_form_screen.dart — Create or edit an itinerary header.
//
// Shared by two flows controlled by ItineraryFormMode:
//
//   CREATE  — user fills the form and taps Save. One request: POST /itineraries
//             (JSON) without a cover, POST /itineraries/form (multipart) with
//             one — so a refused cover creates nothing, and the form stays open
//             with its fields and the picked image for another try.
//
//   EDIT    — form is pre-filled from itineraryDetailProvider (already cached).
//             One request: PATCH /itineraries/{id}/form carries the fields and
//             the owner's cover change under one If-Match and one edit claim.
//             The cover used to go first, on its own; it moved updated_at, and
//             the field save behind it was refused as stale.
//             Open to the owner AND to a granted editor, but they see different
//             screens. The server accepts title, currency and the recommended
//             period from an editor; cover, visibility, the editor list and
//             delete are owner-gated, so those controls are hidden rather than
//             offered and left to 403. `visibility` must be absent from the
//             PATCH body for a non-owner — the server rejects the key, not the
//             value. Where the owner gets the danger zone, an editor gets the
//             way out that is actually theirs: removing themselves.
//             The route is directly addressable (web URL, deep link), which is
//             why the refusal lives on the screen and not only on the button
//             that opens it.

import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ntripi/core/api/api_client.dart';
import 'package:ntripi/core/cache/image_cache.dart';
import 'package:ntripi/core/services/currency.dart';
import 'package:ntripi/core/services/sfx_service.dart';
import 'package:ntripi/core/text/text_limits.dart';
import 'package:ntripi/core/ui/app_theme.dart';
import 'package:ntripi/core/ui/destructive_actions.dart';
import 'package:ntripi/features/itineraries/domain/itinerary.dart';
import 'package:ntripi/features/itineraries/domain/recommended_period.dart';
import 'package:ntripi/features/itineraries/presentation/widgets/cover_image_field.dart';
import 'package:ntripi/features/itineraries/presentation/recommended_period_screen.dart';
import 'package:ntripi/features/itineraries/presentation/editors_screen.dart';
import 'package:ntripi/features/itineraries/presentation/visibility_screen.dart';
import 'package:ntripi/features/itineraries/providers/edit_lock_provider.dart';
import 'package:ntripi/features/itineraries/providers/itinerary_providers.dart';
import 'package:ntripi/features/profile/providers/profile_provider.dart';
import 'package:ntripi/l10n/app_localizations.dart';
import 'package:ntripi/shared/widgets/duration_picker_sheet.dart';
import 'package:ntripi/shared/utils/duration_format.dart';
import 'package:ntripi/shared/widgets/content_column.dart';
import 'package:ntripi/shared/widgets/editorial_widgets.dart';
import 'package:ntripi/shared/widgets/keyboard_avoidance.dart';
import 'package:ntripi/shared/widgets/loaders.dart';
import 'package:ntripi/shared/widgets/offline_gate.dart';
import 'package:ntripi/shared/widgets/saving_overlay.dart';
import 'package:ntripi/shared/widgets/text_rules.dart';
import 'package:flutter/services.dart';
import 'dart:convert';

/// Whether this form is creating a new itinerary or editing an existing one.
enum ItineraryFormMode { create, edit }

/// Maps each visibility level to its wire-format string for API payloads.
const _visibilityToString = {
  ItineraryVisibility.public: 'public',
  ItineraryVisibility.followers: 'followers',
  ItineraryVisibility.restricted: 'restricted',
  ItineraryVisibility.onlyMe: 'only_me',
};

class ItineraryFormScreen extends ConsumerStatefulWidget {
  /// Null in create mode; the itinerary ID in edit mode.
  final String? itineraryId;

  const ItineraryFormScreen({super.key, this.itineraryId});

  ItineraryFormMode get mode =>
      itineraryId == null ? ItineraryFormMode.create : ItineraryFormMode.edit;

  @override
  ConsumerState<ItineraryFormScreen> createState() =>
      _ItineraryFormScreenState();
}

class _ItineraryFormScreenState extends ConsumerState<ItineraryFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  // The title as stored (edit mode), so an old link in it never holds Save
  // back until it is edited — the server refuses a link only in changed text.
  String? _storedTitle;
  RuledField get _titleField => RuledField(_titleController,
      rules: const TextRules(TextLimits.itineraryTitle), initial: _storedTitle);
  final _titleFocusNode = FocusNode();
  List<Currency> _currencies = [];

  String? _currency = 'EUR';

  ItineraryVisibility _visibility = ItineraryVisibility.public;
  RecommendedPeriod? _recommendedPeriod;
  // The recommended time to spend, in minutes; null = not set.
  int? _recommendedDurationMin;
  bool _saving = false;
  // An editor's self-revoke is in flight.
  bool _leaving = false;
  // Set once self-removal succeeded. Unsaved edits are edits we are no longer
  // allowed to save, so the discard guard must not stand between the user and
  // the exit — and it would swallow the result the detail screen is waiting on.
  bool _leftAsEditor = false;
  // Guards _initFromProvider so rebuilds don't overwrite the user's edits.
  bool _initialized = false;
  // Create-mode only: collapses cover image + BASICS so the user only sees
  // the mandatory title until they expand. Defaults handle a no-touch save.
  bool _showOptional = false;

  // Cover image state — sent with the fields when the form is saved.
  Uint8List? _pendingImageBytes;
  String? _pendingImageFilename;
  bool _removeExistingImage = false;

  Future<void> loadCurrencies() async {
    try {
      // 1. Load the string
      final String response =
          await rootBundle.loadString('assets/data/currencies.json');

      // 2. Decode and cast
      final List<dynamic> data = json.decode(response);

      // 3. Filter the raw maps FIRST, then convert to Dart objects
      final currencies = data
          .where((item) => item['type'] == 'currency') // <-- Optimization here
          .map((item) => Currency.fromJson(item))
          .toList();

      // 4. Sort
      currencies.sort((a, b) => a.code.compareTo(b.code));

      // 5. Update State
      setState(() {
        _currencies = currencies;
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(
                AppLocalizations.of(context)!.currenciesLoadFailed(e.toString()))),
      );
    }
  }

  // static const _currencies = ['EUR', 'USD', 'GBP', 'MAD', 'Other'];

  // Baseline of all user-editable fields, captured once the form is populated.
  // Compared against the live values to detect unsaved edits before leaving.
  List<Object?>? _initialSnapshot;

  @override
  void initState() {
    super.initState();
    loadCurrencies();
    if (widget.mode == ItineraryFormMode.edit) {
      // postFrameCallback: setState can't be called during initState itself.
      // Covers the ordinary case, where the detail provider is already loaded
      // because the user came from the detail screen. The ref.listen in build
      // covers the other one — see there.
      WidgetsBinding.instance.addPostFrameCallback((_) => _initFromProvider());
    } else {
      _initialSnapshot = _snapshot();
    }
  }

  // _currencies is the dropdown source list, not user input — excluded here.
  List<Object?> _snapshot() => [
        _titleController.text,
        _currency,
        _visibility,
        // Compared by value — RecommendedPeriod/PeriodWindow implement ==.
        _recommendedPeriod,
        _recommendedDurationMin,
        _pendingImageBytes != null,
        _removeExistingImage,
      ];

  bool get _isDirty {
    final base = _initialSnapshot;
    if (base == null) return false;
    final now = _snapshot();
    if (now.length != base.length) return true;
    for (var i = 0; i < now.length; i++) {
      if (now[i] != base[i]) return true;
    }
    return false;
  }

  Future<bool> _confirmDiscard() async {
    if (!_isDirty) return true;
    final l10n = AppLocalizations.of(context)!;
    return confirmDestructiveAction(
      context: context,
      icon: Icons.logout,
      title: l10n.discardChangesTitle,
      message: l10n.discardChangesMessage,
      confirmLabel: l10n.discardButton,
      cancelLabel: l10n.keepEditingButton,
    );
  }

  void _initFromProvider() {
    final itinerary =
        ref.read(itineraryDetailProvider(widget.itineraryId!)).value;
    if (itinerary == null || _initialized) return;
    setState(() {
      _titleController.text = itinerary.title;
      _storedTitle = itinerary.title;
      // Straight from the server, never validated against _currencies: that
      // list loads asynchronously and is usually still empty here, and the
      // stored value is always a real ISO code anyway. 'Other' is a create-mode
      // sentinel — seeding it here made every edit save rewrite the currency to
      // EUR.
      _currency = itinerary.currency;
      _visibility = itinerary.visibility;
      _recommendedPeriod = itinerary.recommendedPeriod;
      _recommendedDurationMin = itinerary.recommendedDurationMin;
      _initialized = true;
    });
    // Capture baseline after fields are populated, so opening to edit and
    // leaving without changes does not trigger the discard dialog.
    _initialSnapshot = _snapshot();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _titleFocusNode.dispose();
    super.dispose();
  }

  // Every way out of the form. A cold entry straight to its URL (a web reload)
  // has nothing underneath, and pop() then throws a GoError — an Error, which
  // `on Exception` in _save does not catch, so a successful save left the form
  // open with no message.
  void _close([Object? result]) {
    if (context.canPop()) {
      context.pop(result);
    } else {
      context.go(widget.itineraryId == null
          ? '/itineraries'
          : '/itineraries/${widget.itineraryId}');
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    // Edit mode with an untouched form: the save would write nothing, so
    // sending it can only fail (lost edit lock, stale ETag) and strand the user
    // on a screen with no changes to save — and it would bump updated_at, 412ing
    // every other open client over a no-op. Requires a captured baseline: with
    // _initialSnapshot still null the form was never populated and _isDirty
    // reads false even for text the user typed.
    if (widget.mode == ItineraryFormMode.edit &&
        _initialSnapshot != null &&
        !_isDirty) {
      _close();
      return;
    }

    setState(() => _saving = true);
    try {
      final data = {
        'title': _titleController.text.trim(),
        // Description is edited on its own screen (the shared markdown editor) —
        // the form must not send it, or it would clobber it with a stale value.
        // 'Other' is a UI-only placeholder; fall back to EUR for the API.
        'currency': _currency == 'Other' ? 'EUR' : _currency,
        // Owner-only, and the server refuses the KEY rather than the value —
        // sending `visibility: null` from an editor 403s exactly as sending a
        // real one does, so it has to be absent entirely.
        if (_ownsItinerary(watch: false))
          'visibility': _visibilityToString[_visibility],
        // Unlike the description, the period IS edited in this form, so sending
        // it is correct. toPayload always emits all three keys, so clearing a
        // part reaches the server as an explicit null rather than "don't touch".
        ...(_recommendedPeriod ?? const RecommendedPeriod()).toPayload(),
        // Edited here too, and sent like the period: null clears it.
        'recommended_duration_min': _recommendedDurationMin,
      };

      if (widget.mode == ItineraryFormMode.create) {
        // One request with or without a cover. A refused cover fails the whole
        // create, so the catch below keeps the form open with all of it intact.
        // The trip's screen opens on the create's answer — no GET of it.
        final id =
            await ref.read(myItinerariesProvider.notifier).addItinerary(
                  data,
                  coverBytes: _pendingImageBytes,
                  coverFilename: _pendingImageFilename,
                );
        if (!mounted) return;
        // justCreated → detail screen opens the first-stop form on top of itself once.
        context.go('/itineraries/$id', extra: {'justCreated': true});
      } else {
        // One request: the fields and the owner's cover change, checked under
        // one If-Match. Read before the await — the screen may be gone after.
        final id = widget.itineraryId!;
        final notifier = ref.read(itineraryDetailProvider(id).notifier);
        final coverBefore = ref.read(itineraryDetailProvider(id)).value?.coverImageUrl;
        final eviction = ref.read(imageCacheEvictionProvider);
        final coverChanged = _removeExistingImage || _pendingImageBytes != null;
        final updated = await notifier.saveForm(
          data,
          coverBytes: _pendingImageBytes,
          coverFilename: _pendingImageFilename,
          removeCover: _removeExistingImage,
        );
        // The cover's key never changes on a replacement: the URL from before
        // the save and the one after (a removal has none) both go stale.
        if (coverChanged) {
          await eviction.evict([coverBefore, updated.coverImageUrl]);
        }
        if (!mounted) return;
        _close();
      }
    } on Exception catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(extractErrorMessage(e as dynamic, AppLocalizations.of(context)!))),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _deleteItinerary() async {
    final itinerary =
        ref.read(itineraryDetailProvider(widget.itineraryId!)).value;
    final router = GoRouter.of(context);
    final messenger = ScaffoldMessenger.of(context);
    // Captured with the others: this screen unmounts on success, so the widget
    // ref must not be read after the await.
    final sfx = ref.read(sfxServiceProvider);

    final l10n = AppLocalizations.of(context)!;
    final title = itinerary?.title ?? l10n.thisItineraryFallback;
    final confirmed = await confirmTypedDestructiveAction(
      context: context,
      title: l10n.deleteItineraryFormTitle,
      message: l10n.deleteItineraryFormMessage(title),
      requiredText: title,
      hintText: title,
    );
    if (!confirmed || !mounted) return;
    // Drive the existing SavingOverlay so the loader blocks the screen until
    // the network delete resolves. Left true on success — the screen unmounts.
    setState(() => _saving = true);
    try {
      await ref
          .read(myItinerariesProvider.notifier)
          .removeItinerary(widget.itineraryId!);
      // After the network call, never on confirm — a failed delete must not
      // sound like a successful one. Not awaited: the cue outlives the route.
      unawaited(sfx.play(Sfx.deleteItinerary));
      if (!mounted) return;
      router.go('/itineraries');
    } on Exception catch (e) {
      if (mounted) setState(() => _saving = false);
      messenger.showSnackBar(
        SnackBar(content: Text(extractErrorMessage(e as dynamic, AppLocalizations.of(context)!))),
      );
    }
  }

  /// Hand back edit rights on somebody else's trip — the editor's counterpart
  /// to the owner's delete. The owner-driven revoke and this share one endpoint,
  /// which is lock-free and needs no If-Match: walking away is not editing.
  Future<void> _leaveAsEditor() async {
    final l10n = AppLocalizations.of(context)!;
    final currentUserId = ref.read(myProfileProvider).value?.id;
    if (currentUserId == null) return;
    // Tier 2, not Tier 1: an undo snackbar would be a lie — only the owner can
    // grant edit rights, so the leaver cannot put this back themselves.
    final confirmed = await confirmDestructiveAction(
      context: context,
      icon: Icons.edit_off_rounded,
      title: l10n.editorsLeaveTitle,
      message: l10n.editorsLeaveMessage,
      confirmLabel: l10n.editorsLeaveConfirm,
    );
    if (!confirmed || !mounted) return;

    setState(() => _leaving = true);
    try {
      await ref
          .read(editorsProvider(widget.itineraryId!).notifier)
          .leave(currentUserId);
      // The server already dropped any claim of ours; this clears the local
      // token and stops the heartbeat. A no-op when we were not holding one.
      await ref.read(editLockProvider(widget.itineraryId!).notifier).release();
    } catch (e) {
      if (!mounted) return;
      setState(() => _leaving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(extractErrorMessage(e, l10n))),
      );
      return;
    }
    if (!mounted) return;
    setState(() {
      _leaving = false;
      _leftAsEditor = true; // opens the PopScope guard below
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(l10n.editorsLeft)),
    );
    // `true` tells the detail screen underneath to leave edit mode; its trip
    // already says can_edit false (leave). View access is untouched, so the
    // trip itself stays open behind us.
    _close(true);
  }

  // ── Picker helpers ──────────────────────────────────────────────────────────

  Future<void> _showCurrencyPicker() async {
    final picked = await showModalBottomSheet<String>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (ctx) => _CurrencyPickerSheet(
        currencies: _currencies,
        selected: _currency,
      ),
    );
    if (picked != null && mounted) setState(() => _currency = picked);
  }

  Future<void> _showVisibilityPicker() async {
    final picked = await Navigator.push<ItineraryVisibility>(
      context,
      MaterialPageRoute(
        builder: (_) => VisibilityScreen(
          initial: _visibility,
          itineraryId: widget.itineraryId, // null in create mode
        ),
      ),
    );
    if (picked != null && mounted) setState(() => _visibility = picked);
  }

  Future<void> _openEditors() async {
    final result = await context.push<EditorsScreenResult>(
        '/itineraries/${widget.itineraryId}/editors');
    // The grant was refused until the trip is visible to them; the owner asked
    // to change who can see it, and that picker lives here.
    if (result == EditorsScreenResult.openVisibility && mounted) {
      await _showVisibilityPicker();
    }
  }

  Future<void> _showRecommendedPeriodPicker() async {
    final picked = await Navigator.push<RecommendedPeriod>(
      context,
      MaterialPageRoute(
        builder: (_) => RecommendedPeriodScreen(initial: _recommendedPeriod),
      ),
    );
    if (picked == null || !mounted) return;
    // An all-empty result means the user cleared it — keep null as the single
    // "unset" representation so the dirty check and the payload agree.
    setState(() => _recommendedPeriod = picked.isEmpty ? null : picked);
  }

  Future<void> _showRecommendedTimePicker() async {
    final initial = durationPartsOf(_recommendedDurationMin);
    // No minutes wheel: a whole trip's minimum is days and hours.
    final picked = await showDurationPickerSheet(
      context: context,
      title: AppLocalizations.of(context)!.recommendedTimeLabel,
      days: initial.days,
      hours: initial.hours,
    );
    if (picked == null || !mounted) return;
    // Every wheel at zero clears it: null stays the one "not set".
    setState(() => _recommendedDurationMin = minutesOrNull(picked));
  }

  // ── Build ────────────────────────────────────────────────────────────────────

  /// Whose trip this is. False while either side is still loading, so every
  /// owner-only control below is hidden until we can prove ownership — the
  /// conservative direction: an owner briefly missing their delete button
  /// costs a rebuild, an editor briefly offered it costs a 403.
  ///
  /// [watch] because ref.watch is build-only: the form has to re-render when
  /// the profile or the detail resolves, and _save has to ask again from a
  /// callback, where watching would throw.
  bool _ownsItinerary({required bool watch}) {
    if (widget.mode == ItineraryFormMode.create) return true;
    final id = widget.itineraryId!;
    final profile =
        watch ? ref.watch(myProfileProvider) : ref.read(myProfileProvider);
    final detail = watch
        ? ref.watch(itineraryDetailProvider(id))
        : ref.read(itineraryDetailProvider(id));
    final currentUserId = profile.value?.id;
    final itinerary = detail.value;
    if (currentUserId == null || itinerary == null) return false;
    return itinerary.userId == currentUserId;
  }

  /// True only on evidence: an itinerary that has loaded, owned by somebody
  /// else, that the server has not granted us edit rights on. A profile or a
  /// detail still loading falls through to the form — refusing on a value we
  /// have not read yet would lock the owner out of their own trip on a cold
  /// deep link.
  bool get _blockedNonEditor {
    if (widget.mode != ItineraryFormMode.edit) return false;
    final currentUserId = ref.watch(myProfileProvider).value?.id;
    final itinerary =
        ref.watch(itineraryDetailProvider(widget.itineraryId!)).value;
    if (currentUserId == null || itinerary == null) return false;
    return itinerary.userId != currentUserId && !itinerary.canEdit;
  }

  @override
  Widget build(BuildContext context) {
    final nt = context.nt;
    final l10n = AppLocalizations.of(context)!;
    if (widget.mode == ItineraryFormMode.edit) {
      // The post-frame seed in initState finds nothing when the detail is still
      // loading — a cold deep link straight to /edit, where nobody visited the
      // detail screen first. It is one-shot, so without this the form would sit
      // on its defaults forever and the first save would overwrite the header
      // with them. Fires outside the build phase, so _initFromProvider's
      // setState is safe; _initialized makes the double call a no-op.
      ref.listen(itineraryDetailProvider(widget.itineraryId!), (_, next) {
        if (next.hasValue) _initFromProvider();
      });
    }
    if (_blockedNonEditor) return const _CannotEditNotice();
    // Until the detail arrives the form holds nothing but its defaults, so the
    // best-time row would read "Not set" about a trip that has one. An
    // AsyncError is not loading, so it still falls through to the old text
    // rather than spinning forever; a background refresh keeps hasValue, so a
    // populated row never flickers back.
    final detail = widget.mode == ItineraryFormMode.edit
        ? ref.watch(itineraryDetailProvider(widget.itineraryId!))
        : null;
    final periodLoading = detail != null && detail.isLoading && !detail.hasValue;
    final isOwner = _ownsItinerary(watch: true);
    final visLabel = _visibility.label(l10n);
    final visIcon = _visibilityIcon(_visibility);
    final visColor = _visibilityColor(_visibility, nt);
    // Only the title is mandatory at creation — hide the rest behind a toggle
    // so first-time users can save fast. Edit mode always shows everything.
    final bool collapseOptional =
        widget.mode == ItineraryFormMode.create && !_showOptional;

    return PopScope(
      // Block the back gesture/button while there are unsaved edits; the
      // callback then offers a discard confirmation. The save flow uses
      // context.go/pop directly, so it is unaffected by this guard.
      canPop: (!_isDirty && !_saving) || _leftAsEditor,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        if (await _confirmDiscard() && context.mounted) _close();
      },
      child: SavingOverlay(
        saving: _saving,
        child: Scaffold(
      backgroundColor: nt.surface,
      body: ContentColumn(
        child: Column(children: [
        SafeArea(
          bottom: false,
          child: EditorialTopBar(
            title: widget.mode == ItineraryFormMode.create
                ? l10n.newItinerary
                : l10n.editItinerary,
            actions: [
              if (_saving)
                const Padding(
                  padding: EdgeInsets.all(16),
                  child: NTripiRingLoader(size: 20),
                )
              else
                OfflineGate(
                  builder: (online) => TextRulesGate(
                    fields: [_titleField],
                    builder: (context, ok) => TextButton(
                      onPressed: online && ok ? _save : null,
                      child: Text(
                        l10n.save,
                        style: TextStyle(
                          color: online && ok ? nt.forest : nt.text3,
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        const EditorialDivider(),
        Expanded(
        child: Form(
          key: _formKey,
          child: ListView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.only(bottom: 40),
            children: [
              // ── Title  ───────────────────────────────────────────
              const SizedBox(height: 12),
              SectionCard(
                children: [
                  // Title field — opaque GestureDetector so taps on the label
                  // and empty space in the padded column also focus the input.
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: _titleFocusNode.requestFocus,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 13, 16, 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.itineraryTitleLabel,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: nt.text2,
                              letterSpacing: 0.4,
                            ),
                          ),
                          const SizedBox(height: 4),
                          TextRulesField(
                            field: _titleField,
                            child: TextFormField(
                              controller: _titleController,
                              focusNode: _titleFocusNode,
                              decoration: InputDecoration(
                                border: InputBorder.none,
                                enabledBorder: InputBorder.none,
                                focusedBorder: InputBorder.none,
                                errorBorder: InputBorder.none,
                                focusedErrorBorder: InputBorder.none,
                                isDense: true,
                                contentPadding: EdgeInsets.zero,
                                hintText: l10n.itineraryTitleHint,
                                hintStyle: TextStyle(
                                    color: nt.text3, fontWeight: FontWeight.w500),
                              ),
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: nt.bark,
                              ),
                              validator: (v) => (v == null || v.trim().isEmpty)
                                  ? l10n.itineraryTitleRequired
                                  : null,
                              textInputAction: TextInputAction.next,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              // ── Optional fields toggle (create mode only) ─────────────────
              if (widget.mode == ItineraryFormMode.create)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
                  child: Align(
                    alignment: Alignment.center,
                    child: InkWell(
                      onTap: () =>
                          setState(() => _showOptional = !_showOptional),
                      borderRadius: BorderRadius.circular(NtripiRadius.tile),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 8),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              _showOptional
                                  ? Icons.expand_less
                                  : Icons.expand_more,
                              size: 16,
                              color: nt.forest,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              _showOptional
                                  ? l10n.hideOptionalFields
                                  : l10n.showOptionalFields,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: nt.forest,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              if (!collapseOptional) ...[
                // ── Cover image slot ────────────────────────────────────────
                // Owner-only: the form route refuses a cover change from anyone
                // else, and every upload spends a paid moderation scan.
                if (isOwner)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                    child: CoverImageField(
                      initialUrl: widget.mode == ItineraryFormMode.edit
                          ? ref
                              .read(
                                  itineraryDetailProvider(widget.itineraryId!))
                              .value
                              ?.coverImageUrl
                          : null,
                      // Re-seed the field from parent state so the preview
                      // persists across optional-fields collapse/expand.
                      initialBytes: _pendingImageBytes,
                      initialFilename: _pendingImageFilename,
                      initialRemoved: _removeExistingImage,
                      onImageSelected: (bytes, filename) => setState(() {
                        _pendingImageBytes = bytes;
                        _pendingImageFilename = filename;
                        _removeExistingImage = false;
                      }),
                      onImageRemoved: () => setState(() {
                        _pendingImageBytes = null;
                        _pendingImageFilename = null;
                        _removeExistingImage = true;
                      }),
                    ),
                  ),

                // ── Basics ──────────────────────────────────────────────────
                SectionLabel(label: l10n.formSectionBasics),
                SectionCard(
                  children: [
                    _PickerRow(
                      icon: Icons.payments_rounded,
                      label: l10n.formLabelCurrency,
                      // 'Other' is an internal sentinel — show it localized.
                      value: _currency == 'Other'
                          ? l10n.otherOption
                          : (_currency ?? 'EUR'),
                      onTap: _showCurrencyPicker,
                    ),
                    const FieldDivider(),
                    _PickerRow(
                      icon: Icons.event_available_rounded,
                      label: l10n.formLabelBestTime,
                      value: _recommendedPeriod
                              ?.shortLabel(l10n, l10n.localeName) ??
                          l10n.periodNotSet,
                      loading: periodLoading,
                      onTap: _showRecommendedPeriodPicker,
                    ),
                    const FieldDivider(),
                    _PickerRow(
                      icon: Icons.schedule_rounded,
                      label: l10n.formLabelRecommendedTime,
                      value: switch (_recommendedDurationMin) {
                        final minutes? => l10n.recommendedTimeAtLeast(
                            formatDurationLong(minutes, l10n)),
                        null => l10n.notSet,
                      },
                      // Like Best time: a statement about what the server
                      // holds, so nothing before the trip has loaded.
                      loading: periodLoading,
                      onTap: _showRecommendedTimePicker,
                    ),
                    // Both owner-only, and the last two rows, so an editor's
                    // Basics card simply ends after the recommended time — no
                    // dangling divider. Who can see the trip is the owner's decision and
                    // is not part of editing its content (the PATCH 403s on the
                    // key alone); granting edit rights is not delegable.
                    if (isOwner) ...[
                      const FieldDivider(),
                      _PickerRow(
                        icon: visIcon,
                        label: l10n.formLabelWhoCanSee,
                        value: visLabel,
                        iconColor: visColor,
                        onTap: _showVisibilityPicker,
                      ),
                      // Edit mode only: granting edit rights needs an itinerary
                      // that exists, and the server rejects an editor who cannot
                      // yet see it — both unanswerable during create.
                      if (widget.mode == ItineraryFormMode.edit) ...[
                        const FieldDivider(),
                        _PickerRow(
                          icon: Icons.edit_note_rounded,
                          label: l10n.editorsTitle,
                          value: '',
                          onTap: _openEditors,
                        ),
                      ],
                    ],
                  ],
                ),
              ],
              const SizedBox(height: 48),
              // ── Danger zone (edit mode) ───────────────────────────────────
              // Owner and editor get the same chrome — the row inside differs
              // because an editor cannot delete the trip, so the equivalent way
              // out is giving up the pen. Last on the page on purpose: it should
              // cost a deliberate scroll, never a mis-tap near Save.
              if (widget.mode == ItineraryFormMode.edit) ...[
                SectionLabel(
                    label: l10n.formSectionDangerZone, color: nt.ratingRed),
                SectionCard(
                  children: [
                    OfflineGate(
                      builder: (online) => isOwner
                          ? _PickerRow(
                              icon: Icons.delete_outline_rounded,
                              label: l10n.formLabelDeleteItinerary,
                              value: l10n.formDeleteItineraryHint,
                              iconColor: nt.ratingRed,
                              onTap:
                                  (_saving || !online) ? null : _deleteItinerary,
                            )
                          : _PickerRow(
                              icon: Icons.edit_off_rounded,
                              label: l10n.editorsLeaveRowLabel,
                              value: l10n.editorsLeaveRowTitle,
                              iconColor: nt.ratingRed,
                              onTap: (_leaving || _saving || !online)
                                  ? null
                                  : _leaveAsEditor,
                            ),
                    ),
                  ],
                ),
              ],

              //   const SizedBox(height: 16),
            ],
          ),
        ),
        ),
        ]),
      ),
        ),
      ),
    );
  }
}

// ─── Form-level private widgets ───────────────────────────────────────────────

/// Shown instead of the form when somebody who may neither own nor edit this
/// itinerary reaches `/itineraries/{id}/edit` directly. A plain refusal with a
/// way back, not a silent pop: a screen that vanishes on arrival reads as a
/// crash.
class _CannotEditNotice extends StatelessWidget {
  const _CannotEditNotice();

  @override
  Widget build(BuildContext context) {
    final nt = context.nt;
    final l10n = AppLocalizations.of(context)!;
    return ContentPage(child: Scaffold(
      backgroundColor: nt.surface,
      appBar: AppBar(
        backgroundColor: nt.surface,
        title: Text(l10n.editItinerary),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.lock_outline_rounded, size: 40, color: nt.text3),
              const SizedBox(height: 12),
              Text(
                // Reuses the wording the API's own itinerary_not_owner refusal
                // already carries in all six locales.
                l10n.apiErrorItineraryNotOwner,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 15, color: nt.text2),
              ),
            ],
          ),
        ),
      ),
    ));
  }
}




class _PickerRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color? iconColor;
  final VoidCallback? onTap;

  /// Shows a loader in the value slot and refuses the tap. The value slot is a
  /// statement about what the server holds, so before that arrives a
  /// placeholder is the only honest thing to put there — and a picker opened on
  /// a null initial lets the user clear a value they were never shown.
  final bool loading;

  const _PickerRow({
    required this.icon,
    required this.label,
    required this.value,
    this.iconColor,
    this.onTap,
    this.loading = false,
  });

  @override
  Widget build(BuildContext context) {
    final nt = context.nt;
    final tint = iconColor ?? nt.forest;
    return InkWell(
      onTap: loading ? null : onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
        child: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: nt.mist,
                borderRadius: BorderRadius.circular(NtripiRadius.icon),
              ),
              alignment: Alignment.center,
              child: Icon(icon, size: 16, color: tint),
            ),
            const SizedBox(width: 12),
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
                  const SizedBox(height: 2),
                  // 18px matches the ~19px line box of the value text it
                  // stands in for, so the row does not jump on the swap.
                  if (loading)
                    const NTripiRingLoader(size: 18)
                  else
                    Text(
                      value,
                      // A summary: a long best-time note must not grow the row.
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: nt.bark,
                      ),
                    ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              size: 20,
              // The row is not tappable while loading — the affordance says so.
              color: loading ? nt.text3.withValues(alpha: 0.4) : nt.text3,
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Currency picker bottom sheet ────────────────────────────────────────────
class _CurrencyPickerSheet extends StatefulWidget {
  final List<Currency> currencies;
  final String? selected;

  const _CurrencyPickerSheet(
      {required this.currencies, required this.selected});

  @override
  State<_CurrencyPickerSheet> createState() => _CurrencyPickerSheetState();
}

class _CurrencyPickerSheetState extends State<_CurrencyPickerSheet> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final nt = context.nt;
    final filtered = widget.currencies
        .where((c) =>
            c.code.toLowerCase().contains(_query.toLowerCase()) ||
            c.name.toLowerCase().contains(_query.toLowerCase()))
        .toList();

    // The search field autofocuses, so the sheet's fractions must apply to the
    // space above the keyboard or its lower rows sit under it.
    return AboveKeyboard(
      child: DraggableScrollableSheet(
      initialChildSize: 0.65,
      minChildSize: 0.4,
      maxChildSize: 0.9,
      expand: false,
      builder: (_, controller) => Column(
        children: [
          // Drag handle
          Center(
            child: Container(
              margin: const EdgeInsets.only(top: 10, bottom: 8),
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: nt.text3.withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(NtripiRadius.pill),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: TextField(
              autofocus: true,
              decoration: InputDecoration(
                hintText: AppLocalizations.of(context)!.currencySearchHint,
                prefixIcon: Icon(Icons.search_rounded, color: nt.forest),
                filled: true,
                fillColor: nt.sand,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(NtripiRadius.field),
                  borderSide: BorderSide(color: nt.border),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(NtripiRadius.field),
                  borderSide: BorderSide(color: nt.border),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(NtripiRadius.field),
                  borderSide: BorderSide(color: nt.forest, width: 1.5),
                ),
              ),
              onChanged: (v) => setState(() => _query = v),
            ),
          ),
          Expanded(
            child: ListView.builder(
              controller: controller,
              itemCount: filtered.length,
              itemBuilder: (_, i) {
                final c = filtered[i];
                final selected = c.code == widget.selected;
                return ListTile(
                  title: Text(
                    c.code,
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: selected ? nt.forest : nt.bark,
                    ),
                  ),
                  subtitle: Text(c.name,
                      style: TextStyle(color: nt.text2, fontSize: 12)),
                  trailing: selected
                      ? Icon(Icons.check_rounded,
                          color: nt.forest, size: 18)
                      : null,
                  onTap: () => Navigator.pop(context, c.code),
                );
              },
            ),
          ),
        ],
      ),
      ),
    );
  }
}

// ─── Visibility helpers ───────────────────────────────────────────────────────
// Labels come from ItineraryVisibility.label(l10n); the rounded icon variant
// below is specific to this screen's design.

IconData _visibilityIcon(ItineraryVisibility v) => switch (v) {
      ItineraryVisibility.public => Icons.public_rounded,
      ItineraryVisibility.followers => Icons.group_rounded,
      ItineraryVisibility.restricted => Icons.key_rounded,
      ItineraryVisibility.onlyMe => Icons.lock_rounded,
    };

Color _visibilityColor(ItineraryVisibility v, NtripiColors nt) => switch (v) {
      ItineraryVisibility.public => nt.canopy,
      ItineraryVisibility.followers => nt.text2,
      ItineraryVisibility.restricted => nt.ratingOrange,
      ItineraryVisibility.onlyMe => nt.text3,
    };
