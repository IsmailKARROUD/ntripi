// features/profile/domain/email_change.dart
//
// An email-address change in progress (GET/POST /users/me/email-change).
// Both addresses confirm within a day, or — the old inbox lost — the new one
// confirms after a 7-day wait the old address and the app can cancel.

class EmailChange {
  final String newEmail;
  // "wait": the old inbox is lost, so the new address gets its link at
  // [availableAt]. Anything else reads as "both", never a parse failure.
  final bool waitMode;
  final DateTime createdAt;
  final DateTime? availableAt;
  // When the links stop working; in wait mode, set once the new link is sent.
  final DateTime? expiresAt;
  final bool oldConfirmed;
  final bool newConfirmed;

  const EmailChange({
    required this.newEmail,
    required this.waitMode,
    required this.createdAt,
    this.availableAt,
    this.expiresAt,
    this.oldConfirmed = false,
    this.newConfirmed = false,
  });

  /// Wait mode, once the sweep has emailed the new address its link.
  bool get newLinkSent => waitMode && expiresAt != null;

  factory EmailChange.fromJson(Map<String, dynamic> json) {
    DateTime? date(String key) =>
        json[key] == null ? null : DateTime.tryParse(json[key] as String);
    return EmailChange(
      newEmail: json['new_email'] as String,
      waitMode: json['mode'] == 'wait',
      createdAt: date('created_at') ?? DateTime.now(),
      availableAt: date('available_at'),
      expiresAt: date('expires_at'),
      oldConfirmed: json['old_confirmed'] == true,
      newConfirmed: json['new_confirmed'] == true,
    );
  }
}
