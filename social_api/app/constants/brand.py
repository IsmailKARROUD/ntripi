"""The brand green, for everything the server draws.

The source is the app's: `NtripiBrand.forest` in social_flutter's
lib/core/ui/app_theme.dart. The server cannot read Dart, so it keeps this one
copy. Every template reads it as the Jinja global `brand_forest`, and the email
builder imports it. test/test_brand_green.py fails when it differs from the
app's value, and when a template or a module types the green instead of reading
it here.
"""

FOREST = "#1F6E3A"
