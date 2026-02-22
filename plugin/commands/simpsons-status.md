---
description: "Show current Simpsons development loop status"
allowed-tools: ["Read(.claude/simpsons-loop.local.md)", "Bash(test -f .claude/simpsons-loop.local.md:*)", "Read(${CLAUDE_PLUGIN_ROOT}/phases/*:*)"]
---

# Simpsons Loop Status

Check the status of any active Simpsons development loop:

1. Check if `.claude/simpsons-loop.local.md` exists using Bash: `test -f .claude/simpsons-loop.local.md && echo "EXISTS" || echo "NOT_FOUND"`

2. **If NOT_FOUND**: Say "No active Simpsons loop."

3. **If EXISTS**:
   - Read `.claude/simpsons-loop.local.md`
   - Extract all YAML frontmatter fields
   - Look up the discipline and subtitle from the phase manifest at `${CLAUDE_PLUGIN_ROOT}/phases/{character}.json`
   - Display a formatted status block:

```
{emoji} {displayName} Protocol — {discipline}
Phase: {phase}/{total_phases} — "{phase_name}" ({subtitle})
Iteration: {iteration} (total) | {phase_iteration} (this phase)
Max iterations: {max_iterations or "unlimited"}
Started: {started_at}
Target: {first line of prompt body}
```

Use these emoji mappings: bart=skateboard, lisa=saxophone, homer=donut, marge=blue heart, ralph=arrows.
