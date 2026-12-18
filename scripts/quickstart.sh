#!/usr/bin/env bash
set -euo pipefail

SKILL_ID="125"
SKILL_SLUG="tst-release-qa-smoke-signoff"
REPO_URL="https://github.com/vbc-official/tst-release-qa-smoke-signoff.git"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

show_help() {
  cat <<EOF
Usage: bash scripts/quickstart.sh [--info | --inputs | --checklist | --template FILE | --validate FILE | --install DIR]
Skill: [${SKILL_ID}] ${SKILL_SLUG}
EOF
}

show_info() {
  printf 'Skill ID: %s\n' "${SKILL_ID}"
  printf 'Slug:     %s\n' "${SKILL_SLUG}"
  printf 'Repo:     %s\n' "${REPO_URL}"
}

show_inputs() {
  printf 'Required inputs for %s:\n' "${SKILL_SLUG}"
  printf '  - %s: %s\n' "Release Candidate" "Git tag/SHA, container image digest, and changelog/PR list."
  printf '  - %s: %s\n' "Target Environment" "Staging/canary URL and production deployment method (rolling, blue/green, canary)."
  printf '  - %s: %s\n' "Migration & Config Diff" "Pending DB migrations, env vars, secrets, and feature flags."
  printf '  - %s: %s\n' "Smoke Suite" "Critical health checks and end-to-end smoke journeys (login, core CRUD, checkout/API)."
}

show_checklist() {
  printf 'Verification checklist for %s:\n' "${SKILL_SLUG}"
  printf '%s\n' "1. [ ] Verified release SHA, env/secret check, and migration safety check."
  printf '%s\n' "2. [ ] Green CI and passing staging/canary smoke test evidence."
  printf '%s\n' "3. [ ] Confirmed rollback plan and active observability dashboards."
  printf '%s\n' "4. [ ] Written Go / No-Go signoff summary."
}

MODE="${1:---info}"
case "${MODE}" in
  --help|-h) show_help ;;
  --info) show_info ;;
  --inputs) show_inputs ;;
  --checklist) show_checklist ;;
  --template)
    OUT_FILE="${2:-input-template.json}"
    if command -v python >/dev/null 2>&1; then python "${SCRIPT_DIR}/run_skill.py" --template "${OUT_FILE}"; else node "${SCRIPT_DIR}/validate_skill.js" --template "${OUT_FILE}"; fi
    ;;
  --validate)
    IN_FILE="${2:?Missing input JSON file path}"
    if command -v python >/dev/null 2>&1; then python "${SCRIPT_DIR}/run_skill.py" --validate "${IN_FILE}"; else node "${SCRIPT_DIR}/validate_skill.js" --validate "${IN_FILE}"; fi
    ;;
  --install)
    TARGET_DIR="${2:-.agents/skills/${SKILL_SLUG}}"
    git clone "${REPO_URL}" "${TARGET_DIR}"
    ;;
  *)
    show_help
    exit 1
    ;;
esac
