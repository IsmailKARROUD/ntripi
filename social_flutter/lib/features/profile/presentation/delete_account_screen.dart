// features/profile/presentation/delete_account_screen.dart
//
// Screen: /settings/delete-account
// Lets the authenticated user permanently delete their account.
// Re-authentication depends on account type (User.hasPassword):
//   • password accounts  → re-enter password
//   • passwordless (SSO) accounts → re-authenticate with the provider (Google
//     today; native picker on mobile, rendered GoogleWebButton on web)
// Both paths go through the type-to-confirm dialog first.

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ntripi/core/api/api_client.dart';
import 'package:ntripi/core/api/api_endpoints.dart';
import 'package:ntripi/core/auth/google_signin_service.dart';
import 'package:ntripi/core/auth/google_web_button.dart';
import 'package:ntripi/core/ui/app_theme.dart';
import 'package:ntripi/core/ui/destructive_actions.dart';
import 'package:ntripi/features/auth/providers/auth_provider.dart';
import 'package:ntripi/features/profile/data/profile_repository.dart';
import 'package:ntripi/features/profile/providers/profile_provider.dart';
import 'package:ntripi/l10n/app_localizations.dart';
import 'package:ntripi/shared/models/user.dart';
import 'package:ntripi/shared/widgets/content_column.dart';
import 'package:ntripi/shared/widgets/editorial_widgets.dart';
import 'package:ntripi/shared/widgets/field_help.dart';
import 'package:ntripi/shared/widgets/loaders.dart';
import 'package:ntripi/shared/widgets/offline_gate.dart';
import 'package:ntripi/shared/widgets/saving_overlay.dart';



class DeleteAccountScreen extends ConsumerStatefulWidget {
  const DeleteAccountScreen({super.key});

  @override
  ConsumerState<DeleteAccountScreen> createState() =>
      _DeleteAccountScreenState();
}

class _DeleteAccountScreenState extends ConsumerState<DeleteAccountScreen> {
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;
  bool _isLoading = false;
  String? _errorMessage;
  // Web-only: the Google button can't be awaited, so we gate its rendering
  // behind the type-to-confirm step by flipping this once the user confirms.
  bool _webConfirmed = false;

  @override
  void dispose() {
    _passwordController.dispose();
    super.dispose();
  }

  Future<bool> _confirmTyped() async {
    final l10n = AppLocalizations.of(context)!;
    return confirmTypedDestructiveAction(
      context: context,
      title: l10n.deleteAccountConfirmTitle,
      message: l10n.deleteAccountConfirmMessage,
      requiredText: l10n.deleteAccountRequiredText,
      confirmLabel: l10n.deleteAccountConfirmLabel,
      hintText: l10n.deleteAccountRequiredText,
    );
  }

  // ── Password account ──────────────────────────────────────────────────────

  Future<void> _confirmAndDeleteWithPassword() async {
    // Guard the blank field before the type-to-confirm step so the user isn't
    // made to type the confirmation phrase only to fail on an empty password.
    if (_passwordController.text.isEmpty) {
      setState(() => _errorMessage =
          AppLocalizations.of(context)!.deleteAccountEnterPasswordError);
      return;
    }
    if (!await _confirmTyped() || !mounted) return;
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final repo = ref.read(profileRepositoryProvider);
      await repo.deleteAccount(password: _passwordController.text);
      await _finishLoggedOut();
    } on PasswordIncorrectException {
      setState(() =>
          _errorMessage = AppLocalizations.of(context)!.deleteAccountPasswordError);
    } catch (_) {
      setState(() =>
          _errorMessage = AppLocalizations.of(context)!.deleteAccountGenericError);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // ── Passwordless (Google) account ─────────────────────────────────────────

  /// Mobile/desktop: confirm, then run the native Google picker for a fresh
  /// ID token and delete. (Web uses the rendered button + [_deleteWithGoogleToken].)
  Future<void> _confirmAndReauthGoogleMobile(User user) async {
    if (!await _confirmTyped() || !mounted) return;
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    String? idToken;
    try {
      idToken = await ref.read(googleSignInServiceProvider).obtainIdToken();
    } catch (e) {
      if (mounted) {
        final l10n = AppLocalizations.of(context)!;
        setState(() {
          _errorMessage = switch (e) {
            // Trying again can't help on this device: the password if the
            // account has one, else the web page that deletes by email link.
            GoogleSignInUnavailableException() => user.hasPassword
                ? l10n.googleSignInUnavailableUsePassword
                : l10n.googleSignInUnavailableDeleteInBrowser(
                    _deletionPageAddress()),
            GoogleSignInInterruptedException() => l10n.googleSignInInterrupted,
            _ => l10n.deleteAccountGenericError,
          };
          _isLoading = false;
        });
      }
      return;
    }
    if (idToken == null) {
      if (mounted) setState(() => _isLoading = false); // user canceled the picker
      return;
    }
    await _deleteWithGoogleToken(idToken);
  }

  /// The deletion page as a reader types it: host and path, no scheme
  /// (`ntripi.app/delete-account`).
  static String _deletionPageAddress() {
    final uri = Uri.parse(kDeleteAccountPageUrl);
    return '${uri.authority}${uri.path}';
  }

  /// Web: reveal the rendered Google button only after the type-to-confirm step.
  Future<void> _confirmGoogleWeb() async {
    if (await _confirmTyped() && mounted) {
      setState(() => _webConfirmed = true);
    }
  }

  /// Shared final step for both Google paths: delete with the fresh ID token.
  Future<void> _deleteWithGoogleToken(String idToken) async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final repo = ref.read(profileRepositoryProvider);
      await repo.deleteAccount(googleIdToken: idToken);
      await _finishLoggedOut();
    } catch (e) {
      if (mounted) {
        final l10n = AppLocalizations.of(context)!;
        // The one failure the user can fix: they picked a different Google
        // account in the picker than the one this Ntripi account belongs to.
        setState(() => _errorMessage = apiErrorCode(e) == 'google_account_mismatch'
            ? l10n.apiErrorGoogleAccountMismatch
            : l10n.deleteAccountGenericError);
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _finishLoggedOut() async {
    await ref.read(authNotifierProvider.notifier).logout();
    if (mounted) context.go('/login');
  }

  @override
  Widget build(BuildContext context) {
    final nt = context.nt;
    final l10n = AppLocalizations.of(context)!;
    final profileAsync = ref.watch(myProfileProvider);
    return SavingOverlay(
      saving: _isLoading,
      tint: nt.surface,
      child: Scaffold(
        backgroundColor: nt.surface,
        body: ContentColumn(
            child: Column(
              children: [
                SafeArea(
                  bottom: false,
                  child: EditorialTopBar(title: l10n.deleteAccountTitle),
                ),
                Container(height: 1, color: nt.border),
                Expanded(
                  child: profileAsync.when(
                    loading: () => const Center(child: NTripiRingLoader(size: 28)),
                    error: (_, _) => Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Text(
                          l10n.deleteAccountGenericError,
                          style: TextStyle(color: nt.danger),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                    data: (user) => _buildBody(context, l10n, user),
                  ),
                ),
              ],
            ),
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context, AppLocalizations l10n, User user) {
    final nt = context.nt;
    // Dual-method accounts (password + linked Google) get BOTH re-auth options:
    // the password path, then Google as an alternative below an OR divider.
    final dualMethod = user.hasPassword && user.hasGoogle;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _warningCard(l10n),
          const SizedBox(height: 32),

          // Re-auth prompt differs by account type.
          if (user.hasPassword)
            ..._passwordInputs(context, l10n)
          else
            _googleExplain(l10n),

          if (_errorMessage != null) ...[
            const SizedBox(height: 12),
            Text(
              _errorMessage!,
              style: TextStyle(color: nt.danger),
              textAlign: TextAlign.center,
            ),
          ],

          const SizedBox(height: 32),

          // Primary action for the account's own method.
          if (user.hasPassword)
            _passwordDeleteButton(l10n)
          else
            _googleActionArea(l10n, user),

          // Dual-method: offer Google as an alternative to the password.
          if (dualMethod) ...[
            const SizedBox(height: 20),
            _orDivider(l10n),
            const SizedBox(height: 20),
            Text(
              l10n.deleteAccountGoogleAlternative,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: nt.text2),
            ),
            const SizedBox(height: 12),
            _googleActionArea(l10n, user),
          ],

          const SizedBox(height: 12),

          OutlinedButton(
            onPressed: _isLoading ? null : () => context.pop(),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
            child: Text(l10n.cancel, style: const TextStyle(fontSize: 16)),
          ),
        ],
      ),
    );
  }

  Widget _warningCard(AppLocalizations l10n) {
    final nt = context.nt;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: nt.dangerTint,
        borderRadius: BorderRadius.circular(NtripiRadius.tile),
        border: Border.all(color: nt.danger.withValues(alpha: 0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.warning_amber_rounded, color: nt.danger),
              const SizedBox(width: 8),
              Text(
                l10n.deleteAccountCannotUndo,
                style: TextStyle(
                  color: nt.danger,
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            l10n.deleteAccountWillRemove,
            style: TextStyle(color: nt.text2, fontSize: 13),
          ),
          const SizedBox(height: 8),
          ...[
            l10n.deleteAccountBullet1,
            l10n.deleteAccountBullet2,
            l10n.deleteAccountBullet3,
          ].map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('• ', style: TextStyle(color: nt.text2)),
                  Expanded(
                    child: Text(
                      item,
                      style: TextStyle(color: nt.text2, fontSize: 13),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            l10n.deleteAccountNote,
            style: TextStyle(
              color: nt.danger,
              fontSize: 12,
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _passwordInputs(BuildContext context, AppLocalizations l10n) {
    return [
      Text(
        l10n.deleteAccountEnterPassword,
        style: Theme.of(context).textTheme.titleMedium,
      ),
      const SizedBox(height: 12),
      TextField(
        controller: _passwordController,
        obscureText: _obscurePassword,
        decoration: InputDecoration(
          label: LabelWithHelp(
            label: l10n.deleteAccountPasswordLabel,
            helpTitle: l10n.deleteAccountPasswordHelpTitle,
            helpMessage: l10n.deleteAccountPasswordHelpMessage,
          ),
          prefixIcon: const Icon(Icons.lock_outlined),
          suffixIcon: IconButton(
            icon: Icon(
              _obscurePassword
                  ? Icons.visibility_outlined
                  : Icons.visibility_off_outlined,
            ),
            onPressed: () =>
                setState(() => _obscurePassword = !_obscurePassword),
          ),
        ),
      ),
    ];
  }

  Widget _passwordDeleteButton(AppLocalizations l10n) {
    final nt = context.nt;
    return OfflineGate(
      builder: (online) => ElevatedButton(
        onPressed: (_isLoading || !online) ? null : _confirmAndDeleteWithPassword,
        style: ElevatedButton.styleFrom(
          backgroundColor: nt.danger,
          foregroundColor: nt.surface,
          padding: const EdgeInsets.symmetric(vertical: 16),
        ),
        child: _isLoading
            ? const NTripiRingLoader(size: 20)
            : Text(l10n.deleteAccountButton, style: const TextStyle(fontSize: 16)),
      ),
    );
  }

  Widget _orDivider(AppLocalizations l10n) {
    final nt = context.nt;
    return Row(
      children: [
        Expanded(child: Divider(color: nt.border)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Text(
            l10n.deleteAccountOrDivider,
            style: TextStyle(
              color: nt.text2,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        Expanded(child: Divider(color: nt.border)),
      ],
    );
  }

  Widget _googleExplain(AppLocalizations l10n) {
    final nt = context.nt;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: nt.surface,
        borderRadius: BorderRadius.circular(NtripiRadius.tile),
        border: Border.all(color: nt.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline_rounded, size: 20, color: nt.text2),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              l10n.deleteAccountGoogleExplain,
              style: TextStyle(fontSize: 13, color: nt.text2),
            ),
          ),
        ],
      ),
    );
  }

  Widget _googleActionArea(AppLocalizations l10n, User user) {
    final nt = context.nt;
    if (kIsWeb) {
    final nt = context.nt;
      // Web: the ID token arrives via the rendered button's callback, so gate
      // the button behind the type-to-confirm step (see [_webConfirmed]).
      if (!_webConfirmed) {
    final nt = context.nt;
        return OfflineGate(
          builder: (online) => ElevatedButton(
            onPressed: (_isLoading || !online) ? null : _confirmGoogleWeb,
            style: ElevatedButton.styleFrom(
              backgroundColor: nt.danger,
              foregroundColor: nt.surface,
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
            child: Text(l10n.deleteAccountButton, style: const TextStyle(fontSize: 16)),
          ),
        );
      }
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.deleteAccountGoogleButton,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, color: nt.text2),
          ),
          const SizedBox(height: 8),
          OfflineGate(
            builder: (_) => GoogleWebButton(
              onIdToken: _deleteWithGoogleToken,
              onError: (_) => setState(() =>
                  _errorMessage = AppLocalizations.of(context)!.deleteAccountGenericError),
            ),
          ),
        ],
      );
    }
    // Mobile/desktop: one red button drives confirm → native picker → delete.
    return OfflineGate(
      builder: (online) => ElevatedButton(
        onPressed: (_isLoading || !online)
            ? null
            : () => _confirmAndReauthGoogleMobile(user),
        style: ElevatedButton.styleFrom(
          backgroundColor: nt.danger,
          foregroundColor: nt.surface,
          padding: const EdgeInsets.symmetric(vertical: 16),
        ),
        child: _isLoading
            ? const NTripiRingLoader(size: 20)
            : Text(l10n.deleteAccountButton, style: const TextStyle(fontSize: 16)),
      ),
    );
  }
}
