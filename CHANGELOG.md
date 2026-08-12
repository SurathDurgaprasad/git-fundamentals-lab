# Changelog

All notable changes to this project are documented in this file.
The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project uses [Semantic Versioning](https://semver.org/).

## [0.1.0] - 2026-08-12

### Added

- Initial public release: productized from a personal set of Git/SSH setup
  notes and a manual two-user bare-repository exercise.
- `scripts/setup-lab.sh` / `scripts/setup-lab.ps1` — reproducible, idempotent
  lab that builds a bare "remote" repo plus two client working repos and
  walks through init → add → commit → push → clone → push → pull.
- `scripts/teardown-lab.sh` / `scripts/teardown-lab.ps1` — safe cleanup with
  a guard against deleting non-lab directories.
- `docs/` — architecture, usage, development, and examples guides, plus
  standalone walkthroughs for bare-repo setup, working-repo setup, Git Bash
  installation, and OpenSSH setup, rewritten from the original documents.
- Standard open-source project files: `LICENSE` (MIT), `CONTRIBUTING.md`,
  `CODE_OF_CONDUCT.md`, `SECURITY.md`, `.editorconfig`, `.gitignore`.
