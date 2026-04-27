#!/usr/bin/env bash
#
# Wrapper around `flutter` that always loads repo-root `.env` via
# `--dart-define-from-file=.env`. Use for local CLI builds and CI:
#
#   scripts/flutter-build.sh run
#   scripts/flutter-build.sh build apk --release
#   scripts/flutter-build.sh build ios --release --no-codesign
#
# Why this exists:
#   `String.fromEnvironment(...)` in lib/env_config.dart reads from
#   --dart-define flags at compile time. Without the flag, values like
#   APPLE_REDIRECT_URL / APPLE_CLIENT_ID / GOOGLE_CLIENT_ID resolve to
#   empty strings and features that depend on them silently fail.
#
#   IDE run configurations (.idea/runConfigurations/main_dart.xml and
#   .vscode/launch.json) already have the flag wired. This script is the
#   equivalent for command-line builds.

set -euo pipefail

REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
ENV_FILE="${REPO_ROOT}/.env"

if [[ ! -f "$ENV_FILE" ]]; then
  echo "warning: $ENV_FILE not found — Dart env values will be empty" >&2
fi

exec flutter "$@" --dart-define-from-file=.env
