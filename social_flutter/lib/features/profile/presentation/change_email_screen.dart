// features/profile/presentation/change_email_screen.dart
//
// Screen: /settings/change-email
// Changes the account's email address (email_change_service on the server). A
// link goes to the new address and another to the current one; the address
// changes once both are opened, within a day. Someone who can no longer open
// the current address ticks the switch instead: the change then waits 7 days,
// and the current address and this screen can cancel it until then.
// Re-authenticates like the delete-account screen: the password, or Google.

import 'dart:async';

import 'package:email_validator/email_validator.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:ntripi/core/api/api_client.dart';
import 'package:ntripi/core/api/api_endpoints.dart';
import 'package:ntripi/core/auth/google_signin_service.dart';
import 'package:ntripi/core/auth/google_web_button.dart';
import 'package:ntripi/core/providers/locale_provider.dart';
import 'package:ntripi/core/ui/app_theme.dart';
import 'package:ntripi/core/ui/destructive_actions.dart';
import 'package:ntripi/features/profile/domain/email_change.dart';
import 'package:ntripi/features/profile/providers/email_change_provider.dart';
import 'package:ntripi/features/profile/providers/profile_provider.dart';
import 'package:ntripi/l10n/app_localizations.dart';
import 'package:ntripi/shared/models/user.dart';
import 'package:ntripi/shared/widgets/content_column.dart';
import 'package:ntripi/shared/widgets/editorial_widgets.dart';
import 'package:ntripi/shared/widgets/loaders.dart';
import 'package:ntripi/shared/widgets/offline_gate.dart';
import 'package:ntripi/shared/widgets/reload_report.dart';
import 'package:ntripi/shared/widgets/saving_overlay.dart';

class ChangeEmailScreen extends ConsumerStatefulWidget {
  const ChangeEmailScreen({super.key});

  @override
  ConsumerState<ChangeEmailScreen> createState() => _ChangeEmailScreenState();
}

class _ChangeEmailScreenState extends ConsumerState<ChangeEmailScreen> {
  final _formKey = GlobalKey<FormState>();
  // The Google path checks this field alone: on an account with a password
  // and Google, the password field belongs to the other path, and checking
  // the whole form stopped the Google button at "password required".
  final _newAddressKey = GlobalKey<FormFieldState<String>>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _lostOld = false;
  bool _obscure = true;
  bool _busy = false;
  String? _error;
  // Web: Google's rendered button cannot be awaited, so it appears only once
  // the new address is valid, and its callback sends.
  bool _webGoogleShown = false;
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    // The change completes in a browser, from the links: read it again when
    // the person comes back to the app.
    _lifecycle = AppLifecycleListener(onResume: _readAgain);
    WidgetsBinding.instance.addPostFrameCallback((_) => _readAgain());
  }

  void _readAgain() {
    if (!mounted) return;
    // Already loaded (the profile editor's row holds it): read it again. Not
    // loaded: it is loading now, for the first time.
    if (ref.read(emailChangeProvider).hasValue) {
      unawaited(ref.read(emailChangeProvider.notifier).refresh());
    }
    unawaited(ref.read(myProfileProvider.notifier).refresh());
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _send({String? password, String? googleIdToken}) async {
    final l10n = AppLocalizations.of(context)!;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(emailChangeProvider.notifier).request(
            newEmail: _emailController.text.trim(),
            lostOldAddress: _lostOld,
            lang: ref.read(localeProvider).languageCode,
            password: password,
            googleIdToken: googleIdToken,
          );
      if (!mounted) return;
      _passwordController.clear();
      setState(() => _webGoogleShown = false);
    } catch (e) {
      if (!mounted) return;
      // The server's sign-up wording ("to create an account") reads wrong here.
      setState(() => _error = apiErrorCode(e) == 'email_unavailable'
          ? l10n.changeEmailUnavailable
          : extractErrorMessage(e, l10n));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _sendWithPassword() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    _send(password: _passwordController.text);
  }

  /// Phones: Google's picker for a fresh ID token, then send.
  Future<void> _sendWithGoogle(User user) async {
    if (!(_newAddressKey.currentState?.validate() ?? false)) return;
    final l10n = AppLocalizations.of(context)!;
    String? idToken;
    try {
      idToken = await ref.read(googleSignInServiceProvider).obtainIdToken();
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = switch (e) {
            // This device cannot run it: the password if there is one, else
            // the web app, whose Google button works in any browser.
            GoogleSignInUnavailableException() => user.hasPassword
                ? l10n.googleSignInUnavailableUsePassword
                : l10n.googleSignInUnavailableChangeEmailInBrowser(
                    addressAsTyped(kWebAppUrl)),
            GoogleSignInInterruptedException() => l10n.googleSignInInterrupted,
            _ => extractErrorMessage(e, l10n),
          });
      return;
    }
    if (idToken == null || !mounted) return; // the picker was closed
    await _send(googleIdToken: idToken);
  }

  Future<void> _cancel(EmailChange change) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await confirmDestructiveAction(
      context: context,
      title: l10n.changeEmailCancel,
      message: l10n.changeEmailCancelConfirm(change.newEmail),
      confirmLabel: l10n.changeEmailCancel,
      cancelLabel: l10n.changeEmailKeep,
      icon: Icons.undo_rounded,
    );
    if (!confirmed || !mounted) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(emailChangeProvider.notifier).cancel();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.changeEmailCancelled)),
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
    final change = ref.watch(emailChangeProvider);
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
                child: EditorialTopBar(title: l10n.changeEmailTitle),
              ),
              Container(height: 1, color: nt.border),
              Expanded(child: _body(context, l10n, profile, change)),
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
    AsyncValue<EmailChange?> change,
  ) {
    final nt = context.nt;
    final user = profile.value;
    if (user == null || !change.hasValue) {
      if (profile.hasError || change.hasError) {
        return RefreshableCenter(
          onRefresh: _retry,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                extractErrorMessage((profile.error ?? change.error)!, l10n),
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
    final pending = change.value;
    return RefreshIndicator(
      onRefresh: _retry,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _currentAddress(context, l10n, user.email ?? ''),
            const SizedBox(height: 20),
            if (pending == null)
              ..._form(context, l10n, user)
            else
              ..._pending(context, l10n, pending),
          ],
        ),
      ),
    );
  }

  Future<void> _retry() => reportReloads(context, [
        ref.read(emailChangeProvider.notifier).refresh(),
        ref.read(myProfileProvider.notifier).refresh(),
      ]);

  Widget _currentAddress(BuildContext context, AppLocalizations l10n, String email) {
    final nt = context.nt;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: nt.mist,
        borderRadius: BorderRadius.circular(NtripiRadius.tile),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.changeEmailCurrentLabel,
              style: TextStyle(fontSize: 12.5, color: nt.text2)),
          const SizedBox(height: 2),
          // An address reads left to right in every language.
          Text(email,
              textDirection: TextDirection.ltr,
              style: TextStyle(
                  fontSize: 15, fontWeight: FontWeight.w600, color: nt.bark)),
        ],
      ),
    );
  }

  List<Widget> _form(BuildContext context, AppLocalizations l10n, User user) {
    final nt = context.nt;
    final googleOnly = !user.hasPassword && user.hasGoogle;
    final dualMethod = user.hasPassword && user.hasGoogle;
    return [
      Text(l10n.changeEmailIntro, style: TextStyle(color: nt.text2, fontSize: 14)),
      // The server ends the Google sign-in with the change (it was the current
      // address's), so say before they start how they will sign in afterwards.
      if (user.hasGoogle) ...[
        const SizedBox(height: 12),
        Text(
          user.hasPassword
              ? l10n.changeEmailGoogleEndsWithPassword
              : l10n.changeEmailGoogleEndsNoPassword,
          style: TextStyle(color: nt.text2, fontSize: 14),
        ),
      ],
      const SizedBox(height: 20),
      Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextFormField(
              key: _newAddressKey,
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              autofillHints: const [AutofillHints.email],
              autocorrect: false,
              textInputAction:
                  user.hasPassword ? TextInputAction.next : TextInputAction.done,
              // The server refuses non-ASCII addresses (validators/email.py).
              inputFormatters: [
                FilteringTextInputFormatter.deny(RegExp(r'[^\x00-\x7F]')),
              ],
              autovalidateMode: AutovalidateMode.onUserInteraction,
              decoration: InputDecoration(
                labelText: l10n.changeEmailNewLabel,
                prefixIcon: const Icon(Icons.alternate_email_rounded),
              ),
              validator: (v) {
                final address = (v ?? '').trim();
                if (address.isEmpty) return l10n.registerEmailRequired;
                if (!EmailValidator.validate(address, false, false)) {
                  return l10n.registerEmailInvalid;
                }
                if (address.toLowerCase() == (user.email ?? '').toLowerCase()) {
                  return l10n.apiErrorEmailSameAsCurrent;
                }
                return null;
              },
            ),
            const SizedBox(height: 8),
            SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              value: _lostOld,
              onChanged: _busy ? null : (v) => setState(() => _lostOld = v),
              title: Text(l10n.changeEmailLostOld,
                  style: TextStyle(fontSize: 15, color: nt.bark)),
              subtitle: Text(l10n.changeEmailLostOldHelp,
                  style: TextStyle(fontSize: 13, color: nt.text2)),
            ),
            if (user.hasPassword) ...[
              const SizedBox(height: 8),
              TextFormField(
                controller: _passwordController,
                obscureText: _obscure,
                autofillHints: const [AutofillHints.password],
                textInputAction: TextInputAction.done,
                onFieldSubmitted: (_) => _sendWithPassword(),
                decoration: InputDecoration(
                  labelText: l10n.changeEmailPasswordLabel,
                  prefixIcon: const Icon(Icons.lock_outlined),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscure
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                      color: nt.text3,
                      size: 20,
                    ),
                    onPressed: () => setState(() => _obscure = !_obscure),
                  ),
                ),
                validator: (v) => (v == null || v.isEmpty)
                    ? l10n.registerPasswordRequired
                    : null,
              ),
            ],
          ],
        ),
      ),
      if (_error != null) ...[
        const SizedBox(height: 16),
        _errorBox(context, _error!),
      ],
      const SizedBox(height: 24),
      if (user.hasPassword)
        OfflineGate(
          builder: (online) => ElevatedButton(
            onPressed: (_busy || !online) ? null : _sendWithPassword,
            style: ElevatedButton.styleFrom(
              backgroundColor: nt.forest,
              foregroundColor: nt.surface,
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
            child: Text(l10n.changeEmailSubmit, style: const TextStyle(fontSize: 16)),
          ),
        ),
      if (googleOnly) ...[
        Text(l10n.changeEmailGoogleExplain,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, color: nt.text2)),
        const SizedBox(height: 12),
        _googleArea(context, l10n, user),
      ],
      if (dualMethod) ...[
        const SizedBox(height: 20),
        Text(l10n.changeEmailGoogleAlternative,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, color: nt.text2)),
        const SizedBox(height: 12),
        _googleArea(context, l10n, user),
      ],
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

  Widget _googleArea(BuildContext context, AppLocalizations l10n, User user) {
    final nt = context.nt;
    if (kIsWeb) {
      if (!_webGoogleShown) {
        return OfflineGate(
          builder: (online) => ElevatedButton(
            onPressed: (_busy || !online)
                ? null
                : () {
                    if (_newAddressKey.currentState?.validate() ?? false) {
                      setState(() => _webGoogleShown = true);
                    }
                  },
            style: ElevatedButton.styleFrom(
              backgroundColor: nt.forest,
              foregroundColor: nt.surface,
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
            child: Text(l10n.changeEmailGoogleButton,
                style: const TextStyle(fontSize: 16)),
          ),
        );
      }
      return OfflineGate(
        builder: (_) => GoogleWebButton(
          onIdToken: (idToken) => _send(googleIdToken: idToken),
          onError: (e) => setState(() => _error = extractErrorMessage(e, l10n)),
        ),
      );
    }
    return OfflineGate(
      builder: (online) => ElevatedButton(
        onPressed: (_busy || !online) ? null : () => _sendWithGoogle(user),
        style: ElevatedButton.styleFrom(
          backgroundColor: nt.forest,
          foregroundColor: nt.surface,
          padding: const EdgeInsets.symmetric(vertical: 16),
        ),
        child: Text(l10n.changeEmailGoogleButton,
            style: const TextStyle(fontSize: 16)),
      ),
    );
  }

  List<Widget> _pending(BuildContext context, AppLocalizations l10n, EmailChange change) {
    final nt = context.nt;
    final locale = Localizations.localeOf(context).toString();
    final String title;
    final String body;
    if (!change.waitMode) {
      title = l10n.changeEmailPendingBothTitle;
      body = l10n.changeEmailPendingBothBody(change.newEmail);
    } else if (change.newLinkSent) {
      title = l10n.changeEmailPendingLinkSentTitle;
      body = l10n.changeEmailPendingLinkSentBody(change.newEmail);
    } else {
      final day = change.availableAt ?? change.createdAt;
      title = l10n.changeEmailPendingWaitTitle(
          DateFormat.yMMMMd(locale).format(day.toLocal()));
      body = l10n.changeEmailPendingWaitBody(change.newEmail);
    }
    return [
      Text(title,
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: nt.bark)),
      const SizedBox(height: 8),
      Text(body, style: TextStyle(fontSize: 14, color: nt.text2)),
      if (!change.waitMode) ...[
        const SizedBox(height: 16),
        _status(context, change.oldConfirmed,
            change.oldConfirmed ? l10n.changeEmailOldApproved : l10n.changeEmailOldWaiting),
        const SizedBox(height: 8),
        _status(context, change.newConfirmed,
            change.newConfirmed ? l10n.changeEmailNewConfirmed : l10n.changeEmailNewWaiting),
      ],
      if (_error != null) ...[
        const SizedBox(height: 16),
        _errorBox(context, _error!),
      ],
      const SizedBox(height: 28),
      OfflineGate(
        builder: (online) => OutlinedButton(
          onPressed: (_busy || !online) ? null : () => _cancel(change),
          style: OutlinedButton.styleFrom(
            foregroundColor: nt.danger,
            padding: const EdgeInsets.symmetric(vertical: 16),
          ),
          child: Text(l10n.changeEmailCancel, style: const TextStyle(fontSize: 16)),
        ),
      ),
    ];
  }

  Widget _status(BuildContext context, bool done, String label) {
    final nt = context.nt;
    return Row(
      children: [
        Icon(done ? Icons.check_circle_rounded : Icons.schedule_rounded,
            size: 18, color: done ? nt.forest : nt.text3),
        const SizedBox(width: 8),
        Expanded(
          child: Text(label, style: TextStyle(fontSize: 14, color: nt.bark)),
        ),
      ],
    );
  }

  Widget _errorBox(BuildContext context, String message) {
    final nt = context.nt;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: nt.sand,
        borderRadius: BorderRadius.circular(NtripiRadius.tile),
        border: Border.all(color: nt.border),
      ),
      child: Row(
        children: [
          Icon(Icons.error_outline_rounded, color: nt.danger, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Text(message, style: TextStyle(color: nt.danger, fontSize: 13)),
          ),
        ],
      ),
    );
  }
}
