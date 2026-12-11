#!/bin/bash
# Run on a connected iOS device/simulator.
#   scripts/ios.sh         against staging
#   scripts/ios.sh prod    against production, with real users' data
#
# GOOGLE_SERVER_CLIENT_ID is passed for parity with android.sh but is IGNORED on
# iOS: google_sign_in_ios discards initialize()'s serverClientId unless it also
# gets a clientId, which we do not pass. The iOS ids live in ios/Runner/
# Info.plist (GIDClientID / GIDServerClientID / the reversed URL scheme).
#
# For a backend on this Mac, pass its address to `flutter run` yourself:
#   • Simulator        http://localhost:8000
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
