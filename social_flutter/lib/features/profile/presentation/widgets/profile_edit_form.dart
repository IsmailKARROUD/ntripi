import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ntripi/core/api/api_client.dart';
import 'package:ntripi/core/media/image_pick.dart';
import 'package:ntripi/core/moderation/nsfw_precheck.dart';
import 'package:ntripi/core/text/text_limits.dart';
import 'package:ntripi/core/ui/app_theme.dart';
import 'package:ntripi/core/ui/destructive_actions.dart';
import 'package:ntripi/core/ui/toggle_feedback.dart';
import 'package:ntripi/features/follows/providers/follow_provider.dart';
import 'package:ntripi/features/itineraries/presentation/widgets/cover_image_field.dart';
import 'package:ntripi/features/itineraries/presentation/widgets/markdown_notes_editor.dart';
import 'package:ntripi/features/profile/presentation/country_picker_screen.dart';
import 'package:ntripi/features/profile/presentation/language_picker_sheet.dart';
import 'package:ntripi/features/profile/providers/dob_correction_provider.dart';
import 'package:ntripi/features/profile/providers/email_change_provider.dart';
import 'package:ntripi/features/profile/providers/profile_provider.dart';
import 'package:ntripi/l10n/app_localizations.dart';
import 'package:ntripi/shared/data/countries.dart';
import 'package:ntripi/shared/models/user.dart';
import 'package:ntripi/shared/widgets/date_of_birth_field.dart';
import 'package:ntripi/shared/widgets/editorial_widgets.dart';
import 'package:ntripi/shared/widgets/markdown_edit_screen.dart';
import 'package:ntripi/shared/widgets/moderation_hint.dart';
import 'package:ntripi/shared/widgets/offline_gate.dart';
import 'package:ntripi/shared/widgets/saving_overlay.dart';
import 'package:ntripi/shared/widgets/text_rules.dart';
import 'package:ntripi/shared/widgets/user_avatar.dart';

class ProfileEditForm extends ConsumerStatefulWidget {
  final User user;
  final VoidCallback onCancel;
  final VoidCallback onSaved;
  final VoidCallback onDeleteAccount;

  const ProfileEditForm({
    super.key,
    required this.user,
    required this.onCancel,
    required this.onSaved,
    required this.onDeleteAccount,
  });

  @override
  ConsumerState<ProfileEditForm> createState() => _ProfileEditFormState();
}

class _ProfileEditFormState extends ConsumerState<ProfileEditForm> {
  late final TextEditingController _displayNameController;
  late final TextEditingController _bioController;
  // No new link in the name (text_rules.dart); the bio's own editor holds it
  // to the same rule. An old link never blocks Save until it is edited.
  late final _displayNameField = RuledField(_displayNameController,
      rules: const TextRules(TextLimits.displayName),
      initial: widget.user.displayName);
  late bool? _editIsPrivate;
  late List<String> _editPassportCountries;
  bool _passportCountriesChanged = false;
  late String? _editResidentCountry;
  bool _residentChanged = false;
  late List<String> _editLanguages;
  bool _languagesChanged = false;

  // Picker state — bytes are uploaded inside _saveEdits before the JSON PATCH.
  Uint8List? _pickedAvatarBytes;
  String? _pickedAvatarFilename;
  bool _avatarRemoved = false;
  Uint8List? _pickedCoverBytes;
  String? _pickedCoverFilename;
  bool _coverRemoved = false;

  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final u = widget.user;
    _displayNameController = TextEditingController(text: u.displayName ?? '');
    _bioController = TextEditingController(text: u.bio ?? '');
    _editIsPrivate = u.isPrivate;
    _editPassportCountries = List.from(u.passportCountries ?? []);
    _editResidentCountry = u.residentCountry;
    _editLanguages = List.from(u.languages ?? []);
    // Warm up the NSFW model so the avatar pre-check is instant on pick.
    warmUpNsfwPrecheck();
  }

  @override
  void dispose() {
    _displayNameController.dispose();
    _bioController.dispose();
    super.dispose();
  }

  /// Open gallery → 1:1 crop overlay → store bytes for upload during _saveEdits.
  /// Server runs the 800×800 square pipeline on the result; the UserAvatar
  /// widget clips to a circle with BoxFit.cover at display time.
  Future<void> _pickAvatar() async {
    if (_saving) return;
    try {
      // Format and the NSFW pre-check are vetted before the editor opens, so a
      // refused picture is named instead of loading. No size cap here.
      final pick = await pickImageToCrop();
      if (pick == null || !mounted) return;
      final PickedImage picked;
      switch (pick) {
        case PickRefused():
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(pick.message(AppLocalizations.of(context)!))),
          );
          return;
        case PickedImage():
          picked = pick;
      }
      final cropped = await openImageCropOverlay(
        context,
        sourceBytes: picked.bytes,
        targetWidth: 800,
        targetHeight: 800,
      );
      if (cropped == null || !mounted) return;
      setState(() {
        _pickedAvatarBytes = cropped;
        _pickedAvatarFilename = picked.name;
        _avatarRemoved = false;
      });
    } catch (_) {
      // Say so, as the cover field does: a file the crop editor cannot decode
      // (a damaged one) otherwise looked like an ignored tap.
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context)!.couldNotLoadImage)),
      );
    }
  }

  /// Clear the avatar — drop picked bytes and mark _avatarRemoved so
  /// _saveEdits calls deleteAvatar() (storage + column).
  void _removeAvatar() {
    if (_saving) return;
    setState(() {
      _pickedAvatarBytes = null;
      _pickedAvatarFilename = null;
      _avatarRemoved = true;
    });
  }

  // Bio is edited on the shared full-screen markdown editor. It returns the new
  // text (null if cancelled); the form persists it with the other fields on Save.
  Future<void> _editBio() async {
    final l10n = AppLocalizations.of(context)!;
    final result = await editMarkdownField(
      context,
      initialText: _bioController.text,
      title: l10n.bioLabel,
      helpTitle: l10n.bioLabel,
      helpMessage: l10n.bioHelpMessage,
      rules: const TextRules(TextLimits.bio),
    );
    if (result == null || !mounted) return;
    setState(() => _bioController.text = result);
  }

  Future<void> _saveEdits() async {
    if (_saving) return;
    final l10n = AppLocalizations.of(context)!;
    // Capture before any await — context may be unmounted by the time we
    // need to show an error snackbar.
    final messenger = ScaffoldMessenger.maybeOf(context);
    final pendingCount =
        ref.read(followRequestsProvider).value?.length ?? 0;
    final switchingToPublic =
        widget.user.isPrivate && _editIsPrivate == false;

    if (switchingToPublic && pendingCount > 0) {
      final confirmed = await confirmDestructiveAction(
        context: context,
        title: l10n.switchToPublicTitle,
        message: l10n.switchToPublicMessage(pendingCount),
        confirmLabel: l10n.switchToPublicButton,
      );
      if (!confirmed) return;
    }

    setState(() => _saving = true);
    final notifier = ref.read(myProfileProvider.notifier);

    try {
      // Binary phase first — avatar/cover are set only via the picker's scanned
      // upload endpoints (or cleared via delete); a Remove wins over an upload.
      if (_avatarRemoved) {
        await notifier.deleteAvatar();
      } else if (_pickedAvatarBytes != null) {
        await notifier.uploadAvatar(
          _pickedAvatarBytes!,
          _pickedAvatarFilename ?? 'avatar.jpg',
        );
      }
      if (_coverRemoved) {
        await notifier.deleteCoverImage();
      } else if (_pickedCoverBytes != null) {
        await notifier.uploadCoverImage(
          _pickedCoverBytes!,
          _pickedCoverFilename ?? 'cover.jpg',
        );
      }

      // Image columns are owned by the upload/delete endpoints above — the
      // profile PATCH never touches avatar_url / cover_image_url.
      await notifier.updateProfile(
        displayName: _displayNameController.text.trim().isEmpty
            ? null
            : _displayNameController.text.trim(),
        bio: _bioController.text.trim().isEmpty
            ? null
            : _bioController.text.trim(),
        isPrivate: _editIsPrivate,
        passportCountries: _editPassportCountries,
        passportCountriesChanged: _passportCountriesChanged,
        residentCountry: _editResidentCountry,
        clearResidentCountry:
            _residentChanged && _editResidentCountry == null,
        languages: _editLanguages,
        languagesChanged: _languagesChanged,
      );

      if (!mounted) return;
      widget.onSaved();
    } catch (e) {
      // Re-enable the form and surface the error. extractErrorMessage maps
      // every coded failure (a refused bio, a moderated image) and has its own
      // generic fallback — this used to say "Could not load itineraries."
      // for anything but an image rejection.
      if (!mounted) return;
      setState(() => _saving = false);
      messenger?.showSnackBar(
        SnackBar(content: Text(extractErrorMessage(e, l10n))),
      );
    }
  }

  /// The Security row's second line: the address, or the change in progress.
  /// Read when the editor opens — a change completes in a browser, from links.
  String _emailRowSubtitle(AppLocalizations l10n, User user) {
    final pending = ref.watch(emailChangeProvider).value;
    return pending == null
        ? (user.email ?? '')
        : l10n.changeEmailRowPending(pending.newEmail);
  }

  /// The Date of birth row's second line: the date, or the correction a
  /// moderator has yet to decide. Read when the editor opens.
  String _dobRowSubtitle(AppLocalizations l10n, DateTime dateOfBirth) {
    final latest = ref.watch(dobCorrectionProvider).value;
    return latest != null && latest.isPending
        ? l10n.dobCorrectionRowPending(formatBirthDate(context, latest.requestedDate))
        : formatBirthDate(context, dateOfBirth);
  }

  @override
  Widget build(BuildContext context) {
    final nt = context.nt;
    final l10n = AppLocalizations.of(context)!;
    final user = widget.user;

    return SavingOverlay(
      saving: _saving,
      tint: nt.surface,
      child: Column(
      children: [
        SafeArea(
          bottom: false,
          // Cancel replaces the back arrow: this form is a modal edit, not a
          // pushed route, so there is nothing to pop.
          child: EditorialTopBar(
            title: l10n.editProfileTitle,
            centerTitle: true,
            leading: TextButton(
              onPressed: _saving ? null : widget.onCancel,
              style: TextButton.styleFrom(foregroundColor: nt.text2),
              child: Text(
                l10n.cancel,
                style: const TextStyle(
                    fontWeight: FontWeight.w500, fontSize: 15),
              ),
            ),
            actions: [
              OfflineGate(
                builder: (online) => TextRulesGate(
                  fields: [_displayNameField],
                  builder: (context, ok) => TextButton(
                  onPressed: (_saving || !online || !ok) ? null : _saveEdits,
                  child: _saving
                      ? SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation(nt.forest),
                          ),
                        )
                      : Text(
                          l10n.save,
                          style: const TextStyle(
                              fontWeight: FontWeight.w700, fontSize: 15),
                        ),
                ),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: 80),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  child: Center(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: _pickAvatar,
                      child: Column(
                        children: [
                          Stack(
                            clipBehavior: Clip.none,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(4),
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: nt.sand,
                                ),
                                child: _pickedAvatarBytes != null
                                    ? ClipOval(
                                        child: Image.memory(
                                          _pickedAvatarBytes!,
                                          width: 92,
                                          height: 92,
                                          fit: BoxFit.cover,
                                        ),
                                      )
                                    // A tap here changes your photo.
                                    : (_avatarRemoved
                                        ? const UserAvatar(
                                            avatarUrl: null,
                                            radius: 46,
                                            userId: null)
                                        : UserAvatar(
                                            avatarUrl: user.avatarUrl,
                                            radius: 46,
                                            userId: null,
                                          )),
                              ),
                              // X badge — top-start. Removes the avatar (clears
                              // picked bytes + URL, schedules deleteAvatar on
                              // save). Only shown when something is removable.
                              if (_pickedAvatarBytes != null ||
                                  (!_avatarRemoved && user.avatarUrl != null))
                                PositionedDirectional(
                                  top: 0,
                                  start: 0,
                                  child: GestureDetector(
                                    behavior: HitTestBehavior.opaque,
                                    onTap: _removeAvatar,
                                    child: Container(
                                      width: 28,
                                      height: 28,
                                      decoration: BoxDecoration(
                                        color: nt.surface,
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                            color: nt.sand, width: 2),
                                        boxShadow: [
                                          BoxShadow(
                                            color: nt.shadow
                                                .withValues(alpha: 0.15),
                                            blurRadius: 6,
                                          ),
                                        ],
                                      ),
                                      child: Icon(
                                        Icons.close_rounded,
                                        color: nt.bark,
                                        size: 16,
                                      ),
                                    ),
                                  ),
                                ),
                              PositionedDirectional(
                                bottom: 0,
                                end: 0,
                                child: Container(
                                  width: 32,
                                  height: 32,
                                  decoration: BoxDecoration(
                                    color: nt.forest,
                                    shape: BoxShape.circle,
                                    border:
                                        Border.all(color: nt.sand, width: 3),
                                    boxShadow: [
                                      BoxShadow(
                                        color: nt.shadow
                                            .withValues(alpha: 0.15),
                                        blurRadius: 8,
                                      ),
                                    ],
                                  ),
                                  child: Icon(
                                    Icons.photo_camera,
                                    color:
                                        Theme.of(context).colorScheme.onPrimary,
                                    size: 15,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            l10n.uploadPhoto,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: nt.forest,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                // Cover image section — picker only. Images are scanned on
                // upload (on-device pre-check + server scan); no raw-URL entry
                // so nothing bypasses it.
                SectionLabel(
                  icon: Icons.image_outlined,
                  label: l10n.coverImageSection,
                ),
                SectionCard(children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 8),
                    child: CoverImageField(
                      initialUrl: user.coverImageUrl,
                      onImageSelected: (bytes, fn) => setState(() {
                        _pickedCoverBytes = bytes;
                        _pickedCoverFilename = fn;
                        _coverRemoved = false;
                      }),
                      onImageRemoved: () => setState(() {
                        _pickedCoverBytes = null;
                        _pickedCoverFilename = null;
                        _coverRemoved = true;
                      }),
                    ),
                  ),
                ]),
                SectionLabel(
                  icon: Icons.person_outline_rounded,
                  label: l10n.identitySection,
                ),
                SectionCard(children: [
                  _EditFieldRow(
                    icon: Icons.badge_outlined,
                    label: l10n.displayNameLabel,
                    child: ModerationHint(
                      controller: _displayNameController,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          TextField(
                            controller: _displayNameController,
                            style: TextStyle(
                                fontSize: 15,
                                color: nt.bark,
                                fontWeight: FontWeight.w500),
                            decoration: const InputDecoration(
                              border: InputBorder.none,
                              contentPadding:
                                  EdgeInsets.symmetric(vertical: 8),
                              isDense: true,
                            ),
                          ),
                          TextRulesNote(_displayNameField,
                              padding: const EdgeInsets.only(bottom: 8)),
                        ],
                      ),
                    ),
                  ),
                  const FieldDivider(),
                  _EditFieldRow(
                    icon: Icons.alternate_email_rounded,
                    label: l10n.usernameLabel,
                    child: Text(
                      user.handle,
                      style: TextStyle(
                          fontSize: 15,
                          color: nt.text2,
                          fontWeight: FontWeight.w500),
                    ),
                  ),
                  const FieldDivider(),
                  _EditFieldRow(
                    icon: Icons.notes_rounded,
                    label: l10n.bioLabel,
                    child: InkWell(
                      onTap: _editBio,
                      borderRadius: BorderRadius.circular(NtripiRadius.tile),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: _bioController.text.trim().isEmpty
                                  ? Text(
                                      l10n.addBioLabel,
                                      style: TextStyle(
                                          fontSize: 15,
                                          color: nt.text3,
                                          fontWeight: FontWeight.w500),
                                    )
                                  // IgnorePointer so the selectable markdown
                                  // doesn't swallow the row's tap.
                                  : IgnorePointer(
                                      child: InertMarkdownBody(
                                          data: _bioController.text.trim()),
                                    ),
                            ),
                            const SizedBox(width: 8),
                            Icon(Icons.edit_outlined,
                                size: 16, color: nt.text3),
                          ],
                        ),
                      ),
                    ),
                  ),
                ]),
                SectionLabel(
                  icon: Icons.public_rounded,
                  label: l10n.travelIdentitySection,
                ),
                SectionCard(children: [
                  _CodeChipsRow(
                    icon: Icons.badge_outlined,
                    label: l10n.passportLabel,
                    codes: _editPassportCountries,
                    labelFor: (code) =>
                        '${countryByCode(code)?.flag ?? ''} $code'.trim(),
                    onAdd: () async {
                      final code =
                          await Navigator.of(context).push<String?>(
                        MaterialPageRoute(
                          builder: (_) => CountryPickerScreen(
                            exclude: _editPassportCountries,
                          ),
                        ),
                      );
                      if (code != null && code.isNotEmpty && mounted) {
                        setState(() {
                          _editPassportCountries = [
                            ..._editPassportCountries,
                            code
                          ];
                          _passportCountriesChanged = true;
                        });
                      }
                    },
                    onRemove: (code) => setState(() {
                      _editPassportCountries = _editPassportCountries
                          .where((c) => c != code)
                          .toList();
                      _passportCountriesChanged = true;
                    }),
                  ),
                  const FieldDivider(),
                  _PickerRow(
                    icon: Icons.location_on_outlined,
                    label: l10n.livesInLabel,
                    countryCode: _editResidentCountry,
                    onTap: () async {
                      final code =
                          await Navigator.of(context).push<String?>(
                        MaterialPageRoute(
                          builder: (_) =>
                              const CountryPickerScreen(allowClear: true),
                        ),
                      );
                      if (code != null && mounted) {
                        setState(() {
                          _editResidentCountry = code.isEmpty ? null : code;
                          _residentChanged = true;
                        });
                      }
                    },
                  ),
                  const FieldDivider(),
                  _CodeChipsRow(
                    icon: Icons.translate_outlined,
                    label: l10n.languagesLabel,
                    codes: _editLanguages,
                    labelFor: (code) => code,
                    onAdd: () async {
                      // Multi-select checklist: open once, apply the whole set.
                      // Cap is enforced inside the sheet.
                      final result = await showLanguagePickerSheet(
                        context,
                        selected: _editLanguages,
                      );
                      if (result != null && mounted) {
                        // Only mark dirty when the set actually changed.
                        final changed = result.length != _editLanguages.length ||
                            !result.toSet().containsAll(_editLanguages);
                        setState(() {
                          _editLanguages = result;
                          if (changed) _languagesChanged = true;
                        });
                      }
                    },
                    onRemove: (code) => setState(() {
                      _editLanguages =
                          _editLanguages.where((c) => c != code).toList();
                      _languagesChanged = true;
                    }),
                  ),
                ]),
                SectionLabel(
                  icon: Icons.lock_outline_rounded,
                  label: l10n.privacySection,
                ),
                SectionCard(children: [
                  _ToggleRow(
                    icon: Icons.lock_rounded,
                    label: l10n.privateAccountLabel,
                    subtitle: l10n.privateAccountSubtitle,
                    value: _editIsPrivate ?? user.isPrivate,
                    onChanged: (v) {
                      setState(() => _editIsPrivate = v);
                      toggleFeedback(ref);
                    },
                  ),
                ]),
                // Every account has an address to change and, past the terms
                // gate, a date of birth to correct; only password accounts have
                // a password to change (Google-only: has_password false).
                SectionLabel(
                  icon: Icons.lock_outline_rounded,
                  label: l10n.securitySection,
                ),
                SectionCard(children: [
                  EditorialRow(
                    icon: Icons.alternate_email_rounded,
                    iconBg: nt.mist,
                    iconColor: nt.forest,
                    label: l10n.changeEmailTitle,
                    subtitle: _emailRowSubtitle(l10n, user),
                    isLast: user.dateOfBirth == null && !user.hasPassword,
                    onTap: _saving
                        ? null
                        : () => context.push('/settings/change-email'),
                  ),
                  if (user.dateOfBirth case final dateOfBirth?)
                    EditorialRow(
                      icon: Icons.cake_outlined,
                      iconBg: nt.mist,
                      iconColor: nt.forest,
                      label: l10n.dobCorrectionTitle,
                      subtitle: _dobRowSubtitle(l10n, dateOfBirth),
                      isLast: !user.hasPassword,
                      onTap: _saving
                          ? null
                          : () => context.push('/settings/date-of-birth'),
                    ),
                  if (user.hasPassword)
                    EditorialRow(
                      icon: Icons.password_rounded,
                      iconBg: nt.mist,
                      iconColor: nt.forest,
                      label: l10n.changePasswordTitle,
                      isLast: true,
                      onTap: _saving
                          ? null
                          : () => context.push('/settings/change-password'),
                    ),
                ]),
                const SizedBox(height: 20),
                SectionLabel(
                  icon: Icons.warning_amber_rounded,
                  label: l10n.dangerZoneSection,
                  color: nt.danger,
                ),
                SectionCard(children: [
                  InkWell(
                    onTap: _saving ? null : widget.onDeleteAccount,
                    borderRadius: BorderRadius.circular(NtripiRadius.card),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 13),
                      child: Row(
                        children: [
                          Container(
                            width: 32,
                            height: 32,
                            decoration: BoxDecoration(
                              color: nt.dangerTint,
                              borderRadius: BorderRadius.circular(NtripiRadius.icon),
                            ),
                            child: Icon(Icons.delete_outline_rounded,
                                size: 16, color: nt.danger),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              l10n.settingsDeleteAccount,
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: nt.danger,
                              ),
                            ),
                          ),
                          Icon(Icons.chevron_right,
                              size: 20, color: nt.danger),
                        ],
                      ),
                    ),
                  ),
                ]),
              ],
            ),
          ),
        ),
      ],
      ),
    );
  }
}




class _EditFieldRow extends StatelessWidget {
  final IconData icon;
  final String? label;
  final Widget child;

  const _EditFieldRow({
    required this.icon,
    this.label,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final nt = context.nt;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: nt.mist,
              borderRadius: BorderRadius.circular(NtripiRadius.icon),
            ),
            child: Icon(icon, size: 16, color: nt.forest),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: label != null
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        label!.toUpperCase(),
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: nt.text2,
                          letterSpacing: 0.5,
                        ),
                      ),
                      const SizedBox(height: 4),
                      child,
                    ],
                  )
                : child,
          ),
        ],
      ),
    );
  }
}

class _ToggleRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _ToggleRow({
    required this.icon,
    required this.label,
    this.subtitle,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final nt = context.nt;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: value ? nt.mist : nt.sand,
              borderRadius: BorderRadius.circular(NtripiRadius.icon),
            ),
            child: Icon(icon,
                size: 16, color: value ? nt.forest : nt.text2),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: nt.bark,
                  ),
                ),
                if (subtitle != null)
                  Text(
                    subtitle!,
                    style: TextStyle(
                        fontSize: 12, color: nt.text2, height: 1.4),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Switch(
            value: value,
            onChanged: onChanged,
            activeThumbColor: nt.forest,
          ),
        ],
      ),
    );
  }
}

class _PickerRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String? countryCode;
  final VoidCallback onTap;

  const _PickerRow({
    required this.icon,
    required this.label,
    required this.countryCode,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final nt = context.nt;
    final country = countryCode != null ? countryByCode(countryCode!) : null;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        child: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: nt.mist,
                borderRadius: BorderRadius.circular(NtripiRadius.icon),
              ),
              child: Icon(icon, size: 16, color: nt.forest),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label.toUpperCase(),
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: nt.text2,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    country != null
                        ? '${country.flag} ${country.localizedName(Localizations.localeOf(context).languageCode)}'
                        : AppLocalizations.of(context)!.countryPickerTitle,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                      color: country != null ? nt.bark : nt.text3,
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right, size: 20, color: nt.text3),
          ],
        ),
      ),
    );
  }
}

class _CodeChipsRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final List<String> codes;
  final String Function(String code) labelFor;
  final VoidCallback onAdd;
  final void Function(String code) onRemove;

  const _CodeChipsRow({
    required this.icon,
    required this.label,
    required this.codes,
    required this.labelFor,
    required this.onAdd,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final nt = context.nt;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: nt.mist,
              borderRadius: BorderRadius.circular(NtripiRadius.icon),
            ),
            child: Icon(icon, size: 16, color: nt.forest),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label.toUpperCase(),
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: nt.text2,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    ...codes.map((code) => _Chip(
                          label: labelFor(code),
                          onRemove: () => onRemove(code),
                        )),
                    _AddChip(onTap: onAdd),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  final String label;
  final VoidCallback onRemove;

  const _Chip({required this.label, required this.onRemove});

  @override
  Widget build(BuildContext context) {
    final nt = context.nt;
    return Container(
      padding:
          const EdgeInsetsDirectional.only(start: 10, end: 4, top: 5, bottom: 5),
      decoration: BoxDecoration(
        color: nt.mist,
        borderRadius: BorderRadius.circular(NtripiRadius.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: nt.forest,
            ),
          ),
          const SizedBox(width: 2),
          GestureDetector(
            onTap: onRemove,
            child: Icon(Icons.close_rounded,
                size: 14, color: nt.forest),
          ),
        ],
      ),
    );
  }
}

class _AddChip extends StatelessWidget {
  final VoidCallback onTap;
  const _AddChip({required this.onTap});

  @override
  Widget build(BuildContext context) {
    final nt = context.nt;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(NtripiRadius.pill),
          border:
              Border.all(color: nt.text3, style: BorderStyle.solid, width: 1.5),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.add_rounded, size: 13, color: nt.text2),
            const SizedBox(width: 3),
            Text(
              AppLocalizations.of(context)!.addButton,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: nt.text2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
