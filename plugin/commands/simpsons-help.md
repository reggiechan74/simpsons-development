---
description: "Explain Simpsons Development plugin and available commands"
---

# Simpsons Development Plugin Help

Please explain the following to the user:

## What is Simpsons Development?

Five Simpsons-themed self-referential development loops, each implementing a distinct software engineering discipline as a multi-phase protocol. Built on the Ralph Loop architecture (Geoffrey Huntley's iterative development technique), extended with **phase-aware stop hooks** that automatically advance through protocol phases.

**Core concept:** Each character represents a different development methodology. Claude receives a prompt, works through structured phases, and the stop hook auto-advances to the next phase when a phase promise is detected — or re-feeds the same prompt for another iteration.

## The Characters

| Character | Command | Discipline | Phases | When to Use |
|-----------|---------|-----------|--------|-------------|
| Lisa | `/lisa-loop` | Specification-First Development | 6 | BEFORE building — define specs, docs, proof of correctness |
| Ralph | `/ralph-loop` | Iterative Development | 1 | DURING building — naive iteration until done |
| Bart | `/bart-loop` | Adversarial Red Team | 6 | AFTER building — pen test, fuzz, break boundaries |
| Homer | `/homer-loop` | Incident Response & Resilience | 6 | POST-DEPLOY — chaos monkey, production hardening |
| Marge | `/marge-loop` | Quality Governance & Maintenance | 6 | ALWAYS — code review, quality gates, tech debt |

### Temporal Ordering

```
BEFORE --> DURING --> AFTER --> ALWAYS
Lisa       Ralph      Bart      Marge
                        |
                        v
                      Homer
```

- **Lisa** defines what "correct" means (specifications, formal proofs)
- **Ralph** builds it through persistent iteration
- **Bart** tries to break it (adversarial testing, fuzzing, boundary violation)
- **Homer** tests if it survives operator failure (chaos engineering, incident response)
- **Marge** runs continuously (code review, quality gates, tech debt management)

## Usage

### Starting a Loop

```
/bart-loop Pen test the authentication API
/lisa-loop --max-iterations 30 Design a rate limiter
/homer-loop --start-phase 3 Test the payment service
/marge-loop --completion-promise "REVIEW APPROVED" Review PR 42
/ralph-loop --completion-promise "DONE" Build the CLI tool
```

### Options

- `--max-iterations N` — Maximum total iterations across all phases (default: unlimited)
- `--completion-promise TEXT` — Final exit promise (loop won't exit until this is detected after the last phase)
- `--start-phase N` — Start from phase N instead of 1 (for resuming interrupted work)

### Other Commands

- `/cancel-simpsons` — Cancel the active Simpsons loop
- `/simpsons-status` — Show current character, phase, and iteration
- `/simpsons-help` — Show this help message

## How Phase Advancement Works

Each phase has a **phase promise** — a specific text string that signals phase completion:

1. Claude works on the current phase
2. When genuinely complete, Claude outputs `<promise>PHASE_PROMISE</promise>`
3. The stop hook detects the promise and advances to the next phase
4. Claude receives the next phase's prompt with its own instructions
5. After the final phase, the loop exits (or continues if a completion promise is set)

**Example (Bart):**
- Phase 1 (El Barto): Reconnaissance → `<promise>RECON COMPLETE</promise>`
- Phase 2 (Prank Call Moe's): Fuzzing → `<promise>FUZZING COMPLETE</promise>`
- Phase 3 (Skateboard): Boundary Violation → `<promise>BOUNDARIES VIOLATED</promise>`
- Phase 4 (Ay Caramba!): Impact Assessment → `<promise>IMPACT ASSESSED</promise>`
- Phase 5 (Chalkboard): Documentation → `<promise>CHALKBOARD WRITTEN</promise>`
- Phase 6 (Don't Have a Cow): Triage & Fix → `<promise>BART DONE</promise>`

## Completion Promises

Two levels of completion:

1. **Phase promises** — auto-advance to the next phase (defined in the protocol)
2. **Completion promise** (`--completion-promise`) — user-defined, loop won't exit until detected after the final phase

If no `--completion-promise` is provided, the loop exits automatically after the last phase completes.

## Relationship to ralph-loop

This plugin extends the original `ralph-loop` plugin architecture with multi-phase support. Ralph remains fully backward-compatible — a single-phase loop with no phase promises, identical to the original. The other four characters add structured phases on top of the same stop-hook mechanism.
