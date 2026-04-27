#!/bin/bash
#
# Parses the repo-root `.env` and emits `ios/Flutter/GeneratedEnv.xcconfig`
# so that Xcode's Info.plist build-variable substitution can resolve
# variables like $(GOOGLE_CLIENT_ID) / $(GOOGLE_REVERSED_CLIENT_ID) /
# $(FACEBOOK_APP_ID) etc. Without this, those substitutions yield empty
# strings and features that depend on them (Google Sign-In URL scheme,
# Facebook App ID, Maps API key, etc.) silently fail on iOS.
#
# Invoked by the Runner target as a "Run Script" build phase. Runs on
# EVERY build so `.env` is always the single source of truth — update
# `.env` and rebuild, no other steps.
#
# Safety:
#   - Skips blank / comment lines.
#   - Rejects malformed KEY names (only UPPER_SNAKE_CASE accepted).
#   - Escapes `//` in values so xcconfig doesn't treat them as line comments
#     (e.g. URLs like "https://api.example.com/" stay intact).
#   - Writes atomically via a temp file so a partial write can never
#     poison the build.

set -e

# PROJECT_DIR is the directory containing Runner.xcodeproj — always `ios/`
# for Flutter projects. SRCROOT varies by target (ios/Runner for the Runner
# target), which made path resolution brittle. PROJECT_DIR is stable.
ENV_FILE="${PROJECT_DIR}/../.env"
OUT="${PROJECT_DIR}/Flutter/GeneratedEnv.xcconfig"

if [[ ! -f "$ENV_FILE" ]]; then
  echo "warning: .env not found at $ENV_FILE — Info.plist build vars will be empty"
  : > "$OUT"
  exit 0
fi

TMP="$(mktemp)"
{
  echo "// Auto-generated from .env — do NOT edit by hand."
  echo "// Regenerated on every build by ios/scripts/generate-env-xcconfig.sh."
} > "$TMP"

count=0
while IFS= read -r line || [[ -n "$line" ]]; do
  # Strip CR (Windows line endings) and trim outer whitespace
  line="${line%$'\r'}"
  line="${line#"${line%%[![:space:]]*}"}"
  line="${line%"${line##*[![:space:]]}"}"
  # Skip blank / comment lines
  [[ -z "$line" ]] && continue
  [[ "${line:0:1}" == "#" ]] && continue
  # KEY=VALUE split (only on the FIRST `=`)
  key="${line%%=*}"
  value="${line#*=}"
  # Trim key whitespace
  key="${key#"${key%%[![:space:]]*}"}"
  key="${key%"${key##*[![:space:]]}"}"
  # Validate key shape — only uppercase letters / digits / underscores
  if ! [[ "$key" =~ ^[A-Z_][A-Z0-9_]*$ ]]; then
    echo "warning: skipping invalid key in .env: $key"
    continue
  fi
  # Escape `//` — xcconfig treats it as start-of-line-comment even mid-value.
  # Replace with `/$()/` — xcconfig evaluates `$()` as empty, so the round-
  # tripped value is still `//`, but the xcconfig parser no longer sees the
  # comment token. Using sed avoids bash parameter-expansion backslash noise.
  value=$(printf '%s' "$value" | sed 's|//|/$()/|g')
  echo "$key = $value" >> "$TMP"
  count=$((count + 1))
done < "$ENV_FILE"

mv "$TMP" "$OUT"
echo "Wrote $count env variables to $OUT"
