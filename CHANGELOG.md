# Changelog

All notable changes to this project are documented in this file.
The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project uses [Semantic Versioning](https://semver.org/).

## [1.0.0] - 2026-08-12

First stable release. Productized from a personal set of Git/SSH setup notes
and a manual two-user bare-repository exercise into a reproducible,
documented, CI-validated teaching lab.

### Added

- `scripts/setup-lab.sh` / `scripts/setup-lab.ps1` — reproducible, idempotent
  lab that builds a bare "remote" repo plus two client working repos and
  walks through init → add → commit → push → clone → push → pull.
- `scripts/teardown-lab.sh` / `scripts/teardown-lab.ps1` — safe cleanup with
  a guard against deleting non-lab directories.
- `docs/` — architecture, usage, development, and examples guides, plus
  standalone walkthroughs for bare-repo setup, working-repo setup, Git Bash
  installation, and OpenSSH setup.
- `docs/assets/demo.gif` — rendered terminal walkthrough (setup, rejected
  push, conflict, resolution) built from real captured command output,
  embedded at the top of the README.
- `.github/workflows/validate.yml` — CI: shellcheck, plus a full
  setup → assert-convergence → teardown run on Ubuntu, macOS, and Windows
  (bash and PowerShell), including negative tests for both safety guards.
- Standard open-source project files: `LICENSE` (MIT), `CONTRIBUTING.md`,
  `CODE_OF_CONDUCT.md`, `SECURITY.md`, `.editorconfig`, `.gitattributes`,
  `.gitignore`.

### Validated

- `shellcheck` (0.11.0) against both `.sh` scripts: 0 issues.
- `PSScriptAnalyzer` (1.25.0) against both `.ps1` scripts: 0 issues.
- Full workflow (setup → push → push → pull → conflict → resolve →
  teardown) executed end to end on both the bash and PowerShell
  implementations, from a clean state, with real output captured into
  `docs/EXAMPLES.md`.
- Every relative Markdown link and heading anchor across `README.md` and
  `docs/*.md` resolves.
