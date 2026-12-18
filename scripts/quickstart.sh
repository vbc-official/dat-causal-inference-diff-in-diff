#!/usr/bin/env bash
set -euo pipefail

SKILL_ID="215"
SKILL_SLUG="dat-causal-inference-diff-in-diff"
REPO_URL="https://github.com/vbc-official/dat-causal-inference-diff-in-diff.git"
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
  printf '  - %s: %s\n' "Panel Dataset" "Unit-period observations (e.g., city-week) covering both pre and post periods."
  printf '  - %s: %s\n' "Treatment Assignment" "Indicator of which units received the intervention and exact launch date."
  printf '  - %s: %s\n' "Outcome Metric" "Target KPI (sales, signups, retention) measured consistently across treated and control units."
  printf '  - %s: %s\n' "Covariates" "Time-varying controls or unit attributes for matching."
}

show_checklist() {
  printf 'Verification checklist for %s:\n' "${SKILL_SLUG}"
  printf '%s\n' "1. [ ] Pre-treatment parallel trends chart and event-study lead test results."
  printf '%s\n' "2. [ ] DiD regression table with ATT estimate, clustered standard errors, 95% CI, and p-value."
  printf '%s\n' "3. [ ] Placebo test result confirming zero spurious effect in pre-period."
  printf '%s\n' "4. [ ] Clear causal interpretation and validity caveats."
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
