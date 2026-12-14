// features/profile/presentation/date_of_birth_screen.dart
//
// Screen: /settings/date-of-birth
// The account's date of birth, where it came from, and a request to correct
// it, which a moderator decides (dob_correction_service on the server). No
// proof of age is ever asked. A date under the minimum age is sent only after a
// warning the person confirms: the moderator then suspends the account, and the
// server deletes it 30 days later unless the person appeals.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ntripi/core/api/api_client.dart';
import 'package:ntripi/core/providers/locale_provider.dart';
import 'package:ntripi/core/ui/app_theme.dart';
import 'package:ntripi/core/ui/destructive_actions.dart';
import 'package:ntripi/features/profile/domain/dob_correction.dart';
import 'package:ntripi/features/profile/providers/dob_correction_provider.dart';
import 'package:ntripi/features/profile/providers/profile_provider.dart';
import 'package:ntripi/l10n/app_localizations.dart';
import 'package:ntripi/shared/models/user.dart';
import 'package:ntripi/shared/widgets/content_column.dart';
import 'package:ntripi/shared/widgets/date_of_birth_field.dart';
import 'package:ntripi/shared/widgets/editorial_widgets.dart';
import 'package:ntripi/shared/widgets/loaders.dart';
import 'package:ntripi/shared/widgets/offline_gate.dart';
import 'package:ntripi/shared/widgets/reload_report.dart';
import 'package:ntripi/shared/widgets/saving_overlay.dart';

/// Where the account's date came from, in the person's words; null when the
/// server sends none or a source this build does not know.
String? dobSourceLabel(AppLocalizations l10n, String? source) => switch (source) {
      'self' => l10n.dobSourceSelf,
      'google' => l10n.dobSourceGoogle,
      'corrected' => l10n.dobSourceCorrected,
      _ => null,
    };

class DateOfBirthScreen extends ConsumerStatefulWidget {
  const DateOfBirthScreen({super.key});

  @override
  ConsumerState<DateOfBirthScreen> createState() => _DateOfBirthScreenState();
}

class _DateOfBirthScreenState extends ConsumerState<DateOfBirthScreen> {
  final _formKey = GlobalKey<FormState>();
  DateTime? _picked;
  bool _busy = false;
  String? _error;
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    // A moderator decides on the dashboard: read it again when the person
    // comes back to the app.
    _lifecycle = AppLifecycleListener(onResume: _readAgain);
    WidgetsBinding.instance.addPostFrameCallback((_) => _readAgain());
  }

  void _readAgain() {
    if (!mounted) return;
    // Already loaded (the profile editor's row holds it): read it again. Not
    // loaded: it is loading now, for the first time.
    if (ref.read(dobCorrectionProvider).hasValue) {
      unawaited(ref.read(dobCorrectionProvider.notifier).refresh());
    }
    unawaited(ref.read(myProfileProvider.notifier).refresh());
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  Future<void> _send(User user) async {
    final l10n = AppLocalizations.of(context)!;
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final picked = _picked!;
    final current = user.dateOfBirth;
    if (current != null && DateUtils.isSameDay(picked, current)) {
      setState(() => _error = l10n.apiErrorDobSameAsCurrent);
      return;
    }
    // The server's half of this warning is confirm_under_minimum_age: it
    // refuses a date under the minimum age that carries no confirmation.
    final under = !DateOfBirthField.isOldEnough(picked);
    if (under) {
      final confirmed = await confirmDestructiveAction(
        context: context,
        title: l10n.dobCorrectionUnderageTitle(kMinimumAge),
        message: l10n.dobCorrectionUnderageBody(kMinimumAge, kUnderageErasureDays),
        confirmLabel: l10n.dobCorrectionUnderageSend,
        cancelLabel: l10n.cancel,
      );
      if (!confirmed || !mounted) return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(dobCorrectionProvider.notifier).request(
            dateOfBirth: picked,
            confirmUnderMinimumAge: under,
            lang: ref.read(localeProvider).languageCode,
          );
      if (mounted) setState(() => _picked = null);
    } catch (e) {
      if (mounted) setState(() => _error = extractErrorMessage(e, l10n));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _withdraw(DobCorrection correction) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await confirmDestructiveAction(
      context: context,
      title: l10n.dobCorrectionWithdraw,
      message: l10n.dobCorrectionWithdrawConfirm(
          formatBirthDate(context, correction.requestedDate)),
      confirmLabel: l10n.dobCorrectionWithdraw,
      cancelLabel: l10n.dobCorrectionKeep,
      icon: Icons.undo_rounded,
    );
    if (!confirmed || !mounted) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(dobCorrectionProvider.notifier).withdraw();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.dobCorrectionWithdrawn)),
      );
    } catch (e) {
      if (mounted) setState(() => _error = extractErrorMessage(e, l10n));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final nt = context.nt;
    final l10n = AppLocalizations.of(context)!;
    final profile = ref.watch(myProfileProvider);
    final correction = ref.watch(dobCorrectionProvider);
    return SavingOverlay(
      saving: _busy,
      tint: nt.surface,
      child: Scaffold(
        backgroundColor: nt.surface,
        body: ContentColumn(
          child: Column(
            children: [
              SafeArea(
                bottom: false,
                child: EditorialTopBar(title: l10n.dobCorrectionTitle),
              ),
              Container(height: 1, color: nt.border),
              Expanded(child: _body(context, l10n, profile, correction)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _body(
    BuildContext context,
    AppLocalizations l10n,
    AsyncValue<User> profile,
    AsyncValue<DobCorrection?> correction,
  ) {
    final nt = context.nt;
    final user = profile.value;
    if (user == null || !correction.hasValue) {
      if (profile.hasError || correction.hasError) {
        return RefreshableCenter(
          onRefresh: _retry,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                extractErrorMessage((profile.error ?? correction.error)!, l10n),
                textAlign: TextAlign.center,
                style: TextStyle(color: nt.danger),
              ),
              const SizedBox(height: 12),
              OutlinedButton(onPressed: _retry, child: Text(l10n.retry)),
            ],
          ),
        );
      }
      return const Center(child: NTripiRingLoader(size: 28));
    }
    final latest = correction.value;
    return RefreshIndicator(
      onRefresh: _retry,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _currentDate(context, l10n, user),
            const SizedBox(height: 20),
            if (latest != null && latest.isPending)
              ..._pending(context, l10n, latest)
            else
              ..._form(context, l10n, user, latest),
          ],
        ),
      ),
    );
  }

  Future<void> _retry() => reportReloads(context, [
        ref.read(dobCorrectionProvider.notifier).refresh(),
        ref.read(myProfileProvider.notifier).refresh(),
      ]);

  Widget _currentDate(BuildContext context, AppLocalizations l10n, User user) {
    final nt = context.nt;
    final date = user.dateOfBirth;
    final source = dobSourceLabel(l10n, user.dobSource);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: nt.mist,
        borderRadius: BorderRadius.circular(NtripiRadius.tile),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.dobCorrectionCurrentLabel,
              style: TextStyle(fontSize: 12.5, color: nt.text2)),
          const SizedBox(height: 2),
          Text(date == null ? '—' : formatBirthDate(context, date),
              style: TextStyle(
                  fontSize: 15, fontWeight: FontWeight.w600, color: nt.bark)),
          if (source != null) ...[
            const SizedBox(height: 2),
            Text(source, style: TextStyle(fontSize: 12.5, color: nt.text2)),
          ],
        ],
      ),
    );
  }

  List<Widget> _form(
    BuildContext context,
    AppLocalizations l10n,
    User user,
    DobCorrection? latest,
  ) {
    final nt = context.nt;
    final decided = latest?.decidedAt;
    final String? lastDecision = decided == null
        ? null
        : switch (latest!.status) {
            DobCorrectionStatus.approved =>
              l10n.dobCorrectionLastApproved(formatBirthDate(context, decided.toLocal())),
            DobCorrectionStatus.declined =>
              l10n.dobCorrectionLastDeclined(formatBirthDate(context, decided.toLocal())),
            _ => null,
          };
    return [
      if (lastDecision != null) ...[
        Text(lastDecision, style: TextStyle(color: nt.bark, fontSize: 14)),
        const SizedBox(height: 12),
      ],
      Text(l10n.dobCorrectionIntro, style: TextStyle(color: nt.text2, fontSize: 14)),
      const SizedBox(height: 20),
      Text(l10n.dobCorrectionNewLabel,
          style: TextStyle(fontSize: 12.5, color: nt.text2)),
      const SizedBox(height: 6),
      Form(
        key: _formKey,
        child: DateOfBirthField(
          value: _picked,
          enabled: !_busy,
          // The person may be telling the truth: the warning, not the field,
          // stands between a date under the minimum age and the moderator.
          refuseUnderMinimumAge: false,
          onChanged: (day) => setState(() {
            _picked = day;
            _error = null;
          }),
        ),
      ),
      if (_error != null) ...[
        const SizedBox(height: 16),
        FormErrorBox(_error!),
      ],
      const SizedBox(height: 24),
      OfflineGate(
        builder: (online) => ElevatedButton(
          onPressed: (_busy || !online) ? null : () => _send(user),
          style: ElevatedButton.styleFrom(
            backgroundColor: nt.forest,
            foregroundColor: nt.surface,
            padding: const EdgeInsets.symmetric(vertical: 16),
          ),
          child: Text(l10n.dobCorrectionSubmit, style: const TextStyle(fontSize: 16)),
        ),
      ),
      const SizedBox(height: 12),
      OutlinedButton(
        onPressed: _busy ? null : () => context.pop(),
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 16),
        ),
        child: Text(l10n.cancel, style: const TextStyle(fontSize: 16)),
      ),
    ];
  }

  List<Widget> _pending(
    BuildContext context,
    AppLocalizations l10n,
    DobCorrection correction,
  ) {
    final nt = context.nt;
    return [
      Text(l10n.dobCorrectionPendingTitle,
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: nt.bark)),
      const SizedBox(height: 8),
      Text(
        l10n.dobCorrectionPendingBody(
            formatBirthDate(context, correction.requestedDate)),
        style: TextStyle(fontSize: 14, color: nt.text2),
      ),
      if (correction.underMinimumAge) ...[
        const SizedBox(height: 12),
        Text(l10n.dobCorrectionPendingUnderage(kMinimumAge),
            style: TextStyle(fontSize: 14, color: nt.danger)),
      ],
      if (_error != null) ...[
        const SizedBox(height: 16),
        FormErrorBox(_error!),
      ],
      const SizedBox(height: 28),
      OfflineGate(
        builder: (online) => OutlinedButton(
          onPressed: (_busy || !online) ? null : () => _withdraw(correction),
          style: OutlinedButton.styleFrom(
            foregroundColor: nt.danger,
            padding: const EdgeInsets.symmetric(vertical: 16),
          ),
          child: Text(l10n.dobCorrectionWithdraw, style: const TextStyle(fontSize: 16)),
        ),
      ),
    ];
  }
}
