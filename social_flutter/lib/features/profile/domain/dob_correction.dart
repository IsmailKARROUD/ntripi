// features/profile/domain/dob_correction.dart
//
// A date-of-birth correction (GET/POST /users/me/dob-correction): the pending
// request, else the latest decision. A moderator decides; no proof of age is
// asked (dob_correction_service on the server).

/// How long after a suspension for a date under the minimum age the server
/// deletes the account: dob_correction_service.UNDERAGE_ERASURE_DELAY, held
/// equal by social_api's test_dob_correction.py.
const int kUnderageErasureDays = 30;

enum DobCorrectionStatus {
  pending,
  approved,
  declined,
  // Suspended for a date under 16, restored, or a status a newer server adds:
  // nothing the screen shows, never a parse failure.
  other;

  static DobCorrectionStatus fromString(String? value) => switch (value) {
        'pending' => pending,
        'approved' => approved,
        'declined' => declined,
        _ => other,
      };
}

class DobCorrection {
  final DateTime requestedDate;
  // Under 16 on the day it was asked: a moderator cannot approve it.
  final bool underMinimumAge;
  final DobCorrectionStatus status;
  final DateTime createdAt;
  final DateTime? decidedAt;

  const DobCorrection({
    required this.requestedDate,
    required this.underMinimumAge,
    required this.status,
    required this.createdAt,
    this.decidedAt,
  });

  bool get isPending => status == DobCorrectionStatus.pending;

  factory DobCorrection.fromJson(Map<String, dynamic> json) {
    DateTime? date(String key) =>
        json[key] == null ? null : DateTime.tryParse(json[key] as String);
    return DobCorrection(
      requestedDate: date('requested_date') ?? DateTime.now(),
      underMinimumAge: json['under_minimum_age'] == true,
      status: DobCorrectionStatus.fromString(json['status'] as String?),
      createdAt: date('created_at') ?? DateTime.now(),
      decidedAt: date('decided_at'),
    );
  }
}
