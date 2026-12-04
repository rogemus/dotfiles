---
description: Format PR links as a Slack message
argument-hint: [PR urls, or leave empty to use PRs from this conversation]
---

Output a Slack-ready message listing pull requests: `$ARGUMENTS` (if empty, use the PRs created or discussed in this conversation).

Format, one block per PR, blank line between blocks:

```
:pull-request-open: :<type-emoji>:  <short human title>
<PR url>
```

Rules:

- Title: the PR title without the conventional-commit prefix and ticket ID, sentence case (e.g. `feat: add menu NOISSUE` -> `Add menu`). Add the repo name if PRs span several repos.
- Type emoji from the prefix: `feat` -> `:feature:`, `test` -> `:playwright:`, `fix` -> `:bug:`, `chore` -> `:broom:`, `docs` -> `:docs:`, other -> `:feature:`.
- Use `gh pr view <url> --json title` to get missing titles.
- Print the message in a single fenced code block so it can be copied as is. No extra commentary.
