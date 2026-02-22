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
   - Extract: `character`, `phase`, `phase_name`, `iteration`, `total_phases` from the YAML frontmatter
   - Remove the file using Bash: `rm .claude/simpsons-loop.local.md`
   - Report using the character's emoji:
     - bart: skateboard, lisa: saxophone, homer: donut, marge: blue heart, ralph: arrows
   - Format: "Cancelled {emoji} {displayName} loop (Phase {phase}/{total_phases}: {phase_name}, iteration {iteration})"
