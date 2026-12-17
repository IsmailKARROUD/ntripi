"""
constants/privacy.py — Privacy Policy served via GET /privacy and included in
the GET /auth/tos payload.

Placeholder text — to be reviewed and finalized before public launch.
Keeping this in the backend means updating it requires only a backend
deploy, not an app-store submission.

Plain text since 2.0, not HTML: the policy has to be readable inside the app
at the point of acceptance and inside the re-acceptance gate, and the in-app
sheet renders a bare Text widget. Section 5 is the list of every third party
that receives user data — keep it in step with the code, since an undisclosed
processor is a GDPR breach and a store-privacy-label mismatch.

The bodies live in app/constants/legal/<lang>.py; English is authoritative.
"""

from app.constants import legal

PRIVACY_VERSION = "2.10"
PRIVACY_DATE = "2026-12-15"

# The longest §10 lets moderation records outlive what they concern ("at the
# latest five years"). MODERATION_RECORD_RETENTION_YEARS may be lower, never
# higher; raising this means a new policy version, in all six languages, and
# test_moderation_record_retention.py names the words each language must use.
MODERATION_RECORDS_MAX_YEARS = 5


def get_privacy(lang: str = "en") -> str:
    return legal.document(lang, "PRIVACY")
