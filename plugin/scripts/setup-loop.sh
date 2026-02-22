#!/bin/bash
set -euo pipefail

# =============================================================================
# setup-loop.sh — Shared setup script for all Simpsons Development loops
#
# Creates .claude/simpsons-loop.local.md state file for a given character,
# reads phase manifest, and displays activation message.
#
# Called by: bart-loop, lisa-loop, homer-loop, marge-loop, ralph-loop commands
# =============================================================================

# --- Resolve plugin root ---
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PLUGIN_ROOT="${CLAUDE_PLUGIN_ROOT:-$(dirname "$SCRIPT_DIR")}"

# --- Constants ---
STATE_FILE=".claude/simpsons-loop.local.md"
RALPH_STATE_FILE=".claude/ralph-loop.local.md"
VALID_CHARACTERS="bart lisa homer marge ralph"

# --- Defaults ---
CHARACTER=""
MAX_ITERATIONS=0
COMPLETION_PROMISE=""
START_PHASE=1
PROMPT_PARTS=()

# --- Help ---
show_help() {
  cat << 'HELP_EOF'
Simpsons Development Loop — Setup Script

USAGE:
  setup-loop.sh --character NAME [OPTIONS] PROMPT...

REQUIRED:
  --character NAME        Character to activate. One of:
                            bart   — Adversarial Red Team (6 phases)
                            lisa   — Specification-First Development (6 phases)
                            homer  — Incident Response & Resilience (6 phases)
                            marge  — Quality Governance & Maintenance (6 phases)
                            ralph  — Iterative Development (1 phase)

OPTIONS:
  --max-iterations N      Maximum total iterations across all phases (default: 0 = unlimited)
  --completion-promise T  Final exit promise text (overrides auto-exit after last phase)
  --start-phase N         Start from phase N instead of 1 (default: 1)
  -h, --help              Show this help message

PROMPT:
  All remaining positional arguments are joined into the prompt/target text.
  The prompt describes what the character should work on.

EXAMPLES:
  # Bart: Red-team the auth API
  setup-loop.sh --character bart Pen test the authentication API

  # Lisa: Spec-first development with iteration limit
  setup-loop.sh --character lisa --max-iterations 30 Design a rate limiter

  # Homer: Incident response starting from phase 3
  setup-loop.sh --character homer --start-phase 3 Test the payment service

  # Marge: Code review with custom completion promise
  setup-loop.sh --character marge --completion-promise "REVIEW APPROVED" Review PR 42

  # Ralph: Simple iterative loop (same as original ralph-loop)
  setup-loop.sh --character ralph --completion-promise "DONE" Build the CLI tool

HELP_EOF
}

# --- Parse arguments ---
while [[ $# -gt 0 ]]; do
  case $1 in
    -h|--help)
      show_help
      exit 0
      ;;
    --character)
      if [[ -z "${2:-}" ]]; then
        echo "Error: --character requires a value" >&2
        exit 1
      fi
      CHARACTER="$2"
      shift 2
      ;;
    --max-iterations)
      if [[ -z "${2:-}" ]]; then
        echo "Error: --max-iterations requires a value" >&2
        exit 1
      fi
      if ! [[ "$2" =~ ^[0-9]+$ ]]; then
        echo "Error: --max-iterations must be a non-negative integer, got: $2" >&2
        exit 1
      fi
      MAX_ITERATIONS="$2"
      shift 2
      ;;
    --completion-promise)
      if [[ -z "${2:-}" ]]; then
        echo "Error: --completion-promise requires a value" >&2
        exit 1
      fi
      COMPLETION_PROMISE="$2"
      shift 2
      ;;
    --start-phase)
      if [[ -z "${2:-}" ]]; then
        echo "Error: --start-phase requires a value" >&2
        exit 1
      fi
      if ! [[ "$2" =~ ^[1-9][0-9]*$ ]]; then
        echo "Error: --start-phase must be a positive integer, got: $2" >&2
        exit 1
      fi
      START_PHASE="$2"
      shift 2
      ;;
    -*)
      echo "Error: Unknown option: $1" >&2
      echo "Run with --help for usage information." >&2
      exit 1
      ;;
    *)
      PROMPT_PARTS+=("$1")
      shift
      ;;
  esac
done

# --- Validate character ---
if [[ -z "$CHARACTER" ]]; then
  echo "Error: --character is required." >&2
  echo "Valid characters: $VALID_CHARACTERS" >&2
  echo "Run with --help for usage information." >&2
  exit 1
fi

CHARACTER_VALID=false
for valid in $VALID_CHARACTERS; do
  if [[ "$CHARACTER" == "$valid" ]]; then
    CHARACTER_VALID=true
    break
  fi
done

if [[ "$CHARACTER_VALID" == "false" ]]; then
  echo "Error: Invalid character: $CHARACTER" >&2
  echo "Valid characters: $VALID_CHARACTERS" >&2
  exit 1
fi

# --- Validate prompt ---
PROMPT="${PROMPT_PARTS[*]:-}"
if [[ -z "$PROMPT" ]]; then
  echo "Error: No prompt provided. Describe what the character should work on." >&2
  echo "Run with --help for usage information." >&2
  exit 1
fi

# --- Check for existing Simpsons loop ---
if [[ -f "$STATE_FILE" ]]; then
  EXISTING_ACTIVE=$(sed -n 's/^active: *//p' "$STATE_FILE" | head -1)
  if [[ "$EXISTING_ACTIVE" == "true" ]]; then
    EXISTING_CHAR=$(sed -n 's/^character: *//p' "$STATE_FILE" | head -1)
    EXISTING_PHASE=$(sed -n 's/^phase: *//p' "$STATE_FILE" | head -1)
    EXISTING_PHASE_NAME=$(sed -n 's/^phase_name: *"\(.*\)"/\1/p' "$STATE_FILE" | head -1)
    EXISTING_ITERATION=$(sed -n 's/^iteration: *//p' "$STATE_FILE" | head -1)

    echo "" >&2
    echo "A Simpsons loop is already active!" >&2
    echo "   Character: $EXISTING_CHAR (Phase $EXISTING_PHASE: $EXISTING_PHASE_NAME)" >&2
    echo "   Iteration: $EXISTING_ITERATION" >&2
    echo "" >&2
    echo "   Run /cancel-simpsons to stop the current loop first." >&2
    exit 1
  fi
fi

# --- Warn about ralph-loop conflict ---
if [[ -f "$RALPH_STATE_FILE" ]]; then
  RALPH_ACTIVE=$(sed -n 's/^active: *//p' "$RALPH_STATE_FILE" | head -1)
  if [[ "$RALPH_ACTIVE" == "true" ]]; then
    echo "" >&2
    echo "Warning: A standalone ralph-loop is also active (.claude/ralph-loop.local.md)." >&2
    echo "   Running both plugins simultaneously may cause conflicts." >&2
    echo "   Consider cancelling the ralph-loop first." >&2
    echo "" >&2
  fi
fi

# --- Read phase manifest ---
MANIFEST_FILE="$PLUGIN_ROOT/phases/${CHARACTER}.json"
if [[ ! -f "$MANIFEST_FILE" ]]; then
  echo "Error: Phase manifest not found: $MANIFEST_FILE" >&2
  exit 1
fi

# Validate jq is available
if ! command -v jq &> /dev/null; then
  echo "Error: jq is required but not installed." >&2
  exit 1
fi

TOTAL_PHASES=$(jq '.phases | length' "$MANIFEST_FILE")
DISPLAY_NAME=$(jq -r '.displayName' "$MANIFEST_FILE")
DISCIPLINE=$(jq -r '.discipline' "$MANIFEST_FILE")
EMOJI=$(jq -r '.emoji' "$MANIFEST_FILE")
TAGLINE=$(jq -r '.tagline' "$MANIFEST_FILE")

# --- Validate start phase ---
if [[ "$START_PHASE" -gt "$TOTAL_PHASES" ]]; then
  echo "Error: --start-phase $START_PHASE exceeds total phases ($TOTAL_PHASES) for $CHARACTER." >&2
  exit 1
fi

# --- Read initial phase info ---
PHASE_INDEX=$((START_PHASE - 1))
PHASE_NAME=$(jq -r ".phases[$PHASE_INDEX].name" "$MANIFEST_FILE")
PHASE_SUBTITLE=$(jq -r ".phases[$PHASE_INDEX].subtitle" "$MANIFEST_FILE")
PHASE_PROMISE=$(jq -r ".phases[$PHASE_INDEX].promise // empty" "$MANIFEST_FILE")
PHASE_PROMPT=$(jq -r ".phases[$PHASE_INDEX].prompt" "$MANIFEST_FILE")

# --- Substitute {USER_PROMPT} in the phase prompt ---
INITIAL_PROMPT="${PHASE_PROMPT//\{USER_PROMPT\}/$PROMPT}"

# --- YAML-safe quoting ---
# Quote strings that might contain special YAML characters
yaml_quote() {
  local val="$1"
  if [[ "$val" == "null" ]] || [[ -z "$val" ]]; then
    echo "null"
  elif [[ "$val" =~ [:\{\}\[\],\&\*\#\?\|\-\<\>\=\!\%\@\`\"] || "$val" =~ ^[[:space:]] || "$val" =~ [[:space:]]$ ]]; then
    # Escape internal double quotes, then wrap in double quotes
    val="${val//\\/\\\\}"
    val="${val//\"/\\\"}"
    echo "\"$val\""
  else
    echo "\"$val\""
  fi
}

PHASE_NAME_YAML=$(yaml_quote "$PHASE_NAME")
COMPLETION_PROMISE_YAML=$(yaml_quote "$COMPLETION_PROMISE")

# Handle null completion promise
if [[ -z "$COMPLETION_PROMISE" ]]; then
  COMPLETION_PROMISE_YAML="null"
fi

# --- Create state file ---
mkdir -p .claude

cat > "$STATE_FILE" <<EOF
---
active: true
character: $CHARACTER
phase: $START_PHASE
phase_name: $PHASE_NAME_YAML
total_phases: $TOTAL_PHASES
iteration: 1
phase_iteration: 1
max_iterations: $MAX_ITERATIONS
completion_promise: $COMPLETION_PROMISE_YAML
started_at: "$(date -u +%Y-%m-%dT%H:%M:%SZ)"
---

$PROMPT
EOF

# --- Display activation message ---
echo ""
echo "============================================================"
echo "$EMOJI  $DISPLAY_NAME Protocol — $DISCIPLINE"
echo "============================================================"
echo ""
echo "\"$TAGLINE\""
echo ""
echo "Phase $START_PHASE/$TOTAL_PHASES: $PHASE_NAME — $PHASE_SUBTITLE"
echo ""

if [[ -n "$PHASE_PROMISE" ]] && [[ "$PHASE_PROMISE" != "null" ]]; then
  echo "Phase promise: <promise>$PHASE_PROMISE</promise>"
  echo ""
fi

if [[ -n "$COMPLETION_PROMISE" ]]; then
  echo "------------------------------------------------------------"
  echo "Completion promise: <promise>$COMPLETION_PROMISE</promise>"
  echo "The loop will not exit until this promise is detected"
  echo "after the final phase completes."
  echo "------------------------------------------------------------"
  echo ""
fi

if [[ "$MAX_ITERATIONS" -gt 0 ]]; then
  echo "Max iterations: $MAX_ITERATIONS"
  echo ""
fi

echo "Target:"
echo "$PROMPT"
echo ""
echo "============================================================"
echo ""

# --- Output the initial prompt for Claude ---
echo "$INITIAL_PROMPT"
