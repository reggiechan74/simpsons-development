# Simpsons Development Plugin Implementation Plan

> **For Claude:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task.

**Goal:** Build a Claude Code plugin with five Simpsons-themed self-referential development loops (Bart, Lisa, Homer, Marge, Ralph), each powered by a phase-aware stop hook that auto-advances through protocol phases.

**Architecture:** Shared stop hook reads character + phase from a state file, checks for phase-level promises in the transcript, and either advances to the next phase's prompt or feeds the same prompt back. Phase manifests (JSON) define prompts; skill files (SKILL.md) provide Claude with deep methodology context. Ralph is ported from the official ralph-loop plugin.

**Tech Stack:** Claude Code plugin system (markdown commands, YAML frontmatter), bash scripts (stop hook, setup), JSON (phase manifests), jq (JSON parsing in bash).

**Reference:** Design doc at `simpsons-development/docs/plans/2026-02-22-simpsons-development-plugin-design.md`. Ralph-loop reference at `~/.claude/plugins/cache/claude-plugins-official/ralph-loop/`.

---

### Task 1: Plugin Scaffold & Metadata

**Files:**
- Create: `simpsons-development/.claude-plugin/plugin.json`
- Create: `simpsons-development/LICENSE`

**Step 1: Create plugin.json**

```json
{
  "name": "simpsons-development",
  "description": "Five Simpsons-themed self-referential development loops: Bart (adversarial red team), Lisa (specification-first), Homer (incident response), Marge (quality governance), Ralph (iterative development). Phase-aware stop hooks auto-advance through protocol phases.",
  "version": "1.0.0",
  "author": {
    "name": "Reggie Chan",
    "email": "reggiechan74@gmail.com"
  },
  "repository": "https://github.com/reggiechan74/simpsons-development",
  "license": "MIT",
  "keywords": ["simpsons", "development-loops", "adversarial-testing", "specification", "incident-response", "governance", "ralph-wiggum"]
}
```

**Step 2: Create LICENSE**

Write the MIT license file with year 2026 and author "Reggie Chan".

**Step 3: Verify**

Run: `cat simpsons-development/.claude-plugin/plugin.json | jq .name`
Expected: `"simpsons-development"`

**Step 4: Commit**

```bash
git add simpsons-development/.claude-plugin/plugin.json simpsons-development/LICENSE
git commit -m "feat: scaffold simpsons-development plugin with metadata

Co-Authored-By: Claude Opus 4.6 <noreply@anthropic.com>"
```

---

### Task 2: Ralph Phase Manifest (Simplest First)

Build bottom-up: manifests first, then the scripts that read them.

**Files:**
- Create: `simpsons-development/phases/ralph.json`

**Step 1: Create Ralph's phase manifest**

```json
{
  "character": "ralph",
  "displayName": "Ralph Wiggum",
  "discipline": "Iterative Development",
  "emoji": "\ud83d\udd04",
  "tagline": "I'm learnding!",
  "phases": [
    {
      "number": 1,
      "name": "I'm Learnding",
      "subtitle": "Naive Iteration",
      "promise": null,
      "prompt": "{USER_PROMPT}"
    }
  ]
}
```

**Step 2: Verify JSON is valid**

Run: `cat simpsons-development/phases/ralph.json | jq '.phases | length'`
Expected: `1`

Run: `cat simpsons-development/phases/ralph.json | jq '.phases[0].promise'`
Expected: `null`

**Step 3: Commit**

```bash
git add simpsons-development/phases/ralph.json
git commit -m "feat: add Ralph phase manifest (phaseless iteration)

Co-Authored-By: Claude Opus 4.6 <noreply@anthropic.com>"
```

---

### Task 3: Bart Phase Manifest

**Files:**
- Create: `simpsons-development/phases/bart.json`

**Step 1: Create Bart's 6-phase manifest**

```json
{
  "character": "bart",
  "displayName": "Bart Simpson",
  "discipline": "Adversarial Red Team",
  "emoji": "\ud83d\udeb9",
  "tagline": "Underachiever \u2014 and proud of it, man.",
  "phases": [
    {
      "number": 1,
      "name": "El Barto",
      "subtitle": "Reconnaissance",
      "promise": "RECON COMPLETE",
      "prompt": "You are running Phase 1 (El Barto \u2014 Reconnaissance) of the Bart Simpson Protocol.\n\nRead your skill file at: ${CLAUDE_PLUGIN_ROOT}/skills/bart-protocol/SKILL.md for full protocol context on this phase.\n\nYour job: Map the attack surface. Enumerate all entry points (APIs, forms, file uploads, CLI args, env vars). Identify trust boundaries. Find every 'nobody would ever...' assumption. Grep for TODO/HACK/FIXME. Check what's NOT in the test suite.\n\nTarget:\n{USER_PROMPT}\n\nOutput: An attack surface map listing every target, ranked by how unprotected it looks.\n\nWhen reconnaissance is complete, output exactly: <promise>RECON COMPLETE</promise>"
    },
    {
      "number": 2,
      "name": "Prank Call Moe's",
      "subtitle": "Fuzzing & Probing",
      "promise": "FUZZING COMPLETE",
      "prompt": "You are running Phase 2 (Prank Call Moe's \u2014 Fuzzing & Probing) of the Bart Simpson Protocol.\n\nRead your skill file at: ${CLAUDE_PLUGIN_ROOT}/skills/bart-protocol/SKILL.md for full protocol context on this phase.\n\nYour previous recon work is in the files. Now: feed the system inputs it wasn't designed to handle. Craft almost-valid inputs that pass surface validation but explode downstream. Test type coercion boundaries, out-of-order requests, boundary values, auth edge cases.\n\nTarget:\n{USER_PROMPT}\n\nOutput: List of inputs that produced unexpected behavior (errors, hangs, wrong data, stack traces, silent acceptance of bad data).\n\nWhen fuzzing is complete, output exactly: <promise>FUZZING COMPLETE</promise>"
    },
    {
      "number": 3,
      "name": "Skateboard Through the Mall",
      "subtitle": "Boundary Violation",
      "promise": "BOUNDARIES VIOLATED",
      "prompt": "You are running Phase 3 (Skateboard Through the Mall \u2014 Boundary Violation) of the Bart Simpson Protocol.\n\nRead your skill file at: ${CLAUDE_PLUGIN_ROOT}/skills/bart-protocol/SKILL.md for full protocol context on this phase.\n\nYour recon and fuzzing results are in the files. Escalate: for every 'this shouldn't happen' path, make it happen. Test race conditions, state corruption, privilege escalation, resource exhaustion. Go everywhere the signs say DO NOT ENTER.\n\nTarget:\n{USER_PROMPT}\n\nOutput: List of confirmed boundary violations with reproduction steps and severity.\n\nWhen boundary testing is complete, output exactly: <promise>BOUNDARIES VIOLATED</promise>"
    },
    {
      "number": 4,
      "name": "Ay Caramba!",
      "subtitle": "Impact Assessment",
      "promise": "IMPACT ASSESSED",
      "prompt": "You are running Phase 4 (Ay Caramba! \u2014 Impact Assessment) of the Bart Simpson Protocol.\n\nRead your skill file at: ${CLAUDE_PLUGIN_ROOT}/skills/bart-protocol/SKILL.md for full protocol context on this phase.\n\nReview all findings from Phases 1-3. Classify each by severity (Critical/High/Medium/Low). Determine exploitability, blast radius, and compound effects. Not all failures are equal.\n\nTarget:\n{USER_PROMPT}\n\nOutput: Prioritized findings table with severity, exploitability, blast radius, and fix priority.\n\nWhen impact assessment is complete, output exactly: <promise>IMPACT ASSESSED</promise>"
    },
    {
      "number": 5,
      "name": "Chalkboard",
      "subtitle": "Forced Documentation",
      "promise": "CHALKBOARD WRITTEN",
      "prompt": "You are running Phase 5 (Chalkboard \u2014 Forced Documentation) of the Bart Simpson Protocol.\n\nRead your skill file at: ${CLAUDE_PLUGIN_ROOT}/skills/bart-protocol/SKILL.md for full protocol context on this phase.\n\nFor each finding from Phase 4, write a regression test that would catch it. Document the root cause (not just the symptom). Update the threat model. If a finding reveals a class of vulnerability, test for the entire class.\n\nTarget:\n{USER_PROMPT}\n\nOutput: New regression tests committed. Root cause documentation. Updated threat model.\n\nWhen documentation is complete, output exactly: <promise>CHALKBOARD WRITTEN</promise>"
    },
    {
      "number": 6,
      "name": "Don't Have a Cow, Man",
      "subtitle": "Triage & Fix",
      "promise": "BART DONE",
      "prompt": "You are running Phase 6 (Don't Have a Cow, Man \u2014 Triage & Fix) of the Bart Simpson Protocol.\n\nRead your skill file at: ${CLAUDE_PLUGIN_ROOT}/skills/bart-protocol/SKILL.md for full protocol context on this phase.\n\nFix Critical and High findings immediately. Schedule Medium findings. Log Low findings as tech debt. Re-run Phases 2-3 checks against fixes to verify they work. Don't over-engineer.\n\nTarget:\n{USER_PROMPT}\n\nOutput: Fixes merged. Re-test results clean. Findings backlog updated.\n\nWhen triage and fixes are complete, output exactly: <promise>BART DONE</promise>"
    }
  ]
}
```

**Step 2: Verify**

Run: `cat simpsons-development/phases/bart.json | jq '.phases | length'`
Expected: `6`

Run: `cat simpsons-development/phases/bart.json | jq '.phases[0].promise'`
Expected: `"RECON COMPLETE"`

**Step 3: Commit**

```bash
git add simpsons-development/phases/bart.json
git commit -m "feat: add Bart phase manifest (6-phase adversarial red team)

Co-Authored-By: Claude Opus 4.6 <noreply@anthropic.com>"
```

---

### Task 4: Lisa Phase Manifest

**Files:**
- Create: `simpsons-development/phases/lisa.json`

**Step 1: Create Lisa's 6-phase manifest**

Follow the same JSON structure as `bart.json`. Lisa's phases:

| # | Name | Subtitle | Promise |
|---|------|----------|---------|
| 1 | Science Fair | Hypothesis & Formal Specification | `SPEC COMPLETE` |
| 2 | Springfield Elementary Gazette | Documentation First | `DOCS WRITTEN` |
| 3 | Saxophone Solo | Deep Focused Implementation | `IMPLEMENTATION COMPLETE` |
| 4 | Environmental Impact Study | Long-Term Consequence Analysis | `IMPACT STUDIED` |
| 5 | Debate Team | Defend Every Decision with Evidence | `DECISIONS DEFENDED` |
| 6 | Report Card | Formal Verification & Grading | `LISA DONE` |

Each phase prompt should:
- Reference `${CLAUDE_PLUGIN_ROOT}/skills/lisa-protocol/SKILL.md`
- Describe the phase's actions (from the Lisa protocol document)
- Include `{USER_PROMPT}` placeholder
- End with `<promise>PHASE_PROMISE</promise>` instruction

**Step 2: Verify**

Run: `cat simpsons-development/phases/lisa.json | jq '.phases | length'`
Expected: `6`

**Step 3: Commit**

```bash
git add simpsons-development/phases/lisa.json
git commit -m "feat: add Lisa phase manifest (6-phase specification-first)

Co-Authored-By: Claude Opus 4.6 <noreply@anthropic.com>"
```

---

### Task 5: Homer Phase Manifest

**Files:**
- Create: `simpsons-development/phases/homer.json`

**Step 1: Create Homer's 6-phase manifest**

Homer's phases:

| # | Name | Subtitle | Promise |
|---|------|----------|---------|
| 1 | Sector 7-G | Passive Failure Simulation | `PASSIVE FAILURES MAPPED` |
| 2 | D'oh! | Active Incident Injection | `INCIDENTS INJECTED` |
| 3 | Why You Little! | Panic Response Audit | `RESPONSE AUDITED` |
| 4 | Mmm... Donuts | Distraction & Priority Failure | `DISTRACTIONS TESTED` |
| 5 | Laws of Thermodynamics | Root Cause & Fundamentals | `ROOT CAUSES FOUND` |
| 6 | Everything's Coming Up Milhouse | Recovery & Hardening | `HOMER DONE` |

Each phase prompt should reference `${CLAUDE_PLUGIN_ROOT}/skills/homer-protocol/SKILL.md`.

**Step 2: Verify**

Run: `cat simpsons-development/phases/homer.json | jq '.phases | length'`
Expected: `6`

**Step 3: Commit**

```bash
git add simpsons-development/phases/homer.json
git commit -m "feat: add Homer phase manifest (6-phase incident response)

Co-Authored-By: Claude Opus 4.6 <noreply@anthropic.com>"
```

---

### Task 6: Marge Phase Manifest

**Files:**
- Create: `simpsons-development/phases/marge.json`

**Step 1: Create Marge's 6-phase manifest**

Marge's phases:

| # | Name | Subtitle | Promise |
|---|------|----------|---------|
| 1 | Hmmmm... | Initial Review Scan | `INITIAL REVIEW COMPLETE` |
| 2 | I Just Think It's a Little... | Constructive Specific Feedback | `FEEDBACK DELIVERED` |
| 3 | Grocery List | Checklist-Driven Validation | `CHECKLIST COMPLETE` |
| 4 | This Is Not a Drill | Escalation | `ESCALATIONS HANDLED` |
| 5 | Holding the Family Together | Integration & Coherence | `INTEGRATION VERIFIED` |
| 6 | The Pile | Ongoing Maintenance & Tech Debt | `MARGE DONE` |

Each phase prompt should reference `${CLAUDE_PLUGIN_ROOT}/skills/marge-protocol/SKILL.md`.

**Step 2: Verify**

Run: `cat simpsons-development/phases/marge.json | jq '.phases | length'`
Expected: `6`

**Step 3: Commit**

```bash
git add simpsons-development/phases/marge.json
git commit -m "feat: add Marge phase manifest (6-phase quality governance)

Co-Authored-By: Claude Opus 4.6 <noreply@anthropic.com>"
```

---

### Task 7: Shared Setup Script

The most critical infrastructure file. Creates the state file that the stop hook reads.

**Files:**
- Create: `simpsons-development/scripts/setup-loop.sh`

**Step 1: Write the setup script**

The script must:
1. Parse `--character NAME` (required), `--max-iterations N`, `--completion-promise TEXT`, `--start-phase N`, and positional PROMPT words
2. Validate `--character` is one of: bart, lisa, homer, marge, ralph
3. Check for existing state file (`.claude/simpsons-loop.local.md`) and refuse if active
4. Check for ralph-loop state file (`.claude/ralph-loop.local.md`) and warn if found
5. Read `${CLAUDE_PLUGIN_ROOT}/phases/{character}.json` to get total_phases and initial phase_name
6. Create `.claude/simpsons-loop.local.md` with YAML frontmatter and prompt body
7. Display character-themed activation message with emoji, phase info, and completion instructions

Key implementation details:
- Use `set -euo pipefail`
- Use `jq` to read phase manifest JSON
- YAML-quote the completion_promise for safety
- Get timestamp with `date -u +%Y-%m-%dT%H:%M:%SZ`
- Substitute `{USER_PROMPT}` in the phase prompt with the actual user prompt
- If `--start-phase N` is provided, start at that phase (validate N <= total_phases)
- Output the substituted phase prompt so Claude receives it immediately
- If character has a completion promise for the current phase, display it prominently (like ralph-loop does)
- Make the script executable: `chmod +x`

Follow ralph-loop's `setup-ralph-loop.sh` as the reference pattern. The main additions are: `--character` parsing, phase manifest reading with `jq`, and character-themed output.

**Step 2: Make executable**

Run: `chmod +x simpsons-development/scripts/setup-loop.sh`

**Step 3: Verify argument parsing**

Run: `simpsons-development/scripts/setup-loop.sh --help`
Expected: Help text showing all options and character names

Run: `simpsons-development/scripts/setup-loop.sh --character bart Test the API`
Expected: State file created at `.claude/simpsons-loop.local.md` with `character: bart`, `phase: 1`

Run: `cat .claude/simpsons-loop.local.md | head -5`
Expected: YAML frontmatter with `active: true`, `character: bart`, `phase: 1`

Clean up: `rm .claude/simpsons-loop.local.md`

**Step 4: Commit**

```bash
git add simpsons-development/scripts/setup-loop.sh
git commit -m "feat: add shared setup script for all Simpsons loops

Parses --character, --max-iterations, --completion-promise, --start-phase.
Creates state file with YAML frontmatter. Reads phase manifest via jq.
Checks for conflicting active loops.

Co-Authored-By: Claude Opus 4.6 <noreply@anthropic.com>"
```

---

### Task 8: Phase-Aware Stop Hook

The core engine. This is the most complex file in the plugin.

**Files:**
- Create: `simpsons-development/hooks/hooks.json`
- Create: `simpsons-development/hooks/stop-hook.sh`

**Step 1: Create hooks.json**

```json
{
  "hooks": {
    "Stop": [
      {
        "matcher": "*",
        "hooks": [
          {
            "type": "command",
            "command": "${CLAUDE_PLUGIN_ROOT}/hooks/stop-hook.sh"
          }
        ]
      }
    ]
  }
}
```

**Step 2: Write the stop hook**

The stop hook must implement this exact logic (from the design doc):

```
1. Read hook input from stdin (JSON with transcript_path)
2. Check for state file .claude/simpsons-loop.local.md
   - If not found → exit 0 (allow normal exit)
3. Parse YAML frontmatter: character, phase, iteration, phase_iteration, max_iterations, completion_promise, total_phases
4. Validate numeric fields (iteration, phase, max_iterations, total_phases, phase_iteration)
   - If corrupted → warn, remove state file, exit 0
5. Check max_iterations reached → clean up, exit 0
6. Read transcript from hook input transcript_path
   - Extract last assistant message text (JSONL format, filter for role:assistant)
7. Read phase manifest: ${CLAUDE_PLUGIN_ROOT}/phases/{character}.json
   - Extract current phase definition using jq: .phases[phase-1]
   - Get phase_promise from the current phase
8. Extract <promise>TEXT</promise> from last assistant message (Perl regex, same as ralph-loop)
9. Phase promise check:
   a. If phase_promise is not null AND extracted promise matches phase_promise:
      - If phase < total_phases:
        → Advance: phase++, phase_iteration=0, update phase_name from next phase
        → Read next phase's prompt from manifest, substitute {USER_PROMPT} with original prompt
        → Build system message with character emoji and new phase info
        → Output JSON: {"decision":"block", "reason":NEXT_PROMPT, "systemMessage":MSG}
      - Else (last phase):
        → If completion_promise matches OR completion_promise is null:
          → Clean up (rm state file), exit 0
        → Else:
          → Keep looping on last phase (final promise not yet met)
   b. If extracted promise matches completion_promise (user's final promise):
      → Clean up, exit 0
10. No promise matched:
    → Increment iteration and phase_iteration in state file
    → Read current phase's prompt, substitute {USER_PROMPT}
    → Build system message with character emoji, phase info, and phase promise hint
    → Output JSON: {"decision":"block", "reason":SAME_PROMPT, "systemMessage":MSG}
```

Key implementation details:
- Use `set -euo pipefail`
- Read original prompt from state file body (everything after second `---`), same awk pattern as ralph-loop
- Use `jq` to read phase manifests
- Use `perl -0777` for multiline promise extraction (same as ralph-loop)
- Use literal `=` comparison for promises (not `==` which does glob matching)
- Atomic state file updates via temp file + mv (same as ralph-loop)
- For phase advancement, update: `phase`, `phase_name`, `phase_iteration` (reset to 0) in the YAML frontmatter
- `{USER_PROMPT}` substitution: read the prompt body from state file, substitute into the phase prompt template
- Character emoji lookup: bart=skateboard, lisa=saxophone, homer=donut, marge=blue-heart, ralph=arrows

**Step 3: Make executable**

Run: `chmod +x simpsons-development/hooks/stop-hook.sh`

**Step 4: Verify hooks.json is valid JSON**

Run: `cat simpsons-development/hooks/hooks.json | jq .`
Expected: Pretty-printed JSON without errors

**Step 5: Commit**

```bash
git add simpsons-development/hooks/hooks.json simpsons-development/hooks/stop-hook.sh
git commit -m "feat: add phase-aware shared stop hook

Core engine: reads character+phase from state, checks phase promises
in transcript, auto-advances phases or feeds same prompt back.
Two-level completion: phase promises advance, final promise exits.

Co-Authored-By: Claude Opus 4.6 <noreply@anthropic.com>"
```

---

### Task 9: Character Loop Commands (All 5)

All 5 commands follow the same template. Create them all in one task.

**Files:**
- Create: `simpsons-development/commands/bart-loop.md`
- Create: `simpsons-development/commands/lisa-loop.md`
- Create: `simpsons-development/commands/homer-loop.md`
- Create: `simpsons-development/commands/marge-loop.md`
- Create: `simpsons-development/commands/ralph-loop.md`

**Step 1: Create the command template**

Each command file follows this pattern (example for Bart):

```markdown
---
description: "Start Bart Simpson adversarial red team loop — 6-phase boundary testing protocol"
argument-hint: "PROMPT [--max-iterations N] [--completion-promise TEXT] [--start-phase N]"
allowed-tools: ["Bash(${CLAUDE_PLUGIN_ROOT}/scripts/setup-loop.sh:*)", "Read", "Write", "Edit", "Bash", "Glob", "Grep", "WebSearch", "WebFetch", "Task"]
hide-from-slash-command-tool: "true"
---

# Bart Loop — Adversarial Red Team

Read the Bart Simpson Protocol skill for full methodology context:

```!
cat "${CLAUDE_PLUGIN_ROOT}/skills/bart-protocol/SKILL.md"
```

Execute the setup script to initialize the Bart loop:

```!
"${CLAUDE_PLUGIN_ROOT}/scripts/setup-loop.sh" --character bart $ARGUMENTS
```

You are now running the Bart Simpson Protocol. Work through each phase as instructed. Your previous work persists in files and git history between iterations.

CRITICAL RULES:
- Only output <promise>PHASE_NAME</promise> when the phase is genuinely complete
- Do not output false promises to skip phases or escape the loop
- Read files from previous iterations to build on your work
- Each phase builds on the output of previous phases
```

**Step 2: Create all 5 commands**

Create each with the appropriate character name, description, and skill path:

| Command | Character | Description prefix | Skill path |
|---------|-----------|-------------------|------------|
| `bart-loop.md` | bart | "adversarial red team loop — 6-phase boundary testing protocol" | `bart-protocol` |
| `lisa-loop.md` | lisa | "specification-first loop — 6-phase formal verification protocol" | `lisa-protocol` |
| `homer-loop.md` | homer | "incident response loop — 6-phase production resilience protocol" | `homer-protocol` |
| `marge-loop.md` | marge | "quality governance loop — 6-phase code review and maintenance protocol" | `marge-protocol` |
| `ralph-loop.md` | ralph | "iterative development loop — naive self-referential iteration" | `ralph-protocol` |

Ralph's command is slightly different: no phase advancement, matches original ralph-loop behavior. His `allowed-tools` should match ralph-loop's original: `["Bash(${CLAUDE_PLUGIN_ROOT}/scripts/setup-loop.sh:*)"]` (delegates all other tool decisions to the prompt).

**Step 3: Verify frontmatter**

Run: `head -4 simpsons-development/commands/bart-loop.md`
Expected: YAML frontmatter with `description`, `argument-hint`, `allowed-tools`

Run: `ls simpsons-development/commands/*-loop.md | wc -l`
Expected: `5`

**Step 4: Commit**

```bash
git add simpsons-development/commands/bart-loop.md simpsons-development/commands/lisa-loop.md simpsons-development/commands/homer-loop.md simpsons-development/commands/marge-loop.md simpsons-development/commands/ralph-loop.md
git commit -m "feat: add all 5 character loop commands

Bart (red team), Lisa (spec-first), Homer (incident response),
Marge (governance), Ralph (iterative). Each loads its skill file
and calls the shared setup script.

Co-Authored-By: Claude Opus 4.6 <noreply@anthropic.com>"
```

---

### Task 10: Utility Commands (cancel, status, help)

**Files:**
- Create: `simpsons-development/commands/cancel-simpsons.md`
- Create: `simpsons-development/commands/simpsons-status.md`
- Create: `simpsons-development/commands/simpsons-help.md`

**Step 1: Create cancel-simpsons.md**

```markdown
---
description: "Cancel active Simpsons development loop"
allowed-tools: ["Bash(test -f .claude/simpsons-loop.local.md:*)", "Bash(rm .claude/simpsons-loop.local.md)", "Read(.claude/simpsons-loop.local.md)"]
hide-from-slash-command-tool: "true"
---

# Cancel Simpsons Loop

To cancel the active Simpsons loop:

1. Check if `.claude/simpsons-loop.local.md` exists using Bash: `test -f .claude/simpsons-loop.local.md && echo "EXISTS" || echo "NOT_FOUND"`

2. **If NOT_FOUND**: Say "No active Simpsons loop found."

3. **If EXISTS**:
   - Read `.claude/simpsons-loop.local.md` to get the current state
   - Extract: `character`, `phase`, `phase_name`, `iteration` from the YAML frontmatter
   - Remove the file using Bash: `rm .claude/simpsons-loop.local.md`
   - Report using the character's emoji:
     - bart: skateboard, lisa: saxophone, homer: donut, marge: blue heart, ralph: arrows
   - Format: "Cancelled {emoji} {displayName} loop (Phase {phase}/N: {phase_name}, iteration {iteration})"
```

**Step 2: Create simpsons-status.md**

```markdown
---
description: "Show current Simpsons development loop status"
allowed-tools: ["Read(.claude/simpsons-loop.local.md)", "Bash(test -f .claude/simpsons-loop.local.md:*)"]
---

# Simpsons Loop Status

Check the status of any active Simpsons development loop:

1. Check if `.claude/simpsons-loop.local.md` exists using Bash: `test -f .claude/simpsons-loop.local.md && echo "EXISTS" || echo "NOT_FOUND"`

2. **If NOT_FOUND**: Say "No active Simpsons loop."

3. **If EXISTS**:
   - Read `.claude/simpsons-loop.local.md`
   - Extract all YAML frontmatter fields
   - Display a formatted status block:

```
{emoji} {displayName} Protocol — {discipline}
Phase: {phase}/{total_phases} — "{phase_name}" ({subtitle})
Iteration: {iteration} (total) · {phase_iteration} (this phase)
Max iterations: {max_iterations or "unlimited"}
Started: {started_at}
Target: {first line of prompt body}
```

Use these emoji mappings: bart=skateboard, lisa=saxophone, homer=donut, marge=blue heart, ralph=arrows.

Look up the discipline and subtitle from the phase manifest at `${CLAUDE_PLUGIN_ROOT}/phases/{character}.json`.
```

**Step 3: Create simpsons-help.md**

Write a comprehensive help command that explains:
- What the plugin does (5 Simpsons-themed development loops)
- All 5 characters with their discipline, phase count, and emoji
- The temporal ordering: Lisa (before) → Ralph (during) → Bart (after) → Homer (deployed) → Marge (always)
- Usage examples for each character
- Available commands: `/{character}-loop`, `/cancel-simpsons`, `/simpsons-status`, `/simpsons-help`
- How phase advancement works (phase promises)
- How to provide a final completion promise
- How to resume from a specific phase with `--start-phase`
- Links to the protocol documents
- Relationship to the original ralph-loop plugin

**Step 4: Verify**

Run: `ls simpsons-development/commands/*.md | wc -l`
Expected: `8` (5 loop commands + cancel + status + help)

**Step 5: Commit**

```bash
git add simpsons-development/commands/cancel-simpsons.md simpsons-development/commands/simpsons-status.md simpsons-development/commands/simpsons-help.md
git commit -m "feat: add cancel, status, and help commands

/cancel-simpsons stops any active loop. /simpsons-status shows
current character, phase, and iteration. /simpsons-help explains
all 5 characters and usage.

Co-Authored-By: Claude Opus 4.6 <noreply@anthropic.com>"
```

---

### Task 11: Skill Files — Ralph Protocol

Start with Ralph since it's simplest. Skills are adapted from protocol docs and ralph-loop README.

**Files:**
- Create: `simpsons-development/skills/ralph-protocol/SKILL.md`

**Step 1: Write Ralph's skill file**

```markdown
---
name: ralph-protocol
description: "Ralph Wiggum iterative development protocol — naive self-referential loop for persistent iteration"
---

# Ralph Wiggum Protocol — Iterative Development

> "I'm learnding!"

## What This Is

A naive iterative development loop. The same prompt is fed to you repeatedly. Your work persists in files and git history between iterations. Each iteration, you see your previous work and improve on it.

Ralph doesn't know which phase he's in. He doesn't have phases. He just keeps trying until the job is done. That's the power: persistent iteration without overthinking.

## How It Works

1. You receive a prompt describing the task
2. You work on it — modify files, run tests, commit code
3. When you try to exit, the loop intercepts and feeds you the SAME prompt
4. You see your previous work in files and git history
5. You iterate and improve
6. When the task is genuinely complete, output your completion promise

## Principles

- **Iteration over perfection**: Don't try to get it right the first time. Get it working, then improve.
- **Failures are data**: Each failed attempt narrows the search space for the correct solution.
- **Persistence wins**: The loop's strength is that it never gives up. Trust the process.
- **Search first**: Before implementing, search the codebase. Don't assume something isn't implemented.
- **Back pressure**: Tests, type checks, and linters are your quality gates. Pass them before committing.
- **One thing per iteration**: Focus on implementing exactly one task per loop cycle.

## When to Use

- Well-defined tasks with clear success criteria
- Tasks requiring iterative refinement
- Greenfield projects with test-driven development
- Bug fixes with clear reproduction steps

## When NOT to Use

- Tasks requiring human judgment or design decisions
- Subjective success criteria
- Complex existing codebases you don't understand
- Production debugging (use targeted debugging instead)

## Completion

Output your completion promise ONLY when it is genuinely true:
```
<promise>YOUR_PROMISE_TEXT</promise>
```

Do NOT lie to escape the loop. The loop is designed to continue until genuine completion.
```

**Step 2: Verify**

Run: `head -4 simpsons-development/skills/ralph-protocol/SKILL.md`
Expected: YAML frontmatter with `name: ralph-protocol`

**Step 3: Commit**

```bash
git add simpsons-development/skills/ralph-protocol/SKILL.md
git commit -m "feat: add Ralph protocol skill file

Naive iterative development methodology adapted from ralph-loop README.
Covers principles, when to use, and completion guidance.

Co-Authored-By: Claude Opus 4.6 <noreply@anthropic.com>"
```

---

### Task 12: Skill Files — Bart Protocol

**Files:**
- Create: `simpsons-development/skills/bart-protocol/SKILL.md`

**Step 1: Write Bart's skill file**

Adapt from `02_KNOWLEDGE/3_FRAMEWORKS/Simpsons_Development_Protocols/Bart_Simpson_Protocol.md`. The skill file should include:

- YAML frontmatter: `name: bart-protocol`, `description: "..."`
- Character essence and voice
- All 6 phases with detailed actions, outputs, and "Bart energy" descriptions
- When to use the protocol
- How Bart relates to other Simpsons characters
- Phase promise reference table

Read the source protocol doc at `/workspaces/reggie-life-plan/02_KNOWLEDGE/3_FRAMEWORKS/Simpsons_Development_Protocols/Bart_Simpson_Protocol.md` and adapt it into SKILL.md format (add frontmatter, keep all phase content, add the phase promise table).

**Step 2: Verify**

Run: `grep -c "^### Phase" simpsons-development/skills/bart-protocol/SKILL.md`
Expected: `6`

**Step 3: Commit**

```bash
git add simpsons-development/skills/bart-protocol/SKILL.md
git commit -m "feat: add Bart protocol skill file (adversarial red team)

6-phase methodology: El Barto, Prank Call Moe's, Skateboard Through
the Mall, Ay Caramba, Chalkboard, Don't Have a Cow.

Co-Authored-By: Claude Opus 4.6 <noreply@anthropic.com>"
```

---

### Task 13: Skill Files — Lisa Protocol

**Files:**
- Create: `simpsons-development/skills/lisa-protocol/SKILL.md`

**Step 1: Write Lisa's skill file**

Adapt from `02_KNOWLEDGE/3_FRAMEWORKS/Simpsons_Development_Protocols/Lisa_Simpson_Protocol.md`. Same structure as Bart's skill: frontmatter, all 6 phases, when to use, character relationships, phase promise table.

**Step 2: Verify**

Run: `grep -c "^### Phase" simpsons-development/skills/lisa-protocol/SKILL.md`
Expected: `6`

**Step 3: Commit**

```bash
git add simpsons-development/skills/lisa-protocol/SKILL.md
git commit -m "feat: add Lisa protocol skill file (specification-first)

6-phase methodology: Science Fair, Springfield Gazette, Saxophone Solo,
Environmental Impact Study, Debate Team, Report Card.

Co-Authored-By: Claude Opus 4.6 <noreply@anthropic.com>"
```

---

### Task 14: Skill Files — Homer Protocol

**Files:**
- Create: `simpsons-development/skills/homer-protocol/SKILL.md`

**Step 1: Write Homer's skill file**

Adapt from `02_KNOWLEDGE/3_FRAMEWORKS/Simpsons_Development_Protocols/Homer_Simpson_Protocol.md`.

**Step 2: Verify**

Run: `grep -c "^### Phase" simpsons-development/skills/homer-protocol/SKILL.md`
Expected: `6`

**Step 3: Commit**

```bash
git add simpsons-development/skills/homer-protocol/SKILL.md
git commit -m "feat: add Homer protocol skill file (incident response)

6-phase methodology: Sector 7-G, D'oh!, Why You Little, Mmm Donuts,
Laws of Thermodynamics, Everything's Coming Up Milhouse.

Co-Authored-By: Claude Opus 4.6 <noreply@anthropic.com>"
```

---

### Task 15: Skill Files — Marge Protocol

**Files:**
- Create: `simpsons-development/skills/marge-protocol/SKILL.md`

**Step 1: Write Marge's skill file**

Adapt from `02_KNOWLEDGE/3_FRAMEWORKS/Simpsons_Development_Protocols/Marge_Simpson_Protocol.md`.

**Step 2: Verify**

Run: `grep -c "^### Phase" simpsons-development/skills/marge-protocol/SKILL.md`
Expected: `6`

**Step 3: Commit**

```bash
git add simpsons-development/skills/marge-protocol/SKILL.md
git commit -m "feat: add Marge protocol skill file (quality governance)

6-phase methodology: Hmmmm, I Just Think It's a Little, Grocery List,
This Is Not a Drill, Holding the Family Together, The Pile.

Co-Authored-By: Claude Opus 4.6 <noreply@anthropic.com>"
```

---

### Task 16: README

**Files:**
- Create: `simpsons-development/README.md`

**Step 1: Write the README**

Include these sections:
1. **Title and badges** — plugin name, version, license
2. **One-liner** — "Five Simpsons-themed self-referential development loops for Claude Code"
3. **The Family table** — character, command, discipline, phases, emoji
4. **Installation** — `claude plugin add` or manual clone
5. **Quick Start** — one example per character
6. **How It Works** — stop hook + state file + phase manifests explanation
7. **Temporal Ordering** — when to use which character (Lisa → Ralph → Bart → Homer → Marge)
8. **Commands Reference** — all 8 commands with usage and flags
9. **Phase Reference** — table of all phases for each character with promises
10. **Relationship to ralph-loop** — explains that Ralph is included, no need for separate plugin
11. **Protocol Documents** — link to the knowledge base protocol docs
12. **Credits** — Geoffrey Huntley (Ralph Wiggum technique), Anthropic (ralph-loop plugin)
13. **License** — MIT

**Step 2: Verify**

Run: `wc -l simpsons-development/README.md`
Expected: 200-300 lines

**Step 3: Commit**

```bash
git add simpsons-development/README.md
git commit -m "docs: add comprehensive README for simpsons-development plugin

Covers all 5 characters, installation, usage, phase reference,
temporal ordering, and credits.

Co-Authored-By: Claude Opus 4.6 <noreply@anthropic.com>"
```

---

### Task 17: Integration Testing

No automated test framework for Claude Code plugins, so we test manually.

**Step 1: Verify complete file tree**

Run from the repo root:
```bash
find simpsons-development -type f | sort
```

Expected: 24 files (plugin.json, LICENSE, 8 commands, hooks.json, stop-hook.sh, setup-loop.sh, 5 phase JSONs, 5 skill files, README.md)

**Step 2: Validate all JSON files**

Run:
```bash
for f in simpsons-development/phases/*.json simpsons-development/.claude-plugin/plugin.json simpsons-development/hooks/hooks.json; do
  echo -n "$f: " && jq empty "$f" && echo "OK" || echo "INVALID"
done
```

Expected: All files show "OK"

**Step 3: Validate all phase manifests have correct structure**

Run:
```bash
for f in simpsons-development/phases/*.json; do
  echo -n "$(basename $f): "
  jq -r '"\(.character) - \(.phases | length) phases"' "$f"
done
```

Expected:
```
bart.json: bart - 6 phases
homer.json: homer - 6 phases
lisa.json: lisa - 6 phases
marge.json: marge - 6 phases
ralph.json: ralph - 1 phases
```

**Step 4: Verify all command files have valid YAML frontmatter**

Run:
```bash
for f in simpsons-development/commands/*.md; do
  echo -n "$(basename $f): "
  head -1 "$f" | grep -q "^---$" && echo "OK" || echo "MISSING FRONTMATTER"
done
```

Expected: All 8 commands show "OK"

**Step 5: Verify all skill files have valid YAML frontmatter**

Run:
```bash
for f in simpsons-development/skills/*/SKILL.md; do
  echo -n "$(basename $(dirname $f)): "
  head -1 "$f" | grep -q "^---$" && echo "OK" || echo "MISSING FRONTMATTER"
done
```

Expected: All 5 skills show "OK"

**Step 6: Verify scripts are executable**

Run:
```bash
ls -la simpsons-development/scripts/setup-loop.sh simpsons-development/hooks/stop-hook.sh
```

Expected: Both show `-rwxr-xr-x` (executable)

**Step 7: Dry-run the setup script (if no active loop)**

Run:
```bash
cd /workspaces/reggie-life-plan && simpsons-development/scripts/setup-loop.sh --character bart "Test prompt" --max-iterations 5
```

Expected: State file created, activation message displayed

Verify: `cat .claude/simpsons-loop.local.md | head -12`
Expected: YAML with `character: bart`, `phase: 1`, `max_iterations: 5`

Clean up: `rm .claude/simpsons-loop.local.md`

**Step 8: Commit any fixes from testing**

```bash
git add -A simpsons-development/
git commit -m "fix: address integration test findings

Co-Authored-By: Claude Opus 4.6 <noreply@anthropic.com>"
```

(Only if fixes were needed. Skip if all tests passed.)
