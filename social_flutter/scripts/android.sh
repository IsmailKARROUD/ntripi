#!/bin/bash
# Run on a connected Android device/emulator with the Google sign-in client id.
#   scripts/android.sh         against staging
#   scripts/android.sh prod    against production, with real users' data
#
# GOOGLE_SERVER_CLIENT_ID is the WEB OAuth client id (Android's ID token uses it
# as `aud`). It is NOT a secret — the backend reads its own copy from .env/Railway.
#
# For a backend on this Mac, pass its address to `flutter run` yourself:
#   • Android emulator http://10.0.2.2:8000   (10.0.2.2 = host's localhost)
#   • Physical device  http://<your-LAN-IP>:8000
case "${1:-staging}" in
  staging) SITE=https://staging.ntripi.app ;;
  prod)    SITE=https://ntripi.app ;;
  *)       echo "Usage: $0 [staging|prod]" >&2; exit 1 ;;
esac
echo "Running against $SITE"

flutter run \
  --dart-define=API_BASE_URL="$SITE" \
  --dart-define=SHARE_BASE_URL="$SITE" \
  --dart-define=GOOGLE_SERVER_CLIENT_ID=29126714665-9pgodn1nt1ikf6goo71a6b7634sknna4.apps.googleusercontent.com
