---
name: changelog-generator
description: Add a valid Home Assistant add-on changelog entry
disable-model-invocation: true
---

Add a changelog entry to the requested Home Assistant add-on:

- Locate the add-on directory and its `CHANGELOG.md`.
- Read the add-on version from that directory's `config.json`. Do not change the version or other files.
- Use the current date in `YYYY-MM-DD` format.
- Add the new entry at the beginning of `CHANGELOG.md` using this format:

```markdown
## <version from config.json> (<current date>)
- <concise change>
```

- Include one bullet per user-provided change. Use relevant changes from the current worktree only when the user has asked to summarize those changes.
- Do not invent changes, claim unverified behavior, or add generic filler. Ask for the change details if none are available.
- Preserve all existing entries and their text, with a blank line between entries. If `CHANGELOG.md` is empty, create it with the new entry.
- Keep the heading version identical to `config.json`; do not bump versions as part of this task.