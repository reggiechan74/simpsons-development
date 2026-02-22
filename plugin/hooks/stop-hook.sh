#!/bin/bash
# =============================================================================
# Simpsons Development Plugin — Phase-Aware Stop Hook
# =============================================================================
# Intercepts every Claude Code exit. Reads the simpsons-loop state file,
# checks for phase and completion promises, and either advances the phase,
# continues the current phase, or allows normal exit.
#
# Characters: Bart (adversarial), Lisa (specification), Homer (incident),
#             Marge (governance), Ralph (iterative)
# =============================================================================
set -euo pipefail

# ---------------------------------------------------------------------------
# 1. Read hook input from stdin
# ---------------------------------------------------------------------------
HOOK_INPUT=$(cat)

# ---------------------------------------------------------------------------
# 2. Resolve plugin root
# ---------------------------------------------------------------------------
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PLUGIN_ROOT="${CLAUDE_PLUGIN_ROOT:-$(dirname "$SCRIPT_DIR")}"

# ---------------------------------------------------------------------------
# 3. Check for state file — if missing, allow normal exit
# ---------------------------------------------------------------------------
STATE_FILE=".claude/simpsons-loop.local.md"
if [[ ! -f "$STATE_FILE" ]]; then
  exit 0
fi

# ---------------------------------------------------------------------------
# 4. Parse YAML frontmatter from state file
# ---------------------------------------------------------------------------
FRONTMATTER=$(sed -n '/^---$/,/^---$/{ /^---$/d; p; }' "$STATE_FILE")

CHARACTER=$(echo "$FRONTMATTER" | grep '^character:' | sed 's/character: *//')
PHASE=$(echo "$FRONTMATTER" | grep '^phase:' | sed 's/phase: *//')
PHASE_NAME=$(echo "$FRONTMATTER" | grep '^phase_name:' | sed 's/phase_name: *//' | sed 's/^"\(.*\)"$/\1/')
ITERATION=$(echo "$FRONTMATTER" | grep '^iteration:' | sed 's/iteration: *//')
PHASE_ITERATION=$(echo "$FRONTMATTER" | grep '^phase_iteration:' | sed 's/phase_iteration: *//')
MAX_ITERATIONS=$(echo "$FRONTMATTER" | grep '^max_iterations:' | sed 's/max_iterations: *//')
COMPLETION_PROMISE=$(echo "$FRONTMATTER" | grep '^completion_promise:' | sed 's/completion_promise: *//' | sed 's/^"\(.*\)"$/\1/')
TOTAL_PHASES=$(echo "$FRONTMATTER" | grep '^total_phases:' | sed 's/total_phases: *//')

# ---------------------------------------------------------------------------
# 5. Validate numeric fields — if corrupted, warn and clean up
# ---------------------------------------------------------------------------
if [[ ! "$ITERATION" =~ ^[0-9]+$ ]]; then
  echo "WARNING: State file corrupted (iteration='$ITERATION')" >&2
  rm "$STATE_FILE"
  exit 0
fi

if [[ ! "$PHASE" =~ ^[0-9]+$ ]]; then
  echo "WARNING: State file corrupted (phase='$PHASE')" >&2
  rm "$STATE_FILE"
  exit 0
fi

if [[ ! "$PHASE_ITERATION" =~ ^[0-9]+$ ]]; then
  echo "WARNING: State file corrupted (phase_iteration='$PHASE_ITERATION')" >&2
  rm "$STATE_FILE"
  exit 0
fi

if [[ ! "$MAX_ITERATIONS" =~ ^[0-9]+$ ]]; then
  echo "WARNING: State file corrupted (max_iterations='$MAX_ITERATIONS')" >&2
  rm "$STATE_FILE"
  exit 0
fi

if [[ ! "$TOTAL_PHASES" =~ ^[0-9]+$ ]]; then
  echo "WARNING: State file corrupted (total_phases='$TOTAL_PHASES')" >&2
  rm "$STATE_FILE"
  exit 0
fi

# ---------------------------------------------------------------------------
# 6. Check max iterations reached
# ---------------------------------------------------------------------------
if [[ $MAX_ITERATIONS -gt 0 ]] && [[ $ITERATION -ge $MAX_ITERATIONS ]]; then
  echo "Max iterations ($MAX_ITERATIONS) reached. Cleaning up." >&2
  rm "$STATE_FILE"
  exit 0
fi

# ---------------------------------------------------------------------------
# 7. Read transcript from hook input
# ---------------------------------------------------------------------------
TRANSCRIPT_PATH=$(echo "$HOOK_INPUT" | jq -r '.transcript_path')
if [[ -z "$TRANSCRIPT_PATH" ]] || [[ "$TRANSCRIPT_PATH" == "null" ]] || [[ ! -f "$TRANSCRIPT_PATH" ]]; then
  echo "WARNING: Transcript not found at '$TRANSCRIPT_PATH'" >&2
  rm "$STATE_FILE"
  exit 0
fi

# Extract last assistant message text (JSONL format)
LAST_LINE=$(grep '"role":"assistant"' "$TRANSCRIPT_PATH" | tail -1)
if [[ -z "$LAST_LINE" ]]; then
  echo "WARNING: No assistant message found in transcript" >&2
  rm "$STATE_FILE"
  exit 0
fi

LAST_OUTPUT=$(echo "$LAST_LINE" | jq -r '.message.content | map(select(.type == "text")) | map(.text) | join("\n")' 2>/dev/null || echo "")

# ---------------------------------------------------------------------------
# 8. Read phase manifest for this character
# ---------------------------------------------------------------------------
MANIFEST_FILE="${PLUGIN_ROOT}/phases/${CHARACTER}.json"
if [[ ! -f "$MANIFEST_FILE" ]]; then
  echo "WARNING: Phase manifest not found at '$MANIFEST_FILE'" >&2
  rm "$STATE_FILE"
  exit 0
fi

# Get character emoji from manifest
EMOJI=$(jq -r '.emoji' "$MANIFEST_FILE")

# Get current phase definition (phases array is 0-indexed, phase is 1-indexed)
PHASE_INDEX=$((PHASE - 1))
CURRENT_PHASE_DEF=$(jq -r ".phases[$PHASE_INDEX]" "$MANIFEST_FILE")
if [[ "$CURRENT_PHASE_DEF" == "null" ]] || [[ -z "$CURRENT_PHASE_DEF" ]]; then
  echo "WARNING: Phase $PHASE not found in manifest for $CHARACTER" >&2
  rm "$STATE_FILE"
  exit 0
fi

# Get the current phase's promise (may be null for Ralph)
PHASE_PROMISE=$(echo "$CURRENT_PHASE_DEF" | jq -r '.promise')

# ---------------------------------------------------------------------------
# 9. Extract <promise>TEXT</promise> from last assistant message
# ---------------------------------------------------------------------------
PROMISE_TEXT=$(echo "$LAST_OUTPUT" | perl -0777 -pe 's/.*?<promise>(.*?)<\/promise>.*/$1/s; s/^\s+|\s+$//g; s/\s+/ /g' 2>/dev/null || echo "")

# If perl didn't find a <promise> tag, the full text is returned — detect this
if echo "$PROMISE_TEXT" | grep -q '<promise>' 2>/dev/null; then
  PROMISE_TEXT=""
elif [[ "$PROMISE_TEXT" == "$LAST_OUTPUT" ]] && ! echo "$LAST_OUTPUT" | grep -q '<promise>' 2>/dev/null; then
  PROMISE_TEXT=""
fi

# ---------------------------------------------------------------------------
# 10. Read original user prompt from state file body (after second ---)
# ---------------------------------------------------------------------------
USER_PROMPT=$(awk '/^---$/{i++; next} i>=2' "$STATE_FILE")

# ---------------------------------------------------------------------------
# Helper: Build display name for system messages
# ---------------------------------------------------------------------------
get_display_name() {
  case "$1" in
    bart)  echo "Bart" ;;
    lisa)  echo "Lisa" ;;
    homer) echo "Homer" ;;
    marge) echo "Marge" ;;
    ralph) echo "Ralph" ;;
    *)     echo "$1" ;;
  esac
}

DISPLAY_NAME=$(get_display_name "$CHARACTER")

# ---------------------------------------------------------------------------
# Helper: Substitute {USER_PROMPT} in a phase prompt template
# ---------------------------------------------------------------------------
substitute_prompt() {
  local template="$1"
  local user_prompt="$2"
  echo "${template//\{USER_PROMPT\}/$user_prompt}"
}

# ---------------------------------------------------------------------------
# Helper: Build system message
# ---------------------------------------------------------------------------
build_system_message() {
  local emoji="$1"
  local display_name="$2"
  local iteration="$3"
  local phase="$4"
  local total_phases="$5"
  local phase_name="$6"
  local promise_hint="$7"

  if [[ "$CHARACTER" == "ralph" ]]; then
    # Ralph has no phases — simple format like original ralph-loop
    if [[ "$COMPLETION_PROMISE" != "null" ]] && [[ -n "$COMPLETION_PROMISE" ]]; then
      echo "$emoji $display_name iteration $iteration | To stop: <promise>$COMPLETION_PROMISE</promise>"
    else
      echo "$emoji $display_name iteration $iteration"
    fi
  else
    echo "$emoji $display_name iteration $iteration · Phase $phase/$total_phases: $phase_name · To advance: <promise>$promise_hint</promise>"
  fi
}

# ---------------------------------------------------------------------------
# 11. Phase promise logic
# ---------------------------------------------------------------------------

# Case A: Phase has a promise AND extracted promise matches it
if [[ "$PHASE_PROMISE" != "null" ]] && [[ -n "$PHASE_PROMISE" ]] && \
   [[ -n "$PROMISE_TEXT" ]] && [[ "$PROMISE_TEXT" == "$PHASE_PROMISE" ]]; then

  if [[ $PHASE -lt $TOTAL_PHASES ]]; then
    # -----------------------------------------------------------------
    # Advance to next phase
    # -----------------------------------------------------------------
    NEXT_PHASE=$((PHASE + 1))
    NEXT_ITERATION=$((ITERATION + 1))
    NEXT_PHASE_INDEX=$((NEXT_PHASE - 1))

    # Read next phase definition from manifest
    NEXT_PHASE_DEF=$(jq -r ".phases[$NEXT_PHASE_INDEX]" "$MANIFEST_FILE")
    NEXT_PHASE_NAME=$(echo "$NEXT_PHASE_DEF" | jq -r '.name')
    NEXT_PHASE_PROMPT=$(echo "$NEXT_PHASE_DEF" | jq -r '.prompt')
    NEXT_PHASE_PROMISE=$(echo "$NEXT_PHASE_DEF" | jq -r '.promise')

    # Substitute {USER_PROMPT} in the next phase's prompt
    NEXT_PROMPT=$(substitute_prompt "$NEXT_PHASE_PROMPT" "$USER_PROMPT")

    # Update state file atomically: phase, phase_name, phase_iteration, iteration
    TEMP_FILE="${STATE_FILE}.tmp.$$"
    sed -e "s/^phase: .*/phase: $NEXT_PHASE/" \
        -e "s/^phase_name: .*/phase_name: \"$NEXT_PHASE_NAME\"/" \
        -e "s/^phase_iteration: .*/phase_iteration: 0/" \
        -e "s/^iteration: .*/iteration: $NEXT_ITERATION/" \
        "$STATE_FILE" > "$TEMP_FILE"
    mv "$TEMP_FILE" "$STATE_FILE"

    # Build system message with next phase's promise as the hint
    SYSTEM_MSG=$(build_system_message "$EMOJI" "$DISPLAY_NAME" "$NEXT_ITERATION" "$NEXT_PHASE" "$TOTAL_PHASES" "$NEXT_PHASE_NAME" "$NEXT_PHASE_PROMISE")

    jq -n --arg prompt "$NEXT_PROMPT" --arg msg "$SYSTEM_MSG" \
      '{"decision":"block","reason":$prompt,"systemMessage":$msg}'
    exit 0

  else
    # -----------------------------------------------------------------
    # Last phase — check completion promise
    # -----------------------------------------------------------------
    if [[ "$COMPLETION_PROMISE" == "null" ]] || [[ -z "$COMPLETION_PROMISE" ]]; then
      # No user-provided completion promise — auto-exit after last phase
      echo "All $TOTAL_PHASES phases complete for $DISPLAY_NAME. Cleaning up." >&2
      rm "$STATE_FILE"
      exit 0
    fi

    # Completion promise is set — check if it also matches
    if [[ -n "$PROMISE_TEXT" ]] && [[ "$PROMISE_TEXT" == "$COMPLETION_PROMISE" ]]; then
      echo "Final promise detected: <promise>$COMPLETION_PROMISE</promise>. Cleaning up." >&2
      rm "$STATE_FILE"
      exit 0
    fi

    # Last phase promise matched but completion promise hasn't — keep looping
    NEXT_ITERATION=$((ITERATION + 1))
    NEXT_PHASE_ITERATION=$((PHASE_ITERATION + 1))

    TEMP_FILE="${STATE_FILE}.tmp.$$"
    sed -e "s/^iteration: .*/iteration: $NEXT_ITERATION/" \
        -e "s/^phase_iteration: .*/phase_iteration: $NEXT_PHASE_ITERATION/" \
        "$STATE_FILE" > "$TEMP_FILE"
    mv "$TEMP_FILE" "$STATE_FILE"

    # Get current phase prompt and substitute
    CURRENT_PROMPT_TEMPLATE=$(echo "$CURRENT_PHASE_DEF" | jq -r '.prompt')
    CURRENT_PROMPT=$(substitute_prompt "$CURRENT_PROMPT_TEMPLATE" "$USER_PROMPT")

    SYSTEM_MSG=$(build_system_message "$EMOJI" "$DISPLAY_NAME" "$NEXT_ITERATION" "$PHASE" "$TOTAL_PHASES" "$PHASE_NAME" "$PHASE_PROMISE")

    jq -n --arg prompt "$CURRENT_PROMPT" --arg msg "$SYSTEM_MSG" \
      '{"decision":"block","reason":$prompt,"systemMessage":$msg}'
    exit 0
  fi
fi

# Case B: Extracted promise matches the user's completion_promise (any phase)
if [[ "$COMPLETION_PROMISE" != "null" ]] && [[ -n "$COMPLETION_PROMISE" ]] && \
   [[ -n "$PROMISE_TEXT" ]] && [[ "$PROMISE_TEXT" == "$COMPLETION_PROMISE" ]]; then
  echo "Completion promise detected: <promise>$COMPLETION_PROMISE</promise>. Cleaning up." >&2
  rm "$STATE_FILE"
  exit 0
fi

# ---------------------------------------------------------------------------
# 12. No promise matched — continue current phase
# ---------------------------------------------------------------------------
NEXT_ITERATION=$((ITERATION + 1))
NEXT_PHASE_ITERATION=$((PHASE_ITERATION + 1))

# Get current phase prompt and substitute {USER_PROMPT}
CURRENT_PROMPT_TEMPLATE=$(echo "$CURRENT_PHASE_DEF" | jq -r '.prompt')
CURRENT_PROMPT=$(substitute_prompt "$CURRENT_PROMPT_TEMPLATE" "$USER_PROMPT")

# Atomic update of iteration counters
TEMP_FILE="${STATE_FILE}.tmp.$$"
sed -e "s/^iteration: .*/iteration: $NEXT_ITERATION/" \
    -e "s/^phase_iteration: .*/phase_iteration: $NEXT_PHASE_ITERATION/" \
    "$STATE_FILE" > "$TEMP_FILE"
mv "$TEMP_FILE" "$STATE_FILE"

# Build system message with current phase promise as hint
if [[ "$PHASE_PROMISE" != "null" ]] && [[ -n "$PHASE_PROMISE" ]]; then
  PROMISE_HINT="$PHASE_PROMISE"
else
  PROMISE_HINT="$COMPLETION_PROMISE"
fi

SYSTEM_MSG=$(build_system_message "$EMOJI" "$DISPLAY_NAME" "$NEXT_ITERATION" "$PHASE" "$TOTAL_PHASES" "$PHASE_NAME" "$PROMISE_HINT")

jq -n --arg prompt "$CURRENT_PROMPT" --arg msg "$SYSTEM_MSG" \
  '{"decision":"block","reason":$prompt,"systemMessage":$msg}'
exit 0
