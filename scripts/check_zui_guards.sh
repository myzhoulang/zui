#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

failures=0

check_absent() {
  local label="$1"
  local pattern="$2"
  shift 2

  local matches
  if matches="$(grep -rnE "$pattern" "$@" 2>/dev/null || true)" && [[ -n "$matches" ]]; then
    echo "FAIL: $label"
    echo "$matches"
    failures=$((failures + 1))
  else
    echo "PASS: $label"
  fi
}

check_absent \
  "No hardcoded Color(0x...) in components, internal helpers, features, or component tokens" \
  'Color\(0x' \
  packages/zui/lib/src/components \
  packages/zui/lib/src/internal \
  packages/zui/lib/src/features \
  packages/zui/lib/src/core/theme/z_component_tokens.dart \
  packages/zui/lib/src/core/theme/component_tokens

check_absent \
  "No raw TextStyle(...) in components, internal helpers, or features" \
  'TextStyle\(' \
  packages/zui/lib/src/components \
  packages/zui/lib/src/internal \
  packages/zui/lib/src/features

check_absent \
  "No brand names in packages/zui" \
  '曹操|吉利|CaoCao|Geely|caocao|geely' \
  packages/zui

check_absent \
  "No machine-local user paths in pubspec.yaml" \
  '(/Users/|C:\\Users\\)' \
  pubspec.yaml

tracked_sign_files="$(git ls-files | grep -E '(ohos/\.sign/|sign-config\.json5$)' || true)"
if [[ -n "$tracked_sign_files" ]]; then
  echo "FAIL: No tracked HarmonyOS signing config files"
  echo "$tracked_sign_files"
  failures=$((failures + 1))
else
  echo "PASS: No tracked HarmonyOS signing config files"
fi

tracked_secret_matches="$(git grep -nEo "(^|[^[:alnum:]_])['\"]?(keyPassword|storePassword)['\"]?[[:space:]]*:" -- apps packages 2>/dev/null || true)"
if [[ -n "$tracked_secret_matches" ]]; then
  echo "FAIL: No keystore passwords tracked in apps or packages"
  echo "$tracked_secret_matches"
  failures=$((failures + 1))
else
  echo "PASS: No keystore passwords tracked in apps or packages"
fi

if (( failures > 0 )); then
  echo ""
  echo "ZUI guard checks failed: $failures error(s)."
  exit 1
fi

echo ""
echo "All ZUI guard checks passed."
