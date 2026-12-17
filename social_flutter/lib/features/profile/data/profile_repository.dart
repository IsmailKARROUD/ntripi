// features/profile/data/profile_repository.dart — Profile API calls.

import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:ntripi/core/api/api_client.dart';
import 'package:ntripi/core/api/api_endpoints.dart';
import 'package:ntripi/core/storage/secure_storage.dart';
import 'package:ntripi/features/profile/domain/dob_correction.dart';
import 'package:ntripi/features/profile/domain/email_change.dart';
import 'package:ntripi/features/profile/domain/violation.dart';
import 'package:ntripi/features/profile/domain/visited_location.dart';
import 'package:ntripi/shared/models/user.dart';

/// Thrown when DELETE /users/me returns 401 (wrong password).
class PasswordIncorrectException implements Exception {
  const PasswordIncorrectException();
}

class ProfileRepository {
  final Dio _dio;

  const ProfileRepository(this._dio);

  /// GET /users/me — own full profile (includes email).
  Future<User> getMyProfile({bool forceRefresh = false}) async {
    final response = await _dio.get(
      kMyProfileEndpoint,
      options: forceRefresh ? forceRefreshOptions() : null,
    );
    return User.fromJson(response.data as Map<String, dynamic>);
  }

  /// GET /users/{userId} — public profile with follow status.
  Future<User> getUserProfile(String userId, {bool forceRefresh = false}) async {
    final response = await _dio.get(
      userProfileEndpoint(userId),
      options: forceRefresh ? forceRefreshOptions() : null,
    );
    return User.fromJson(response.data as Map<String, dynamic>);
  }

  /// DELETE /users/me — permanently delete the account.
  ///
  /// Re-auth credential depends on account type: password accounts pass
  /// [password]; passwordless (SSO) accounts pass their provider token
  /// ([googleIdToken] today). Throws [PasswordIncorrectException] only on the
  /// password path's 401 — a 401 on the Google path is a token error surfaced
  /// generically by the caller. Clears the stored token on success.
  Future<void> deleteAccount({String? password, String? googleIdToken}) async {
    final data = <String, dynamic>{};
    if (password != null) data['password'] = password;
    if (googleIdToken != null) data['google_id_token'] = googleIdToken;
    try {
      await _dio.delete(kMyProfileEndpoint, data: data);
    } on DioException catch (e) {
      if (e.response?.statusCode == 401 && password != null) {
        throw const PasswordIncorrectException();
      }
      rethrow;
    }
    await deleteToken();
  }

  /// GET /users/me/email-change — the change in progress, or null. Never from
  /// the HTTP cache: the change can complete in a browser, behind the app's back.
  Future<EmailChange?> getEmailChange() async {
    final response = await _dio.get(
      kEmailChangeEndpoint,
      options: forceRefreshOptions(),
    );
    final data = response.data;
    return data is Map<String, dynamic> ? EmailChange.fromJson(data) : null;
  }

  /// POST /users/me/email-change — answers the change as the screen shows it
  /// next. Re-authenticates like [deleteAccount]: [password], or a fresh
  /// [googleIdToken]. [lang] is the language of the emails it sends.
  Future<EmailChange> requestEmailChange({
    required String newEmail,
    required bool lostOldAddress,
    required String lang,
    String? password,
    String? googleIdToken,
  }) async {
    final response = await _dio.post(kEmailChangeEndpoint, data: {
      'new_email': newEmail,
      'lost_old_address': lostOldAddress,
      'lang': lang,
      if (password != null) 'password': password,
      if (googleIdToken != null) 'google_id_token': googleIdToken,
    });
    return EmailChange.fromJson(response.data as Map<String, dynamic>);
  }

  /// DELETE /users/me/email-change — idempotent: nothing open answers the same.
  Future<void> cancelEmailChange() async {
    await _dio.delete(kEmailChangeEndpoint);
  }

  /// GET /users/me/dob-correction — the pending correction, else the latest
  /// decision, or null. Never from the HTTP cache: a moderator decides it on
  /// the dashboard, behind the app's back.
  Future<DobCorrection?> getDobCorrection() async {
    final response = await _dio.get(
      kDobCorrectionEndpoint,
      options: forceRefreshOptions(),
    );
    final data = response.data;
    return data is Map<String, dynamic> ? DobCorrection.fromJson(data) : null;
  }

  /// POST /users/me/dob-correction — answers the request as the screen shows it
  /// next. [confirmUnderMinimumAge] says the person read the warning a date
  /// under 16 brings; [lang] is the language of the decision's email.
  Future<DobCorrection> requestDobCorrection({
    required DateTime dateOfBirth,
    required bool confirmUnderMinimumAge,
    required String lang,
  }) async {
    final response = await _dio.post(kDobCorrectionEndpoint, data: {
      'date_of_birth': dateOfBirth.toIso8601String().split('T').first,
      'confirm_under_minimum_age': confirmUnderMinimumAge,
      'lang': lang,
    });
    return DobCorrection.fromJson(response.data as Map<String, dynamic>);
  }

  /// DELETE /users/me/dob-correction — idempotent: nothing pending answers the same.
  Future<void> cancelDobCorrection() async {
    await _dio.delete(kDobCorrectionEndpoint);
  }

  /// PATCH /users/me — partial profile update.
  ///
  /// Avatar/cover images are NOT settable here — they're managed by the
  /// dedicated upload (POST) / delete endpoints, which run the moderation
  /// pipeline. The server rejects external avatar_url/cover_image_url values.
  Future<User> updateMyProfile({
    String? displayName,
    String? bio,
    bool? isPrivate,
    List<String>? passportCountries,
    bool passportCountriesChanged = false,
    String? residentCountry,
    bool clearResidentCountry = false,
    List<String>? languages,
    bool languagesChanged = false,
    bool? notifyRatings,
    bool? notifySaves,
    bool? notifyFollowAccepted,
  }) async {
    final data = <String, dynamic>{};
    if (displayName != null) data['display_name'] = displayName;
    if (bio != null) data['bio'] = bio;
    if (isPrivate != null) data['is_private'] = isPrivate;
    if (passportCountriesChanged) data['passport_countries'] = passportCountries ?? [];
    if (clearResidentCountry) {
      data['resident_country'] = null;
    } else if (residentCountry != null) {
      data['resident_country'] = residentCountry;
    }
    if (languagesChanged) data['languages'] = languages ?? [];
    // Notification switches ride the same partial update — only the one the
    // user actually moved is sent.
    if (notifyRatings != null) data['notify_ratings'] = notifyRatings;
    if (notifySaves != null) data['notify_saves'] = notifySaves;
    if (notifyFollowAccepted != null) {
      data['notify_follow_accepted'] = notifyFollowAccepted;
    }

    final response = await _dio.patch(kMyProfileEndpoint, data: data);
    return User.fromJson(response.data as Map<String, dynamic>);
  }

  // -------------------------------------------------------------------------
  // Image uploads — multipart binary endpoints. Server processes via the
  // 1200×630 pipeline (cover_image) for both avatar and cover. Avatar gets
  // center-cropped into a circle on the client by ClipOval+BoxFit.cover.
  // -------------------------------------------------------------------------

  /// POST /users/me/avatar — multipart upload. Returns the new avatar URL.
  Future<String> uploadAvatarImage({
    required Uint8List bytes,
    required String filename,
  }) async {
    final form = FormData.fromMap({
      'file': MultipartFile.fromBytes(bytes, filename: filename),
    });
    final response = await _dio.post<Map<String, dynamic>>(
      kMyAvatarEndpoint,
      data: form,
    );
    return response.data!['avatar_url'] as String;
  }

  /// DELETE /users/me/avatar — clear the avatar.
  Future<void> deleteAvatarImage() async {
    await _dio.delete(kMyAvatarEndpoint);
  }

  /// POST /users/me/cover-image — multipart upload. Returns the new cover URL.
  Future<String> uploadCoverImage({
    required Uint8List bytes,
    required String filename,
  }) async {
    final form = FormData.fromMap({
      'file': MultipartFile.fromBytes(bytes, filename: filename),
    });
    final response = await _dio.post<Map<String, dynamic>>(
      kMyCoverImageEndpoint,
      data: form,
    );
    return response.data!['cover_image_url'] as String;
  }

  /// DELETE /users/me/cover-image — clear the cover.
  Future<void> deleteCoverImage() async {
    await _dio.delete(kMyCoverImageEndpoint);
  }

  // -------------------------------------------------------------------------
  // Moderation status / appeals
  // -------------------------------------------------------------------------

  /// GET /appeals/violations — moderation actions against the current user.
  Future<List<Violation>> getViolations({bool forceRefresh = false}) async {
    final response = await _dio.get<Map<String, dynamic>>(
      kViolationsEndpoint,
      options: forceRefresh ? forceRefreshOptions() : null,
    );
    return _violations(response.data!);
  }

  /// POST /appeals — contest a moderation action.
  ///
  /// The server enforces one open appeal per item (409 `appeal_already_pending`)
  /// and a 30-day lock after a rejection (429 `appeal_cooldown`); callers surface
  /// those codes via [apiErrorCode].
  ///
  /// Answers with the Account status list as it now stands, the appeal's row
  /// marked pending (`?return=violations`), which also becomes the list GET's
  /// cached answer — the copy it shows offline.
  Future<List<Violation>> submitAppeal({
    required String targetType,
    required String targetId,
    required String reason,
  }) async {
    final response = await _dio.post<Map<String, dynamic>>(
      kAppealsEndpoint,
      data: {
        'target_type': targetType,
        'target_id': targetId,
        'reason': reason,
      },
      queryParameters: const {'return': 'violations'},
    );
    final data = response.data!;
    await cacheAsGet(response.requestOptions, kViolationsEndpoint, data);
    return _violations(data);
  }

  static List<Violation> _violations(Map<String, dynamic> json) =>
      (json['violations'] as List)
          .cast<Map<String, dynamic>>()
          .map(Violation.fromJson)
          .toList();

  /// GET /users/{userId}/locations — aggregate stop coords visible to viewer.
  Future<List<VisitedLocation>> getUserLocations(
    String userId, {
    bool forceRefresh = false,
  }) async {
    final response = await _dio.get<Map<String, dynamic>>(
      userLocationsEndpoint(userId),
      options: forceRefresh ? forceRefreshOptions() : null,
    );
    final list = (response.data!['locations'] as List).cast<Map<String, dynamic>>();
    return list.map(VisitedLocation.fromJson).toList();
  }
}
