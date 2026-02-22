---
title: Simpsons Development Plugin Design
date: 2026-02-22
keywords: [simpsons, plugin, adversarial-testing, specification, incident-response, governance, iterative-development, claude-code]
lastUpdated: 2026-02-22
---

# Simpsons Development Plugin — Design Document

## Overview

A Claude Code plugin that implements five Simpsons-themed self-referential development loops, each modeling a distinct software engineering discipline. Each character runs as a phase-aware stop-hook-powered loop that auto-advances through protocol phases, producing structured outputs before exiting.

**Characters:**

| Character | Loop Command | Discipline | Phases |
|-----------|-------------|-----------|--------|
| Bart Simpson | `/bart-loop` | Adversarial red team / chaos engineering | 6 |
| Lisa Simpson | `/lisa-loop` | Specification-first / formal verification | 6 |
| Homer Simpson | `/homer-loop` | Incident response / production resilience | 6 |
| Marge Simpson | `/marge-loop` | Code review / quality governance / maintenance | 6 |
| Ralph Wiggum | `/ralph-loop` | Naive iterative development | 1 (phaseless) |

Ralph is ported from Anthropic's official `ralph-loop` plugin so users need only one plugin installed.

## Architecture

### Core Mechanism

The plugin reuses the proven ralph-loop architecture (Stop hook + state file + setup script) but extends it with **phase-aware loop control**:

1. **Setup script** creates a state file with character, phase, and prompt metadata
2. **Stop hook** intercepts every exit, reads the state file, checks for phase or final completion promises, and either advances the phase or feeds the same phase prompt back
3. **Phase manifests** (JSON) define each character's phases with prompts and phase-level promises
4. **Skill files** provide Claude with deep protocol context about the character's methodology

### Two-Level Completion Model

Unlike ralph-loop's single prompt/promise model, the Simpsons plugin uses a two-level completion system:

- **Phase promise** — signals that the current phase is done. The stop hook auto-advances to the next phase's prompt. Example: `<promise>RECON COMPLETE</promise>` advances Bart from Phase 1 to Phase 2.
- **Final promise** — signals that the entire protocol is done. The stop hook cleans up and allows normal exit. Either the user provides one via `--completion-promise`, or the loop exits naturally after the last phase's promise is detected.

For Ralph, the phase promise is `null` (he has one phaseless phase), so the hook falls through to the user's `--completion-promise` — preserving original ralph-loop behavior exactly.

## File Structure

```
simpsons-development/
├── .claude-plugin/
│   └── plugin.json
├── commands/
│   ├── bart-loop.md              # Start Bart adversarial loop
│   ├── lisa-loop.md              # Start Lisa specification loop
│   ├── homer-loop.md             # Start Homer resilience loop
│   ├── marge-loop.md             # Start Marge governance loop
│   ├── ralph-loop.md             # Start Ralph iteration loop
│   ├── cancel-simpsons.md        # Cancel any active Simpsons loop
│   ├── simpsons-status.md        # Show current loop status
│   └── simpsons-help.md          # Explain all characters and usage
├── hooks/
│   ├── hooks.json                # Registers the single Stop hook
│   └── stop-hook.sh              # Shared phase-aware stop hook
├── scripts/
│   └── setup-loop.sh             # Shared setup (--character flag)
├── phases/
│   ├── bart.json                 # 6 phase prompts for Bart
│   ├── lisa.json                 # 6 phase prompts for Lisa
│   ├── homer.json                # 6 phase prompts for Homer
│   ├── marge.json                # 6 phase prompts for Marge
│   └── ralph.json                # 1 phase (phaseless iteration)
├── skills/
│   ├── bart-protocol/SKILL.md    # Full Bart adversarial protocol
│   ├── lisa-protocol/SKILL.md    # Full Lisa specification protocol
│   ├── homer-protocol/SKILL.md   # Full Homer resilience protocol
│   ├── marge-protocol/SKILL.md   # Full Marge governance protocol
│   └── ralph-protocol/SKILL.md   # Full Ralph iteration protocol
├── README.md
└── LICENSE
```

## State File

Single state file: `.claude/simpsons-loop.local.md`

```yaml
---
active: true
character: bart
phase: 2
phase_name: "Prank Call Moe's"
total_phases: 6
iteration: 3
phase_iteration: 1
max_iterations: 50
completion_promise: "AUDIT COMPLETE"
started_at: "2026-02-22T18:30:00Z"
---

Pen test the authentication API. Focus on:
- OAuth token handling
- Session management
- RBAC enforcement
```

| Field | Type | Description |
|-------|------|-------------|
| `active` | boolean | Always `true` when loop is running |
| `character` | string | `bart`, `lisa`, `homer`, `marge`, or `ralph` |
| `phase` | integer | Current phase number (1-indexed) |
| `phase_name` | string | Human-readable phase name |
| `total_phases` | integer | Total phases for this character |
| `iteration` | integer | Total iterations across all phases |
| `phase_iteration` | integer | Iterations within current phase (resets on phase advance) |
| `max_iterations` | integer | Maximum total iterations (0 = unlimited) |
| `completion_promise` | string/null | User-provided final exit promise |
| `started_at` | string | ISO 8601 UTC timestamp |

Body (after `---`): the user's original prompt/target.

## Stop Hook Logic

```
READ state file → character, phase, iteration, max_iterations, completion_promise
IF no state file → exit 0 (allow normal exit)
IF max_iterations reached → clean up, exit 0

READ transcript → last assistant message
READ phases/{character}.json → current phase definition

EXTRACT <promise>TEXT</promise> from transcript

IF phase has a promise AND promise matches phase promise:
    IF current phase < total_phases:
        → Advance: phase++, phase_iteration=0, update state
        → Feed next phase's prompt (with {USER_PROMPT} substituted)
        → Output: {"decision":"block", "reason":NEXT_PROMPT, "systemMessage":"..."}
    ELSE (last phase):
        IF completion_promise is set AND promise matches completion_promise:
            → Clean up, exit 0
        ELSE IF completion_promise is null:
            → Clean up, exit 0 (auto-exit after last phase)
        ELSE:
            → Feed last phase prompt again (final promise not yet met)

IF no phase promise detected:
    → increment iteration + phase_iteration
    → Feed same phase prompt back
    → Output: {"decision":"block", "reason":SAME_PROMPT, "systemMessage":"..."}
```

### System Messages

The stop hook outputs character-themed status messages:

| Character | Example |
|-----------|---------|
| Bart | `🛹 Bart iteration 3 · Phase 2: Prank Call Moe's · <promise>FUZZING COMPLETE</promise> to advance` |
| Lisa | `🎷 Lisa iteration 5 · Phase 3: Saxophone Solo · <promise>IMPLEMENTATION COMPLETE</promise> to advance` |
| Homer | `🍩 Homer iteration 2 · Phase 4: Mmm... Donuts · <promise>DISTRACTION TESTED</promise> to advance` |
| Marge | `💙 Marge iteration 4 · Phase 1: Hmmmm... · <promise>INITIAL REVIEW COMPLETE</promise> to advance` |
| Ralph | `🔄 Ralph iteration 7 · To stop: <promise>DONE</promise>` |

## Phase Manifest Format

Each `phases/{character}.json`:

```json
{
  "character": "bart",
  "displayName": "Bart Simpson",
  "discipline": "Adversarial Red Team",
  "emoji": "🛹",
  "tagline": "Underachiever — and proud of it, man.",
  "phases": [
    {
      "number": 1,
      "name": "El Barto",
      "subtitle": "Reconnaissance",
      "promise": "RECON COMPLETE",
      "prompt": "You are running Phase 1 (El Barto — Reconnaissance) of the Bart Simpson Protocol.\n\nRead your skill file at: ${CLAUDE_PLUGIN_ROOT}/skills/bart-protocol/SKILL.md for full protocol context.\n\nYour job: Map the attack surface...\n\nTarget: {USER_PROMPT}\n\nWhen reconnaissance is complete, output: <promise>RECON COMPLETE</promise>"
    }
  ]
}
```

For Ralph, `phases` has one entry with `"promise": null` — the hook falls through to the user's `--completion-promise`.

## Command Interface

### Character Loop Commands

All 5 character commands follow the same template:

```
/{character}-loop PROMPT [--max-iterations N] [--completion-promise TEXT] [--start-phase N]
```

| Flag | Default | Description |
|------|---------|-------------|
| `PROMPT` | (required) | What to target |
| `--max-iterations` | 0 (unlimited) | Total iterations across all phases |
| `--completion-promise` | null | Final exit promise (overrides auto-exit after last phase) |
| `--start-phase` | 1 | Resume from a specific phase |

**Each command file:**
1. Instructs Claude to read the character's skill file for full protocol context
2. Calls `setup-loop.sh --character {name}` with all user arguments
3. Displays the initial prompt and phase information

### /cancel-simpsons

Checks for `.claude/simpsons-loop.local.md`, reports which character/phase/iteration was active, removes the state file.

### /simpsons-status

Reads the state file and displays:

```
🛹 Bart Simpson Protocol — Adversarial Red Team
Phase: 3/6 — "Skateboard Through the Mall" (Boundary Violation)
Iteration: 7 (total) · 2 (this phase)
Max iterations: 50
Started: 2026-02-22T18:30:00Z (12 minutes ago)
Target: Pen test the authentication API
```

### /simpsons-help

Explains all 5 characters, temporal ordering (Lisa → Ralph → Bart → Homer → Marge), usage examples, and links to protocol documentation.

## Skill Files

Each `skills/{character}-protocol/SKILL.md` provides Claude with deep methodology context. These are adapted from the existing protocol documents at `02_KNOWLEDGE/3_FRAMEWORKS/Simpsons_Development_Protocols/`. They include:

- Character essence and voice
- Full phase descriptions with actions, outputs, and "character energy" for each phase
- When to use the protocol
- How the character relates to the other Simpsons
- Concrete examples

The skill files are what make Claude actually *understand* the methodology. The phase JSON drives the mechanical loop; the skill drives the quality of the work within each phase.

## Conflict Prevention

Only one Simpsons loop can be active at a time. The setup script checks for an existing `.claude/simpsons-loop.local.md` and refuses to start if one exists:

```
❌ A Simpsons loop is already active!
   Character: Lisa (Phase 3: Saxophone Solo)
   Iteration: 5

   Run /cancel-simpsons to stop the current loop first.
```

The plugin also checks for `.claude/ralph-loop.local.md` (from the standalone ralph-loop plugin) and warns if both plugins are installed with active loops.

## Future: Pipeline Orchestration (v2)

A `/simpsons-pipeline` command that chains characters in sequence:

```
/simpsons-pipeline "Build the payment API" --characters lisa,ralph,bart,marge
```

This would run Lisa's full 6-phase spec loop, then Ralph's build loop, then Bart's red team loop, then Marge's review loop — each character's output becoming the next character's context. Deferred to v2.

## Design Decisions

1. **Shared stop hook over per-character hooks**: Claude Code runs all Stop hooks on every exit. One hook that branches on character is more efficient than 4-5 hooks where only 1 is active.
2. **Phase manifests in JSON over markdown**: Bash can parse JSON with `jq` reliably. Parsing phase prompts from markdown SKILL.md files would be fragile.
3. **Skills alongside phase manifests**: Phase JSONs drive the mechanical loop. Skills provide Claude with deep understanding. Both are needed — the JSON is for the hook, the SKILL.md is for Claude.
4. **Ralph ported, not wrapped**: Reimplement Ralph's behavior natively rather than depending on the ralph-loop plugin. One plugin, zero dependencies, consistent behavior.
5. **Two-level completion model**: Phase promises enable structured progression. Final promises enable user-defined exit criteria. Together they support both guided and open-ended workflows.
6. **Single state file**: One loop active at a time. Simpler than managing per-character state files. `/simpsons-status` always knows where to look.

## File Inventory

### Files to Create

| File | Purpose |
|------|---------|
| `.claude-plugin/plugin.json` | Plugin metadata (name, version, description) |
| `commands/bart-loop.md` | Start Bart adversarial loop |
| `commands/lisa-loop.md` | Start Lisa specification loop |
| `commands/homer-loop.md` | Start Homer resilience loop |
| `commands/marge-loop.md` | Start Marge governance loop |
| `commands/ralph-loop.md` | Start Ralph iteration loop |
| `commands/cancel-simpsons.md` | Cancel any active loop |
| `commands/simpsons-status.md` | Show current loop status |
| `commands/simpsons-help.md` | Plugin documentation |
| `hooks/hooks.json` | Stop hook registration |
| `hooks/stop-hook.sh` | Phase-aware shared stop hook |
| `scripts/setup-loop.sh` | Shared loop setup script |
| `phases/bart.json` | Bart's 6-phase manifest |
| `phases/lisa.json` | Lisa's 6-phase manifest |
| `phases/homer.json` | Homer's 6-phase manifest |
| `phases/marge.json` | Marge's 6-phase manifest |
| `phases/ralph.json` | Ralph's 1-phase manifest |
| `skills/bart-protocol/SKILL.md` | Full Bart protocol |
| `skills/lisa-protocol/SKILL.md` | Full Lisa protocol |
| `skills/homer-protocol/SKILL.md` | Full Homer protocol |
| `skills/marge-protocol/SKILL.md` | Full Marge protocol |
| `skills/ralph-protocol/SKILL.md` | Full Ralph protocol |
| `README.md` | Plugin documentation |
| `LICENSE` | MIT license |

**Total: 24 files**
