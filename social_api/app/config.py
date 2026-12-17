"""
config.py — Application configuration using pydantic-settings.

Why pydantic-settings?
  - Automatically reads from environment variables AND a .env file.
  - Validates types at startup (e.g., int for port, bool for DEBUG).
  - Provides auto-completion and type safety across the codebase.
  - Centralises all configuration in one place — no scattered os.getenv() calls.

Why @lru_cache on get_settings()?
  - Settings parsing happens once at first call, then the result is cached.
  - This means the .env file is read only once, no matter how many modules
    call get_settings(). It behaves like a singleton without a class.
  - FastAPI's Depends() works perfectly with lru_cache'd callables.
"""

import re
from functools import lru_cache
from urllib.parse import urlsplit
from pydantic import Field, model_validator
from pydantic_settings import BaseSettings, SettingsConfigDict

from app.constants.report_reasons import REPORT_REASONS
from app.constants.translation_languages import TARGET_LANGUAGES

# Accepted values for TEXT_MODERATION_PROVIDER. "local" needs no network;
# "disabled" is the dev/test default and skips every scan.
TEXT_MODERATION_PROVIDERS = ("openai", "local", "disabled")

# Accepted values for MODERATION_PROVIDER — the service that scans uploaded
# images. Also the values image_moderation_logs.provider may hold.
IMAGE_MODERATION_PROVIDERS = ("rekognition", "google_vision")

# Cloud Vision's SafeSearch likelihoods, lowest first. Google's UNKNOWN is not on
# the scale: it ranks nothing, so it can neither approve nor reject.
GOOGLE_LIKELIHOODS = ("VERY_UNLIKELY", "UNLIKELY", "POSSIBLE", "LIKELY", "VERY_LIKELY")
# The levels a MODERATION_GOOGLE_*_LIKELIHOOD threshold may name.
GOOGLE_THRESHOLD_LIKELIHOODS = ("POSSIBLE", "LIKELY", "VERY_LIKELY")

# Accepted names in TRANSLATION_PROVIDERS, which a deployment lists in the
# order they should be tried.
TRANSLATION_PROVIDER_NAMES = ("openai", "azure")

# A 10-character Team ID, then a reverse-DNS bundle id — Apple's appID form.
_IOS_APP_ID = re.compile(r"^[A-Z0-9]{10}\.[A-Za-z0-9-]+(\.[A-Za-z0-9-]+)+$")
_ANDROID_PACKAGE = re.compile(r"^[A-Za-z][A-Za-z0-9_]*(\.[A-Za-z][A-Za-z0-9_]*)+$")
# A bare host name of two or more labels — no scheme, port or path.
_HOSTNAME = re.compile(r"^[a-z0-9]([a-z0-9-]*[a-z0-9])?(\.[a-z0-9]([a-z0-9-]*[a-z0-9])?)+$")


class Settings(BaseSettings):
    """
    All application configuration lives here.
    pydantic-settings automatically reads these from environment variables
    (case-insensitive). If a .env file is present, it is loaded first.
    """

    # PostgreSQL connection URL.
    # Format: postgresql://user:password@host:port/dbname
    DATABASE_URL: str

    # Secret key used to sign JWT tokens.
    # Generate a strong one with: openssl rand -hex 32
    # min_length=32 ensures startup fails fast if a weak or placeholder key is used.
    SECRET_KEY: str = Field(min_length=32)

    # JWT signing algorithm. HS256 uses a symmetric shared secret,
    # which is appropriate when both signing and verifying happen in the same service.
    ALGORITHM: str = "HS256"

    # Mobile JWT access-token lifespan in minutes. Short by design:
    # paired with a refresh token, the access token is what protects API
    # calls, and short windows limit damage if it leaks. The Flutter
    # client refreshes transparently before expiry.
    ACCESS_TOKEN_EXPIRE_MINUTES: int = 15

    # Refresh-token lifespan in days. After this much inactivity the user
    # must log in again. Rotates on every refresh (RFC 6749 best practice).
    REFRESH_TOKEN_EXPIRE_DAYS: int = 30

    # How long a security_audit_log row (a password event, with its IP address
    # and browser) is kept before the sweep deletes it: long enough to answer a
    # "was that me?" months later. The privacy policy must state the same period.
    SECURITY_LOG_RETENTION_DAYS: int = Field(default=365, ge=1)

    # How long the moderation decisions and reports about an account, a trip or
    # a review — and the photos kept as evidence — outlive it once it is
    # deleted, counted from the last decision or report about it (the sweep).
    # Lower it freely; above privacy.MODERATION_RECORDS_MAX_YEARS, the period
    # Privacy §10 promises, the app refuses to start.
    MODERATION_RECORD_RETENTION_YEARS: int = Field(default=5, ge=1)

    # Debug mode: enables verbose errors and relaxed CORS in development.
    # ALWAYS set to False in production.
    DEBUG: bool = False

    # Allowed CORS origins in production mode.
    # In DEBUG mode this is overridden to allow all origins.
    ALLOWED_ORIGINS: str = "https://your-frontend-domain.com"

    # Allowed Host headers for TrustedHostMiddleware (host-header injection prevention).
    # List apex and wildcard separately — the wildcard alone does not match the apex
    # in Starlette's TrustedHostMiddleware.
    ALLOWED_HOSTS: str = "ntripi.app,*.ntripi.app"

    # Header that carries the real client IP, set by the edge proxy and never by
    # the client. X-Forwarded-For cannot serve: Cloudflare appends to a caller's
    # copy, so its leftmost entry is caller-chosen. Empty = trust X-Forwarded-For
    # alone (only safe where nothing sits in front of the proxy tier).
    CLIENT_IP_HEADER: str = "cf-connecting-ip"

    # Requests slower than this (ms) log a WARNING timing line; 0 logs all, for investigations.
    SLOW_REQUEST_LOG_MS: int = Field(default=1000, ge=0)

    # Base URL used to construct share links sent via the share sheet.
    # In production: SHARE_BASE_URL=https://ntripi.app
    share_base_url: str = "http://localhost:8000"

    # False on a public copy that is not the real site (staging): every answer
    # then tells search engines not to list it. It hides nothing from people.
    SEARCH_INDEXING: bool = True

    # ── App links: shared /share/* links open the installed app ─────────────
    # "Unset = invisible": with these empty the /.well-known association files
    # 404, so no device ever hands a link to the app — exactly as before.
    # iOS: `TEAMID.bundle.id`, comma-separated, written into
    # apple-app-site-association. Apple matches it against the signed app.
    IOS_APP_IDS: str = ""
    # Android: the applicationId plus the SHA-256 of every certificate a
    # shipped build is signed with — Play app signing (every Play install,
    # internal testing included) and the upload key (locally built releases).
    ANDROID_APP_PACKAGE: str = ""
    ANDROID_CERT_SHA256: str = ""
    # Numeric App Store id: turns on Safari's Smart App Banner. Safari only
    # draws it once the app is live in the store.
    IOS_APP_STORE_ID: str = ""
    # Where every download button on the web goes — the share pages, the
    # homepage, the help centre's, and the web app's banner (written into its
    # index.html at serve time). Empty = that store's button says the app is
    # coming soon, and asks for nothing; launch day is a variable change.
    APP_STORE_URL: str = ""
    PLAY_STORE_URL: str = ""
    # A second host for the share pages' iPhone "Open in Ntripi" button: iOS
    # opens an app only for a link to another domain than the page's own.
    # Runner.entitlements claims it (applinks:open.ntripi.app), and everything
    # on it but /.well-known goes back to SHARE_BASE_URL (middleware/open_host.py).
    # Empty = no iPhone button, and the host serves nothing special.
    APP_OPEN_HOST: str = ""

    # Minimum number of ratings an itinerary needs before it can surface in the
    # "Top" discovery feed — stops a single 5-star trip from dominating. Kept as
    # an env var so the bar can be lowered while the catalogue is young and raised
    # as ratings accumulate.
    FEED_TOP_MIN_RATINGS: int = 3

    # Google Sign-In OAuth 2.0 client IDs (from Google Cloud Console). A verified
    # Google ID token's `aud` must match one of these. Android tokens carry the
    # WEB client id as `aud` (via serverClientId); the Android id is listed for
    # completeness. All empty = Google sign-in effectively disabled.
    GOOGLE_WEB_CLIENT_ID: str = ""
    GOOGLE_IOS_CLIENT_ID: str = ""
    GOOGLE_ANDROID_CLIENT_ID: str = ""

    # Transactional email (password reset, email verification).
    # EMAIL_BACKEND: "console" logs the message + link to stdout (dev default,
    # no provider needed); "resend" sends via the Resend HTTP API.
    EMAIL_BACKEND: str = "console"
    RESEND_API_KEY: str | None = None
    EMAIL_FROM: str = "Ntripi <noreply@ntripi.app>"

    # Where new-content-report notification emails go. Unset = reports are only
    # logged to the DB and the email step is skipped with a warning.
    OPERATOR_EMAIL: str | None = None

    # Admin moderation dashboard (/admin). Feature is OFF unless BOTH basic-auth
    # credentials are set — otherwise every /admin route returns 404 (the panel
    # is invisible, not merely locked). The HTTP Basic layer is a coarse gate in
    # front of the per-admin session login. ADMIN_SESSION_EXPIRE_MINUTES is the
    # admin session-cookie lifetime (default 12h).
    ADMIN_BASIC_USERNAME: str | None = None
    ADMIN_BASIC_PASSWORD: str | None = None
    ADMIN_SESSION_EXPIRE_MINUTES: int = 720

    # When True, new passwords are checked against Have I Been Pwned's breach
    # corpus (k-anonymity range API) and rejected if seen. The check fails open
    # (a HIBP outage never blocks a change). Disable in offline dev / tests.
    PWNED_CHECK_ENABLED: bool = True

    # Storage configuration — where user-uploaded files (cover images, etc.) are kept.
    # Set STORAGE_BACKEND="r2" and supply the R2_* vars below to activate Cloudflare R2.
    # "filesystem" is the local/fallback default and requires a Railway persistent volume.
    STORAGE_BACKEND: str = "filesystem"
    STORAGE_FILESYSTEM_PATH: str = "/app/uploads"
    STORAGE_PUBLIC_URL_PREFIX: str = "/uploads"

    # Cloudflare R2 credentials — only required when STORAGE_BACKEND="r2".
    # R2_ENDPOINT: https://<account-id>.r2.cloudflarestorage.com
    # R2_PUBLIC_URL: public serving URL — either the r2.dev subdomain
    #   (https://pub-<hash>.r2.dev) or a custom domain (https://images.ntripi.app).
    R2_ACCESS_KEY_ID: str | None = None
    R2_SECRET_ACCESS_KEY: str | None = None
    R2_BUCKET: str | None = None
    R2_ENDPOINT: str | None = None
    R2_PUBLIC_URL: str | None = None

    # Image moderation — scans processed uploads before storage, with the service
    # MODERATION_PROVIDER names: "rekognition" (AWS, the default) or
    # "google_vision" (Google Cloud Vision, called in the EU). Switching is a
    # config change only. Disabled (or the selected provider's settings missing)
    # = uploads are stored unscanned, exactly as before.
    MODERATION_ENABLED: bool = False
    MODERATION_PROVIDER: str = "rekognition"
    # Rekognition only. Thresholds are 0-100 confidence percentages, tunable
    # without redeploy.
    MODERATION_AWS_ACCESS_KEY_ID: str | None = None
    MODERATION_AWS_SECRET_ACCESS_KEY: str | None = None
    MODERATION_AWS_REGION: str | None = None
    MODERATION_REJECT_THRESHOLD: float = 80.0  # hard reject: image not stored, 422
    MODERATION_FLAG_THRESHOLD: float = 50.0  # soft flag: stored + logged + operator email
    # Cloud Vision only. The service-account key as raw JSON, like
    # FCM_SERVICE_ACCOUNT_JSON but never the same key: one key per job, so
    # revoking either never stops the other.
    MODERATION_GOOGLE_SERVICE_ACCOUNT_JSON: str | None = None
    # SafeSearch likelihoods (POSSIBLE / LIKELY / VERY_LIKELY), not percentages:
    # Google gives a level, never a confidence.
    MODERATION_GOOGLE_REJECT_LIKELIHOOD: str = "VERY_LIKELY"  # adult/violence: not stored, 422
    MODERATION_GOOGLE_FLAG_LIKELIHOOD: str = "LIKELY"  # + racy/medical: stored + operator email

    # Known-CSAM hash matching is NOT done here: Cloudflare's CSAM Scanning Tool
    # does it at the edge on served content (dashboard toggle, no app config).
    # It requires R2 behind a proxied custom domain — see docs/media_pipeline_spec.md.

    # Text moderation — scans user prose (titles, descriptions, notes, bios…)
    # before the write. Swapping providers is a config change only:
    #   "openai"   — OpenAI Moderation API, falls back to "local" on failure
    #   "local"    — alt-profanity-check, self-contained, no network
    #   "disabled" — no scanning at all (dev/test default)
    TEXT_MODERATION_PROVIDER: str = "disabled"
    OPENAI_API_KEY: str | None = None
    TEXT_MODERATION_MODEL: str = "omni-moderation-latest"
    TEXT_MODERATION_TIMEOUT_SECONDS: float = 5.0
    # Verdicts are cached by hash(text + model + policy version) so identical
    # text is never re-submitted; entries expire after this many days.
    TEXT_MODERATION_CACHE_TTL_DAYS: int = 30
    # Reviewed decision rows are purged after this long (unreviewed rows are
    # never purged — they are the moderator queue).
    TEXT_MODERATION_LOG_RETENTION_DAYS: int = 90

    # ── Translation of user content ─────────────────────────────────────────
    # Languages the save-time detector may answer with: "all" (lingua's 75) or
    # comma-separated ISO 639-1 codes. A shorter list loads fewer models, but
    # text in a language outside it is then forced onto its nearest neighbour
    # in the list — which can hide "See translation" from a reader who needs it.
    TRANSLATION_DETECT_LANGS: str = "all"
    # Engines that translate, tried in the order listed: comma-separated names
    # from TRANSLATION_PROVIDER_NAMES. Empty (the default) = translation is off.
    # A provider listed without its key refuses to boot — the same stance as
    # TEXT_MODERATION_PROVIDER.
    TRANSLATION_PROVIDERS: str = ""
    # OpenAI model used with structured outputs. Reuses OPENAI_API_KEY.
    TRANSLATION_MODEL: str = "gpt-6-luna"
    # Sent as reasoning.effort; empty omits the parameter. The lowest accepted
    # value depends on the model: "none" for gpt-6-luna, "minimal" for gpt-5.
    TRANSLATION_REASONING_EFFORT: str = "none"
    TRANSLATION_TIMEOUT_SECONDS: float = 10.0
    # Azure AI Translator (REST v3), the fallback. REGION is required for a
    # regional or multi-service resource and optional for a global one.
    AZURE_TRANSLATOR_KEY: str | None = None
    AZURE_TRANSLATOR_REGION: str | None = None
    AZURE_TRANSLATOR_ENDPOINT: str = "https://api.cognitive.microsofttranslator.com"
    # Languages a reader may translate into: the app's own locales. Each must
    # be in constants/translation_languages.py.
    TRANSLATION_SUPPORTED_LANGS: str = "en,fr,es,de,ar,zh"
    # When text moderation is on, score every translation before it is cached.
    # A translation is machine output served to every later reader, so text an
    # instruction hidden in the source talked a model into must not be.
    TRANSLATION_MODERATE_OUTPUT: bool = True
    # Fields one reader may send to an engine per clock hour. Only cache misses
    # count — a translation someone already paid for is free to read.
    TRANSLATION_USER_HOURLY_LIMIT: int = Field(default=200, ge=1)
    # Characters per UTC day each engine may be sent. Past it the engine is
    # skipped until midnight UTC; with every engine past its budget, readers keep
    # the original. The Azure default keeps the F0 tier inside its 2M chars/month.
    TRANSLATION_DAILY_CHAR_BUDGET: int = Field(default=500_000, ge=0)  # OpenAI
    AZURE_TRANSLATOR_DAILY_CHAR_BUDGET: int = Field(default=60_000, ge=0)
    # Public trip titles are translated into these in the background, on
    # publish and on a title change, so feed cards need no request. Empty = off.
    TRANSLATION_PRETRANSLATE_LANGS: str = "en,fr,es,de,ar,zh"

    # ── Google Maps Platform (place search + map embeds) ────────────────────
    # Two keys, one per job, each OFF while unset ("unset = invisible", as Jira):
    # the Places key stays on the server (API-restricted to Places API (New));
    # the Embed key is written into /embed/* pages a browser loads, so it must be
    # referrer-restricted to this site (plus the dev API host).
    GOOGLE_PLACES_API_KEY: str = ""
    GOOGLE_MAPS_EMBED_API_KEY: str = ""
    # Autocomplete is billed per request, so each user has an hourly budget.
    GOOGLE_PLACES_USER_HOURLY_LIMIT: int = Field(default=60, ge=1)
    GOOGLE_PLACES_TIMEOUT_SECONDS: float = Field(default=5.0, gt=0)
    # Google recommends refreshing a stored place ID once it is a year old; the
    # IDs-only Place Details call that does it is free.
    GOOGLE_PLACE_REFRESH_DAYS: int = Field(default=365, ge=1)
    GOOGLE_PLACE_REFRESH_BATCH: int = Field(default=100, ge=1)
    # slowapi per-IP guards in front of the per-user budget and the embed pages.
    PLACE_SEARCH_RATE_LIMIT: str = "60/minute"
    EMBED_RATE_LIMIT: str = "240/minute"
    # Who may frame /embed/* (CSP frame-ancestors). 'self' covers the deployed
    # web app; a local web build on another port needs its origin added here.
    EMBED_FRAME_ANCESTORS: str = "'self'"

    # Hours after which an unreviewed report is auto-actioned. The DSA clock is
    # 24h from when the report is *filed*, and the sweep only runs periodically,
    # so the cap is 22 to leave margin for a missed run during a deploy.
    MODERATION_SLA_HOURS: int = Field(default=20, ge=1, le=22)

    # Moderation sweep (SLA enforcement, pending re-checks, cache purge). One of
    # the two must be configured or the sweep never runs: SWEEP_IN_PROCESS for a
    # timer inside the app (simplest on a single instance), or an external
    # scheduler POSTing the endpoint (unaffected by deploys, which restart the
    # in-process timer).
    # SWEEP_TOKEN unset = POST /internal/moderation-sweep returns 404 (the
    # endpoint is invisible, not merely locked — same rule as /admin).
    SWEEP_TOKEN: str | None = None
    SWEEP_IN_PROCESS: bool = False
    SWEEP_INTERVAL_MINUTES: int = 30

    # Distinct reporters required before content is hidden immediately, per
    # report category. One user reporting repeatedly counts once.
    REPORT_HIDE_THRESHOLDS: str = (
        "csam:1,sexual_content:1,violence_threat:1,"
        "hate_speech:2,harassment:2,other:3,spam:4"
    )
    # slowapi limit string for POST /reports — blunts report griefing.
    REPORT_RATE_LIMIT: str = "10/hour"

    # slowapi limit string for the /share/* pages, per client IP. Generous: a
    # person never reaches it and a search engine spreads its crawl across many
    # IPs — it exists to stop one scraper hammering the origin.
    SHARE_RATE_LIMIT: str = "120/minute"

    # slowapi limit string for POST /web/delete-account-request, per client IP.
    # Each request can email a stranger's address a link, so it is held to the
    # appeal-request limit; nobody needs more than a few.
    ACCOUNT_DELETION_RATE_LIMIT: str = "5/hour"

    # Published abuse contact. Must match the app-store listing; use the domain
    # address, never a personal one.
    ABUSE_CONTACT_EMAIL: str = "abuse@ntripi.app"

    # The other three published mailboxes, cited by the help centre and its
    # ContactPage structured data. Defaults match the Flutter constants in
    # lib/core/api/api_endpoints.dart — change both together or the app and the
    # website publish different addresses.
    SUPPORT_CONTACT_EMAIL: str = "support@ntripi.app"
    PRIVACY_CONTACT_EMAIL: str = "privacy@ntripi.app"
    GENERAL_CONTACT_EMAIL: str = "contact@ntripi.app"

    # ── In-app bug reports (shake to report) ────────────────────────────────
    # slowapi limit string for POST /bug-reports. Lower than the report limit:
    # each one carries a screenshot upload.
    BUG_REPORT_RATE_LIMIT: str = "5/hour"
    # How long a CLOSED bug report and its screenshot are kept. A screenshot can
    # contain another user's content, so unbounded retention is a liability, not
    # just clutter. Open reports are never purged — they haven't been read yet.
    BUG_REPORT_RETENTION_DAYS: int = 180

    # ── Jira hand-off (/admin/bugs → "Create Jira issue") ───────────────────
    # Feature is OFF unless all four of BASE_URL/EMAIL/API_TOKEN/PROJECT_KEY are
    # set — the button is simply not rendered, same "unset = invisible" rule as
    # ADMIN_BASIC_*. Free to use: the Jira Cloud REST API carries no per-call
    # charge and the token is minted at id.atlassian.com → API tokens.
    JIRA_BASE_URL: str | None = None
    JIRA_EMAIL: str | None = None
    JIRA_API_TOKEN: str | None = None
    # The project KEY (e.g. "NTRIPI"), not a numeric id — REST v3 accepts either
    # but the key is what an operator can read off their own board.
    JIRA_PROJECT_KEY: str | None = None
    # Issue type NAME. Must exist in that project; a wrong value is the most
    # likely first failure and Jira's 400 body names the field.
    JIRA_ISSUE_TYPE: str = "Bug"
    JIRA_TIMEOUT_SECONDS: float = 10.0

    # ── In-app notifications ────────────────────────────────────────────────
    # How long a READ notification is kept before the sweep purges it. An unread
    # row survives this window however old: an author who has not opened the app
    # since their content was hidden still needs to find out why. No feature
    # flag — this is core UX, not an optional integration.
    NOTIFICATION_RETENTION_DAYS: int = 90
    # Hard ceiling regardless of read state. The read window above is the normal
    # path; this exists so a feed nobody ever opens cannot grow forever. A
    # year-old unread notice is not actionable — and the moderation record it
    # might carry lives permanently on /settings/account-status either way.
    NOTIFICATION_MAX_AGE_DAYS: int = 365

    # ── Push notifications (FCM HTTP v1) ────────────────────────────────────
    # OFF unless BOTH of PROJECT_ID/SERVICE_ACCOUNT_JSON are set — same
    # "unset = invisible" rule as JIRA_*: nothing is sent, no error is raised,
    # and the in-app feed plus the client's 60s poll behave exactly as before.
    # Push is a latency improvement over that poll, never a replacement: FCM
    # delivery is best-effort and OEM battery managers drop it routinely.
    FCM_PROJECT_ID: str | None = None
    # The service-account key as raw JSON, NOT a path — Railway gives us no
    # filesystem to drop a key file onto. Minted at Firebase → Project settings
    # → Service accounts → Generate new private key.
    FCM_SERVICE_ACCOUNT_JSON: str | None = None
    # Tighter than the other integrations' 10 s: this one runs INLINE in the
    # user's request, after their commit and before their response. A normal
    # FCM call is well under a second, and the send loop abandons the whole
    # notification on the first unreachable device, so this bounds the delay a
    # slow FCM can add to a follow or a save.
    FCM_TIMEOUT_SECONDS: float = 5.0
    # A device that has not checked in for this long is presumed uninstalled.
    # Tokens are also pruned on-demand whenever FCM answers UNREGISTERED; this
    # only catches the devices that go quiet without ever telling us.
    DEVICE_TOKEN_RETENTION_DAYS: int = 180

    # ── Collaborative editing: the edit lock ────────────────────────────────
    # There is no expires_at column — staleness is derived from
    # last_heartbeat_at against these windows at read time, so raising the TTL
    # takes effect on claims that already exist.
    # What the server tells the client to use as its ping interval.
    EDIT_LOCK_HEARTBEAT_SECONDS: int = 30
    # Three missed beats and the holder renders to other editors as "inactive".
    # Purely presentational: nobody may take the claim yet.
    EDIT_LOCK_IDLE_SECONDS: int = 90
    # Silence this long and any editor may take the claim over. The owner never
    # waits for it.
    EDIT_LOCK_TTL_SECONDS: int = 300

    # Tell pydantic-settings to look for a .env file in the working directory.
    # extra="ignore" means unknown .env keys don't cause validation errors.
    model_config = SettingsConfigDict(env_file=".env", extra="ignore")

    @model_validator(mode="after")
    def _validate_text_moderation(self) -> "Settings":
        """Fail fast at startup rather than silently degrading later: an unknown
        provider name, an OpenAI selection with no key, or an unparseable
        threshold string are all misconfigurations we cannot recover from."""
        if self.TEXT_MODERATION_PROVIDER not in TEXT_MODERATION_PROVIDERS:
            raise ValueError(
                f"TEXT_MODERATION_PROVIDER must be one of "
                f"{', '.join(TEXT_MODERATION_PROVIDERS)}"
            )
        if self.TEXT_MODERATION_PROVIDER == "openai" and not self.OPENAI_API_KEY:
            raise ValueError(
                "TEXT_MODERATION_PROVIDER='openai' requires OPENAI_API_KEY"
            )
        self.report_hide_thresholds  # noqa: B018 — parse now so a typo fails at boot
        return self

    @model_validator(mode="after")
    def _validate_image_moderation(self) -> "Settings":
        """Refuse an image-moderation setup that names something we cannot run:
        an unknown provider, an unknown likelihood, or a reject level below the
        flag level — which would reject images it never flags."""
        if self.MODERATION_PROVIDER not in IMAGE_MODERATION_PROVIDERS:
            raise ValueError(
                f"MODERATION_PROVIDER must be one of "
                f"{', '.join(IMAGE_MODERATION_PROVIDERS)}"
            )
        for name in ("MODERATION_GOOGLE_REJECT_LIKELIHOOD", "MODERATION_GOOGLE_FLAG_LIKELIHOOD"):
            if getattr(self, name) not in GOOGLE_THRESHOLD_LIKELIHOODS:
                raise ValueError(
                    f"{name} must be one of {', '.join(GOOGLE_THRESHOLD_LIKELIHOODS)}"
                )
        if (
            GOOGLE_LIKELIHOODS.index(self.MODERATION_GOOGLE_REJECT_LIKELIHOOD)
            < GOOGLE_LIKELIHOODS.index(self.MODERATION_GOOGLE_FLAG_LIKELIHOOD)
        ):
            raise ValueError(
                "MODERATION_GOOGLE_REJECT_LIKELIHOOD may not be below "
                "MODERATION_GOOGLE_FLAG_LIKELIHOOD"
            )
        return self

    @model_validator(mode="after")
    def _validate_sweep_deadline(self) -> "Settings":
        # In-process, a report can wait the SLA plus one whole interval before a
        # run sees it; past 24h that breaches the deadline the SLA exists for.
        if (
            self.SWEEP_IN_PROCESS
            and self.MODERATION_SLA_HOURS * 60 + self.SWEEP_INTERVAL_MINUTES > 24 * 60
        ):
            raise ValueError(
                "MODERATION_SLA_HOURS plus SWEEP_INTERVAL_MINUTES must stay within 24h"
            )
        return self

    @model_validator(mode="after")
    def _validate_moderation_record_retention(self) -> "Settings":
        # Data already kept was promised the policy's period: keeping it longer
        # needs a new policy first, not a variable.
        from app.constants.privacy import MODERATION_RECORDS_MAX_YEARS
        if self.MODERATION_RECORD_RETENTION_YEARS > MODERATION_RECORDS_MAX_YEARS:
            raise ValueError(
                "MODERATION_RECORD_RETENTION_YEARS must be <= "
                f"{MODERATION_RECORDS_MAX_YEARS}: Privacy §10 promises moderation "
                f"records last at most {MODERATION_RECORDS_MAX_YEARS} years after what "
                "they concern is deleted. Raise it there first."
            )
        return self

    @model_validator(mode="after")
    def _validate_notification_retention(self) -> "Settings":
        # A cap below the read window would silently shorten it — a
        # misconfiguration that looks like working retention right up until
        # someone loses a notice early.
        if self.NOTIFICATION_MAX_AGE_DAYS < self.NOTIFICATION_RETENTION_DAYS:
            raise ValueError(
                "NOTIFICATION_MAX_AGE_DAYS must be >= NOTIFICATION_RETENTION_DAYS"
            )
        return self

    @model_validator(mode="after")
    def _validate_edit_lock_windows(self) -> "Settings":
        # A claim that becomes takeable before it even reads as inactive would
        # be stolen out from under someone the UI still shows as editing.
        if self.EDIT_LOCK_TTL_SECONDS <= self.EDIT_LOCK_IDLE_SECONDS:
            raise ValueError(
                "EDIT_LOCK_TTL_SECONDS must be > EDIT_LOCK_IDLE_SECONDS"
            )
        # One dropped ping is normal on mobile; flagging the holder inactive
        # after a single miss would make the indicator meaningless.
        if self.EDIT_LOCK_IDLE_SECONDS < 2 * self.EDIT_LOCK_HEARTBEAT_SECONDS:
            raise ValueError(
                "EDIT_LOCK_IDLE_SECONDS must be >= 2 * EDIT_LOCK_HEARTBEAT_SECONDS"
            )
        if self.EDIT_LOCK_HEARTBEAT_SECONDS < 5:
            raise ValueError("EDIT_LOCK_HEARTBEAT_SECONDS must be >= 5")
        return self

    @model_validator(mode="after")
    def _validate_translation_detect_langs(self) -> "Settings":
        # Parse now so a typo fails at boot, not on the first save that
        # needs a language.
        self.translation_detect_langs  # noqa: B018
        return self

    @model_validator(mode="after")
    def _validate_translation(self) -> "Settings":
        """Refuse a translation setup that would quietly translate nothing: an
        unknown provider, a provider without its key, or a target language the
        prompts and Azure codes do not cover."""
        providers = self.translation_providers
        if "openai" in providers and not self.OPENAI_API_KEY:
            raise ValueError(
                "TRANSLATION_PROVIDERS includes 'openai', which requires OPENAI_API_KEY"
            )
        if "azure" in providers and not self.AZURE_TRANSLATOR_KEY:
            raise ValueError(
                "TRANSLATION_PROVIDERS includes 'azure', which requires AZURE_TRANSLATOR_KEY"
            )
        self.translation_supported_langs  # noqa: B018 — parse now
        unsupported = [
            code for code in self.translation_pretranslate_langs
            if code not in self.translation_supported_langs
        ]
        if unsupported:
            raise ValueError(
                "TRANSLATION_PRETRANSLATE_LANGS must be a subset of "
                f"TRANSLATION_SUPPORTED_LANGS; not supported: {', '.join(unsupported)}"
            )
        if self.TRANSLATION_TIMEOUT_SECONDS <= 0:
            raise ValueError("TRANSLATION_TIMEOUT_SECONDS must be positive")
        return self

    @model_validator(mode="after")
    def _validate_app_links(self) -> "Settings":
        """Refuse an app-link setup that would quietly verify nothing: a
        malformed id or fingerprint makes the OS reject the association with no
        error anywhere, and links just keep opening in the browser."""
        self.ios_app_ids  # noqa: B018 — parse now, fail at boot
        fingerprints = self.android_cert_sha256
        package = self.ANDROID_APP_PACKAGE.strip()
        if package and not _ANDROID_PACKAGE.match(package):
            raise ValueError(f"ANDROID_APP_PACKAGE {package!r} is not an application id")
        # Android verifies the package AND the signing certificate; either one
        # alone is an assetlinks.json that can never match an installed app.
        if bool(package) != bool(fingerprints):
            raise ValueError(
                "ANDROID_APP_PACKAGE and ANDROID_CERT_SHA256 must be set together"
            )
        store_id = self.IOS_APP_STORE_ID.strip()
        if store_id and not store_id.isdigit():
            raise ValueError("IOS_APP_STORE_ID must be the numeric App Store id")
        for name in ("APP_STORE_URL", "PLAY_STORE_URL"):
            url = getattr(self, name).strip()
            if url and not url.startswith("https://"):
                raise ValueError(f"{name} must be an https:// URL")
        open_host = self.app_open_host
        if open_host:
            if not _HOSTNAME.match(open_host):
                raise ValueError(
                    f"APP_OPEN_HOST {open_host!r} must be a bare host name, like open.ntripi.app"
                )
            # The same host would be a same-domain tap, which iOS never hands to an app.
            if open_host == (urlsplit(self.share_base_url).hostname or ""):
                raise ValueError("APP_OPEN_HOST must differ from SHARE_BASE_URL's host")
            if not self.ios_app_ids:
                raise ValueError("APP_OPEN_HOST needs IOS_APP_IDS: it only opens the iOS app")
        return self

    @property
    def app_open_host(self) -> str:
        """APP_OPEN_HOST lowercased, as a Host header compares; empty = unset."""
        return self.APP_OPEN_HOST.strip().lower()

    @property
    def ios_app_ids(self) -> list[str]:
        """IOS_APP_IDS as `TEAMID.bundle.id` strings; empty = no AASA file."""
        ids = [i.strip() for i in self.IOS_APP_IDS.split(",") if i.strip()]
        bad = [i for i in ids if not _IOS_APP_ID.match(i)]
        if bad:
            raise ValueError(
                f"IOS_APP_IDS entries must be TEAMID.bundle.id, got {', '.join(bad)}"
            )
        return ids

    @property
    def android_cert_sha256(self) -> list[str]:
        """ANDROID_CERT_SHA256 normalised to the form assetlinks.json needs:
        uppercase hex pairs joined by colons. Accepts either case, with or
        without the colons, as keytool and the Play Console print it."""
        fingerprints = []
        for raw in self.ANDROID_CERT_SHA256.split(","):
            digits = raw.strip().replace(":", "").upper()
            if not digits:
                continue
            if len(digits) != 64 or any(c not in "0123456789ABCDEF" for c in digits):
                raise ValueError(
                    f"ANDROID_CERT_SHA256 entry {raw.strip()!r} is not a SHA-256 fingerprint"
                )
            fingerprints.append(":".join(digits[i:i + 2] for i in range(0, 64, 2)))
        return fingerprints

    @property
    def translation_providers(self) -> list[str]:
        """TRANSLATION_PROVIDERS as lowercase names, in the order to try them."""
        names = [
            name.strip().lower()
            for name in self.TRANSLATION_PROVIDERS.split(",")
            if name.strip()
        ]
        unknown = [name for name in names if name not in TRANSLATION_PROVIDER_NAMES]
        if unknown:
            raise ValueError(
                f"TRANSLATION_PROVIDERS: unknown provider {', '.join(unknown)}; "
                f"expected names from {', '.join(TRANSLATION_PROVIDER_NAMES)}"
            )
        if len(set(names)) != len(names):
            raise ValueError("TRANSLATION_PROVIDERS lists a provider twice")
        return names

    @property
    def translation_enabled(self) -> bool:
        return bool(self.translation_providers)

    @property
    def google_place_search_enabled(self) -> bool:
        return bool(self.GOOGLE_PLACES_API_KEY.strip())

    @property
    def google_map_embeds_enabled(self) -> bool:
        return bool(self.GOOGLE_MAPS_EMBED_API_KEY.strip())

    @property
    def embed_frame_ancestors(self) -> str:
        """EMBED_FRAME_ANCESTORS as a CSP source list. A bare `self` is quoted
        here: a .env file strips the quotes off 'self', and CSP needs them."""
        sources = self.EMBED_FRAME_ANCESTORS.replace(",", " ").split()
        quoted = ["'self'" if source.strip("'") == "self" else source for source in sources]
        return " ".join(quoted) or "'self'"

    @property
    def translation_supported_langs(self) -> list[str]:
        """TRANSLATION_SUPPORTED_LANGS as lowercase ISO 639-1 codes."""
        codes = [
            code.strip().lower()
            for code in self.TRANSLATION_SUPPORTED_LANGS.split(",")
            if code.strip()
        ]
        unknown = [code for code in codes if code not in TARGET_LANGUAGES]
        if not codes or unknown:
            raise ValueError(
                "TRANSLATION_SUPPORTED_LANGS must list codes from "
                f"constants/translation_languages.py ({', '.join(TARGET_LANGUAGES)})"
                + (f"; unknown: {', '.join(unknown)}" if unknown else "")
            )
        return codes

    @property
    def translation_pretranslate_langs(self) -> list[str]:
        """TRANSLATION_PRETRANSLATE_LANGS as lowercase codes; empty = off."""
        return [
            code.strip().lower()
            for code in self.TRANSLATION_PRETRANSLATE_LANGS.split(",")
            if code.strip()
        ]

    @property
    def translation_detect_langs(self) -> list[str] | None:
        """TRANSLATION_DETECT_LANGS as lowercase ISO 639-1 codes, or None for
        every language the detector knows."""
        raw = self.TRANSLATION_DETECT_LANGS.strip().lower()
        if raw == "all":
            return None
        codes = [code.strip() for code in raw.split(",") if code.strip()]
        if not codes or any(len(code) != 2 or not code.isalpha() for code in codes):
            raise ValueError(
                "TRANSLATION_DETECT_LANGS must be 'all' or comma-separated "
                "two-letter ISO 639-1 codes"
            )
        return codes

    @property
    def report_hide_thresholds(self) -> dict[str, int]:
        """Parsed REPORT_HIDE_THRESHOLDS as {category: distinct_reporters}.
        Comma-separated `name:count` pairs — same env-string convention as
        ALLOWED_ORIGINS, so no JSON-in-env."""
        thresholds: dict[str, int] = {}
        for pair in self.REPORT_HIDE_THRESHOLDS.split(","):
            pair = pair.strip()
            if not pair:
                continue
            name, _, count = pair.partition(":")
            if not _ or not count.strip().isdigit() or int(count) < 1:
                raise ValueError(
                    f"REPORT_HIDE_THRESHOLDS entry {pair!r} must be 'category:positive_int'"
                )
            # A typo ("harrassment:2") used to parse fine and silently disable
            # auto-hide for the real category.
            if name.strip() not in REPORT_REASONS:
                raise ValueError(
                    f"REPORT_HIDE_THRESHOLDS category {name.strip()!r} is not one of "
                    f"{', '.join(REPORT_REASONS)}"
                )
            thresholds[name.strip()] = int(count)
        return thresholds

    @property
    def google_client_ids(self) -> set[str]:
        """Accepted Google OAuth audiences — a verified ID token's `aud` must be
        one of these. We accept any of our own client ids defensively."""
        return {
            cid.strip()
            for cid in (
                self.GOOGLE_WEB_CLIENT_ID,
                self.GOOGLE_IOS_CLIENT_ID,
                self.GOOGLE_ANDROID_CLIENT_ID,
            )
            if cid.strip()
        }


@lru_cache
def get_settings() -> Settings:
    """
    Return the cached Settings singleton.

    Using lru_cache means this function is only ever executed once.
    Every subsequent call returns the same Settings object from the cache.
    This is important for performance and consistency across the app.
    """
    return Settings()
