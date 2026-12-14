// core/api/api_endpoints.dart — All API URL constants in one place.
//
// Why centralise URLs?
//   If an endpoint path changes on the backend, you update it here and
//   every file that imports this gets the fix automatically.
//   It also makes it easy to audit all the API calls your app makes.

/// Base URL of the Ntripi API.
///
/// 10.0.2.2 is the Android emulator's alias for the host machine's localhost.
/// Change this to your server URL for production builds or real devices.
/// For iOS simulator, use 127.0.0.1 or localhost.
///
/// To make this configurable at build time:
///   flutter run --dart-define=API_BASE_URL=https://api.myserver.com
/// Then use: const kApiBaseUrl = String.fromEnvironment('API_BASE_URL', defaultValue: '...');
const kApiBaseUrl = String.fromEnvironment('API_BASE_URL', defaultValue: 'http://localhost:8000');

// ---------------------------------------------------------------------------
// Auth endpoints
// ---------------------------------------------------------------------------
const kRegisterEndpoint = '/auth/register';
const kLoginEndpoint = '/auth/login';
const kRefreshEndpoint = '/auth/refresh';
const kLogoutEndpoint = '/auth/logout';
const kTosEndpoint = '/auth/tos';

/// Record acceptance of the current ToS revision (clears the re-acceptance gate).
const kAcceptTosEndpoint = '/auth/accept-tos';

/// Exchange a Google ID token for a Ntripi token pair (sign in / up / verify).
const kGoogleAuthEndpoint = '/auth/google';

/// Request a password-reset email (enumeration-safe; always 200).
const kForgotPasswordEndpoint = '/auth/forgot-password';

/// Resend the email-verification link to the signed-in user.
const kResendVerificationEndpoint = '/auth/resend-verification';

/// Change the signed-in user's password (returns a fresh token pair).
const kChangePasswordEndpoint = '/auth/change-password';

/// The web page that deletes an account through an emailed link, with no sign-in
/// (Google Play's account-deletion URL). Served by the API host, like the
/// appeal page (`openAppealPage`); the delete screen names it when Google
/// sign-in cannot run on the device.
const kDeleteAccountPageUrl = '$kApiBaseUrl/delete-account';

/// The web app, served by the API host at `/app`. The login screen names it
/// when Google sign-in cannot run on the device: an account created with Google
/// has no password, and Google sign-in in a browser needs no Play services.
const kWebAppUrl = '$kApiBaseUrl/app';

/// A page as a reader types it into a browser: host and path, no scheme
/// (`ntripi.app/delete-account`) — how a message names a page to open there.
String addressAsTyped(String url) {
  final uri = Uri.parse(url);
  return '${uri.authority}${uri.path}';
}

/// Google **web/server** OAuth client id, passed to the Google SDK as
/// `serverClientId` so the issued ID token's `aud` equals the backend audience.
/// Supply at build time: --dart-define=GOOGLE_SERVER_CLIENT_ID=<web-client-id>
const kGoogleServerClientId =
    String.fromEnvironment('GOOGLE_SERVER_CLIENT_ID', defaultValue: '');

// ---------------------------------------------------------------------------
// User endpoints
// ---------------------------------------------------------------------------
const kMyProfileEndpoint = '/users/me';
// The signed-in account's email change: GET the one in progress, POST to ask,
// DELETE to cancel (email_change_service on the server).
const kEmailChangeEndpoint = '/users/me/email-change';
// The signed-in account's date-of-birth correction: GET the pending one or the
// latest decision, POST to ask a moderator, DELETE to withdraw
// (dob_correction_service on the server).
const kDobCorrectionEndpoint = '/users/me/dob-correction';
const kSearchUsersEndpoint = '/users/search';
const kMyAvatarEndpoint = '/users/me/avatar';
const kMyCoverImageEndpoint = '/users/me/cover-image';

// ---------------------------------------------------------------------------
// Moderation appeals
// ---------------------------------------------------------------------------
const kAppealsEndpoint = '/appeals';
const kViolationsEndpoint = '/appeals/violations';

/// Returns the aggregate visited-locations endpoint for a given user.
String userLocationsEndpoint(String userId) => '/users/$userId/locations';

/// Returns the profile endpoint for a given user ID.
String userProfileEndpoint(String userId) => '/users/$userId';

/// Returns the follow endpoint for a given user ID.
String followEndpoint(String userId) => '/users/$userId/follow';

/// Returns the followers list endpoint.
String followersEndpoint(String userId) => '/users/$userId/followers';

/// Returns the following list endpoint.
String followingEndpoint(String userId) => '/users/$userId/following';

/// Removes [userId] from the signed-in user's followers.
String removeFollowerEndpoint(String userId) => '/users/me/followers/$userId';

// ---------------------------------------------------------------------------
// Follow request endpoints
// ---------------------------------------------------------------------------
const kFollowRequestsEndpoint = '/users/me/follow-requests';

// ---------------------------------------------------------------------------
// Itinerary endpoints
// ---------------------------------------------------------------------------

/// List the authenticated user's itineraries.
const kMyItinerariesEndpoint = '/itineraries/me';

/// Create a new itinerary.
const kItinerariesEndpoint = '/itineraries/';

/// Create an itinerary and its cover in one multipart request — the New
/// itinerary form's save when a cover was picked.
const kItineraryFormEndpoint = '/itineraries/form';

/// Public discovery feed. [sort] is 'recent' or 'top'.
///
/// [lang] asks for each card's cached title translation into that language. It
/// rides in the query, not in Accept-Language, because the HTTP cache is keyed
/// by URL: a language change must be a different cache entry.
String feedEndpoint({
  required String sort,
  int limit = 20,
  int offset = 0,
  String? lang,
}) =>
    '/itineraries/feed?sort=$sort&limit=$limit&offset=$offset'
    '${lang == null ? '' : '&lang=$lang'}';

/// List the authenticated user's saved (bookmarked) itineraries, newest first.
const kSavedItinerariesEndpoint = '/itineraries/saved';

/// Whether the server translates content, and into which languages.
const kTranslationsConfigEndpoint = '/translations/config';

/// Translate named content (never text) into the reader's language.
const kTranslationsEndpoint = '/translations';

/// Which Google place features the server has keys for.
const kPlacesConfigEndpoint = '/places/config';

/// Google's place suggestions for the stop form's search text (a POST, so the
/// HTTP cache never keeps Google's answer).
const kGooglePlaceAutocompleteEndpoint = '/places/google/autocomplete';

/// List itineraries the authenticated user may edit but does not own. Returns
/// feed-shaped rows (summary + owner attribution), newest first.
const kSharedWithMeEndpoint = '/itineraries/shared-with-me';

/// Save (POST) or unsave (DELETE) an itinerary for the current user.
String itinerarySaveEndpoint(String id) => '/itineraries/$id/save';

/// CRUD for a single itinerary.
String itineraryEndpoint(String id) => '/itineraries/$id';

/// The Edit itinerary form's save (multipart PATCH): its fields and, from the
/// owner, a cover change, checked under one If-Match and one edit claim.
String itineraryFormEndpoint(String id) => '/itineraries/$id/form';

/// Add a stop to an itinerary / list stops.
String itineraryStopsEndpoint(String id) => '/itineraries/$id/stops';

/// Batch reorder of stops within tracks (POST). Server computes new
/// fractional-index ranks from the order the client sends.
String itineraryReorderEndpoint(String id) => '/itineraries/$id/reorder';

/// Update or delete a single stop.
String itineraryStopEndpoint(String id, String stopId) =>
    '/itineraries/$id/stops/$stopId';

/// Add an annotation to a stop.
String stopAnnotationsEndpoint(String id, String stopId) =>
    '/itineraries/$id/stops/$stopId/annotations';

/// Update or delete a single stop annotation.
String stopAnnotationEndpoint(String id, String stopId, String annotationId) =>
    '/itineraries/$id/stops/$stopId/annotations/$annotationId';

/// Add an itinerary-level annotation.
String itineraryAnnotationsEndpoint(String id) =>
    '/itineraries/$id/annotations';

/// Update or delete a single itinerary-level annotation.
String itineraryAnnotationEndpoint(String id, String annotationId) =>
    '/itineraries/$id/annotations/$annotationId';

/// Accept a specific follow request.
String acceptFollowRequestEndpoint(String followId) =>
    '/users/me/follow-requests/$followId/accept';

/// Reject a specific follow request.
String rejectFollowRequestEndpoint(String followId) =>
    '/users/me/follow-requests/$followId';

// ---------------------------------------------------------------------------
// Allowlist endpoints (restricted visibility)
// ---------------------------------------------------------------------------

/// List or add users to the restricted allowlist.
String itineraryAllowedUsersEndpoint(String id) =>
    '/itineraries/$id/allowed-users';

/// Remove a specific user from the restricted allowlist.
String itineraryAllowedUserEndpoint(String id, String userId) =>
    '/itineraries/$id/allowed-users/$userId';

// ---------------------------------------------------------------------------
// Collaborative editing — editors and the edit lock
// ---------------------------------------------------------------------------

/// The HTTP header carrying the edit claim on every itinerary mutation.
/// Must also be listed in the backend's CORS allow_headers, or the browser
/// preflight fails before the request is ever sent.
const kEditLockHeader = 'X-Edit-Lock';

/// List or add users who may edit this itinerary.
String itineraryEditorsEndpoint(String id) => '/itineraries/$id/editors';

/// Revoke a specific user's edit rights.
String itineraryEditorEndpoint(String id, String userId) =>
    '/itineraries/$id/editors/$userId';

/// Claim (POST), read (GET), or release (DELETE) the edit lock.
String itineraryLockEndpoint(String id) => '/itineraries/$id/lock';

/// Keep a claim alive while the user is editing.
String itineraryLockHeartbeatEndpoint(String id) =>
    '/itineraries/$id/lock/heartbeat';

// ---------------------------------------------------------------------------
// User itinerary endpoints
// ---------------------------------------------------------------------------

/// List itineraries visible to the authenticated user on another user's profile.
String userItinerariesEndpoint(String userId) => '/users/$userId/itineraries';

// ---------------------------------------------------------------------------
// Transit segment endpoints
// ---------------------------------------------------------------------------

/// Create a segment or list segments for an itinerary.
/// Note: listing is not used by Flutter — segments are embedded in the
/// full itinerary detail returned by [itineraryEndpoint].
String itinerarySegmentsEndpoint(String id) => '/itineraries/$id/segments';

/// Update or delete a single segment (full leg replacement on PATCH).
String itinerarySegmentEndpoint(String id, String segmentId) =>
    '/itineraries/$id/segments/$segmentId';
// Individual leg CRUD endpoints (POST/PATCH/DELETE .../legs/{legId}) are
// not used by Flutter — the segment PATCH does a full leg replacement instead.
// Those endpoints are defined in the backend for future API consumers.

// ---------------------------------------------------------------------------
// Share endpoints
// ---------------------------------------------------------------------------

/// Base URL for the HTML share landing pages.
const kShareBaseUrl = String.fromEnvironment(
  'SHARE_BASE_URL',
  defaultValue: 'http://localhost:8000',
);

/// Public-facing Terms of Service page URL.
const kTermsUrl = '$kShareBaseUrl/terms';

/// Public-facing Privacy Policy page URL.
const kPrivacyPolicyUrl = '$kShareBaseUrl/privacy';

/// Returns the public share URL for a given itinerary ID.
String shareUrlFor(String itineraryId) => '$kShareBaseUrl/share/i/$itineraryId';

/// Public landing page for a profile. Keyed by username, not id: usernames are
/// immutable here (PATCH /users/me deliberately excludes them), so the link
/// cannot rot, and a handle survives being pasted into a chat readably.
String profileShareUrlFor(String username) =>
    '$kShareBaseUrl/share/u/$username';

// ---------------------------------------------------------------------------
// Rating endpoints
// ---------------------------------------------------------------------------

/// Submit or update the current user's rating for an itinerary.
String itineraryRatingsEndpoint(String id) => '/itineraries/$id/ratings';

/// Get or delete the current user's own rating.
String itineraryMyRatingEndpoint(String id) => '/itineraries/$id/ratings/me';

// ---------------------------------------------------------------------------
// Reports
// ---------------------------------------------------------------------------

/// Report content for moderation (auth optional server-side). Targets are
/// polymorphic — see ReportTarget.
const kReportsEndpoint = '/reports';

// ---------------------------------------------------------------------------
// Bug reports
// ---------------------------------------------------------------------------

/// Submit an in-app bug report (auth optional — someone stuck on the login
/// screen still needs to be able to report it). Multipart: the screenshot rides
/// in the same request as the message and diagnostics.
const kBugReportsEndpoint = '/bug-reports';

// ---------------------------------------------------------------------------
// Blocking
// ---------------------------------------------------------------------------

/// Block / unblock a user (POST / DELETE on the same path).
String kBlockEndpoint(String userId) => '/users/$userId/block';

/// The accounts the current user has blocked.
const kMyBlocksEndpoint = '/users/me/blocks';

// ---------------------------------------------------------------------------
// Notifications
// ---------------------------------------------------------------------------

/// The in-app notification feed. Returns the page AND the unread count, so
/// opening the screen does not need a second call for the badge. DELETE on the
/// same path empties the feed.
const kNotificationsEndpoint = '/notifications';

/// Delete one notification. Idempotent — a row already gone still answers 204,
/// which is what lets the client send this only after it has removed the row.
String notificationEndpoint(String id) => '/notifications/$id';

/// Badge count on its own. Polled, and cheap: an unchanged count comes back as
/// a 304 with no body via the ETag middleware.
const kNotificationsUnreadCountEndpoint = '/notifications/unread-count';

/// Mark notifications read. Omit `ids` in the body to mark all of them.
const kNotificationsReadEndpoint = '/notifications/read';

// ---------------------------------------------------------------------------
// Push notifications (FCM)
// ---------------------------------------------------------------------------

/// Register or refresh this device's FCM token. Idempotent: the client posts on
/// every permission grant and every token rotation, and the server upserts.
const kDevicesEndpoint = '/devices';

/// Unregister one device. Called on sign-out — a token that outlives the
/// session would deliver the previous user's notifications to the next one.
/// The token is URL-encoded: FCM tokens are opaque and may carry ':'.
String deviceEndpoint(String token) =>
    '/devices/${Uri.encodeComponent(token)}';

// ---------------------------------------------------------------------------
// Safety / compliance surfaces
// ---------------------------------------------------------------------------

/// Community guidelines, served by the backend so updating them is a deploy
/// rather than an app-store submission.
const kGuidelinesUrl = '$kShareBaseUrl/guidelines';

/// The web help centre. Longer-form than the in-app FAQ and updated on a
/// deploy rather than a store release, so it can cover the current server
/// behaviour; the in-app FAQ deliberately stays shipped with the binary.
/// Append `?lang=` like legalDocUrl does — the server honours it.
const kHelpCenterUrl = '$kShareBaseUrl/help';

/// Published abuse contact. Must match the backend's ABUSE_CONTACT_EMAIL and
/// the store listing — reviewers compare them.
const kAbuseContactEmail = 'abuse@ntripi.app';

/// Ordinary support mail. Kept separate from the abuse address so a "how do I
/// reorder stops" question never lands in the safety queue.
const kSupportContactEmail =
    String.fromEnvironment('SUPPORT_EMAIL', defaultValue: 'support@ntripi.app');

/// General and business enquiries — press, partnerships. Distinct from
/// kSupportContactEmail so a user's help request never lands in a business
/// inbox, or the reverse.
const kGeneralContactEmail =
    String.fromEnvironment('CONTACT_EMAIL', defaultValue: 'contact@ntripi.app');
