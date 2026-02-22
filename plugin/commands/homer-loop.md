---
description: "Start Homer Simpson incident response loop — 6-phase production resilience protocol"
argument-hint: "PROMPT [--max-iterations N] [--completion-promise TEXT] [--start-phase N]"
allowed-tools: ["Bash(${CLAUDE_PLUGIN_ROOT}/scripts/setup-loop.sh:*)", "Read", "Write", "Edit", "Bash", "Glob", "Grep", "WebSearch", "WebFetch", "Task"]
hide-from-slash-command-tool: "true"
---

# Homer Loop — Incident Response & Production Resilience

Read the Homer Simpson Protocol skill for full methodology context:

```!
cat "${CLAUDE_PLUGIN_ROOT}/skills/homer-protocol/SKILL.md"
```

Execute the setup script to initialize the Homer loop:

```!
"${CLAUDE_PLUGIN_ROOT}/scripts/setup-loop.sh" --character homer $ARGUMENTS
```

You are now running the Homer Simpson Protocol. Work through each phase as instructed. Your previous work persists in files and git history between iterations.

CRITICAL RULES:
- Only output <promise>PHASE_NAME</promise> when the phase is genuinely complete
- Do not output false promises to skip phases or escape the loop
- Read files from previous iterations to build on your work
- Each phase builds on the output of previous phases
