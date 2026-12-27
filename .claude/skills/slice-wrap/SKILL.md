---
name: slice-wrap
description: Close a coding session on this game. Use when a slice or fix is finished, or when the owner says "wrap" or "wrap up". Checks the work and reports it in four lines.
---

# Slice wrap

1. Run `git status --short`, then `git fetch -q origin main && git diff --stat $(git merge-base origin/main HEAD)`. This counts committed work too.
2. Run the commands under Verify in `CLAUDE.md`. Skip any that passed after the last change to a file. Keep only the last lines of the output.
3. If the save's shape changed, check that `save_version` went up and that a test loads an older save.
4. Don't edit `ROADMAP.md`, and don't start fixing or adding anything. A failure goes in the Verified line.

Then output only this, one line each, with nothing before or after it:

```text
Changed: <what the player can do now, and the main files>
Save / Version: <"unchanged", or save_version N to N+1 with its migration and test>
Verified: <each check and its result; what was not checked, such as a real iPad>
Next: <the one next step, and anything the next session must know>
```

If there is a pull request, put the same four lines at the top of its description, under any attribution lines, so the next session can find them.
