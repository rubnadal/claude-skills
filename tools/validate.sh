#!/usr/bin/env bash
# Porta de publicació d'un plugin. Ús: tools/validate.sh <plugin> [--structure-only]
# Variables: EVAL_RUNS (defecte 2), EVAL_MAX_COST (defecte 25), EVAL_JUDGE (model jutge, defecte sonnet), EVAL_JOBS (avaluacions simultànies, defecte 4)
set -uo pipefail
PLUGIN="${1:?usage: tools/validate.sh <plugin> [--structure-only]}"
MODE="${2:-full}"
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
P="$ROOT/plugins/$PLUGIN"
VERSION="$(node -p "require('$P/.claude-plugin/plugin.json').version")"
TMP="$(mktemp -d)"
fail=0

echo "== 1/3 Structure ($PLUGIN $VERSION)"
claude plugin validate "$ROOT" || fail=1
claude plugin validate "$P" || fail=1
for s in "$P"/skills/*/; do node "$ROOT/tools/check-skill.mjs" "$s" || fail=1; done
node "$ROOT/tools/check-skill.mjs" --private-only "$ROOT/docs/sources" "$ROOT/docs/validation" "$ROOT/docs/CONTRIBUTING.md" "$ROOT/CLAUDE.md" "$ROOT/README.md" "$ROOT/README.ca.md" "$P/evals" || fail=1
# Anàlisi estàtica de skillspector (sense LLM, gratuïta): detecta el text que no sap llegir sencer
if command -v skillspector >/dev/null; then
  for s in "$P"/skills/*/; do
    name="$(basename "$s")"
    bl="$ROOT/tools/skillspector-baseline/$PLUGIN/$name.json"
    args=(); [ -f "$bl" ] && args=(--baseline "$bl")
    skillspector scan "$s" --no-llm --format json --output "$TMP/static-$name.json" ${args[@]+"${args[@]}"} > "$TMP/static-$name.log" 2>&1
    node -e '
      const r = JSON.parse(require("fs").readFileSync(process.argv[1], "utf8"));
      const rec = r.risk_assessment?.recommendation, a = r.analysis_completeness || {};
      const bad = (a.ledger_exceptions || []).filter((e) => e.reason_code !== "reference_missing");
      console.log(`skillspector static: ${rec}, coverage ${a.coverage_percent}%`);
      bad.forEach((e) => console.log(`  ${e.reason_code} ${e.path}`));
      process.exit(rec === "SAFE" && a.is_complete === true ? 0 : 1);
    ' "$TMP/static-$name.json" || { echo "skillspector static check FAILED, see $TMP/static-$name.log"; fail=1; }
  done
else echo "skillspector not installed: static check skipped"; fi
if [ "$fail" -ne 0 ]; then echo "Structure FAILED"; exit 1; fi
if [ "$MODE" = "--structure-only" ]; then echo "Structure OK"; exit 0; fi

echo "== 2/3 skillspector"
for s in "$P"/skills/*/; do
  name="$(basename "$s")"
  bl="$ROOT/tools/skillspector-baseline/$PLUGIN/$name.json"
  args=(); [ -f "$bl" ] && args=(--baseline "$bl")
  gate_bl=(); [ -f "$bl" ] && gate_bl=("$bl")
  SKILLSPECTOR_PROVIDER=claude_cli skillspector scan "$s" --format json --output "$TMP/ss-$name.json" ${args[@]+"${args[@]}"} > "$TMP/ss-$name.log" 2>&1
  if [ ! -f "$TMP/ss-$name.json" ]; then echo "skillspector crashed, see $TMP/ss-$name.log"; fail=1; continue; fi
  node "$ROOT/tools/skillspector-gate.mjs" "$TMP/ss-$name.json" ${gate_bl[@]+"${gate_bl[@]}"} > "$TMP/ss-$name.md" || fail=1
  cat "$TMP/ss-$name.md"
done

# Si skillspector falla, la porta ja no pot passar: no es paguen les avaluacions
if [ "$fail" -ne 0 ]; then echo "VALIDATION FAILED before the evals (not run) — details in $TMP"; exit 1; fi

echo "== 3/3 evals"
claude plugin eval "$P" --trust-plugin --no-publish --judge-model "${EVAL_JUDGE:-sonnet}" --runs "${EVAL_RUNS:-2}" --concurrency "${EVAL_JOBS:-4}" --threshold 0 \
  --max-cost-usd "${EVAL_MAX_COST:-25}" --json "$TMP/evals.json" > "$TMP/evals.log" 2>&1
node "$ROOT/tools/eval-gate.mjs" "$TMP/evals.json" > "$TMP/evals.md" || fail=1
cat "$TMP/evals.md"

if [ "$fail" -ne 0 ]; then echo "VALIDATION FAILED — details in $TMP"; exit 1; fi
OUT="$ROOT/docs/validation/$PLUGIN-$VERSION.md"
mkdir -p "$(dirname "$OUT")"
{
  echo "# Validation report — $PLUGIN $VERSION"
  echo
  echo "Date: $(date +%Y-%m-%d) · Claude Code $(claude --version | head -1) · skillspector $(skillspector --version | tail -1)"
  echo
  echo "## 1. Structure"
  echo
  echo "- \`claude plugin validate\` (marketplace and plugin), \`tools/check-skill.mjs\`: PASS"
  echo
  echo "## 2. skillspector (LLM analyzers via claude_cli)"
  for f in "$TMP"/ss-*.md; do echo; echo "### $(basename "$f" .md | sed 's/^ss-//')"; echo; cat "$f"; done
  echo
  echo "## 3. Evals (\`claude plugin eval\`, ${EVAL_RUNS:-2} runs per case, with/without plugin)"
  echo
  cat "$TMP/evals.md"
} > "$OUT"
echo "VALIDATION PASSED — report: $OUT"
