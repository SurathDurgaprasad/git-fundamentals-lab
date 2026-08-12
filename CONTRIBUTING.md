# Contributing

Thanks for considering a contribution to Git Fundamentals Lab. This is a small,
focused teaching project, so the bar for contributing is intentionally low.

## Ways to contribute

- **Fix inaccuracies** — a command that no longer works on current Git, a step
  that's out of date on current Windows builds, a broken link.
- **Improve clarity** — reword a confusing step, add a missing explanation.
- **Add scenarios** — a new `docs/EXAMPLES.md` walkthrough (e.g. resolving a
  push conflict between the two lab users, tagging a release, rebasing).
- **Extend platform coverage** — e.g. a macOS/Linux equivalent of the OpenSSH
  setup guide.

## Before you open a pull request

1. If you're proposing a nontrivial change (new script behavior, restructured
   docs), open an issue first to discuss the approach.
2. Run the lab scripts locally and confirm they still complete successfully:
   ```bash
   ./scripts/setup-lab.sh /tmp/git-lab-check
   ./scripts/teardown-lab.sh /tmp/git-lab-check
   ```
3. Keep documentation and scripts in sync — if you change a step in
   `scripts/setup-lab.sh`, update `scripts/setup-lab.ps1` and the
   corresponding walkthrough in `docs/` at the same time.
4. Use clear, imperative commit messages (e.g. `Fix branch name in teardown guard`).

## Style

- Shell scripts: `set -euo pipefail`, quote variables, keep steps small and
  labeled (see `scripts/setup-lab.sh` for the pattern).
- Markdown: one sentence per line is not required, but keep lines reasonably
  short and headings sentence-case.
- No secrets, real hostnames, internal IP addresses, or personal usernames in
  examples — see [SECURITY.md](SECURITY.md).

## Reporting issues

Open a GitHub issue with:

- what you ran (OS, Git version, shell)
- what you expected
- what actually happened (full output, if a script failed)
