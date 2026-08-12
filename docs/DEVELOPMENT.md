# Development

This covers working on the repository itself (its scripts and docs), not
using the lab it produces — see [USAGE.md](USAGE.md) for that.

## Project structure

See [ARCHITECTURE.md](ARCHITECTURE.md#repository-layout).

## Local setup

No dependencies beyond Git itself and a POSIX shell (Git Bash on Windows)
or PowerShell:

```bash
git --version   # any reasonably current Git works; developed against 2.4x
```

There is no package manager, build step, or compiled artifact — the
"source" is the shell/PowerShell scripts and Markdown docs themselves.

## Testing changes

There's no test framework; the scripts are the tests. Before opening a pull
request, run both the Bash and PowerShell versions end to end:

```bash
./scripts/setup-lab.sh /tmp/git-lab-check && ./scripts/teardown-lab.sh /tmp/git-lab-check
```

```powershell
.\scripts\setup-lab.ps1 -TargetDir C:\temp\git-lab-check
.\scripts\teardown-lab.ps1 -TargetDir C:\temp\git-lab-check
```

Both should complete without error and print two commit histories that
converge on the same two commits. Also exercise the safety guards:

```bash
# Should refuse (dir already exists):
./scripts/setup-lab.sh /tmp/git-lab-check
# Should refuse (doesn't look like a lab dir):
mkdir /tmp/not-a-lab && ./scripts/teardown-lab.sh /tmp/not-a-lab
```

## Continuous integration

[`.github/workflows/validate.yml`](../.github/workflows/validate.yml) runs on
every push and pull request:

- `shellcheck` against everything in `scripts/*.sh`
- `setup-lab` → assert both clones converged on the same commit →
  `teardown-lab`, on Ubuntu, macOS, and Windows (bash *and* PowerShell)
- The re-run guard (refuses an existing target dir) and the teardown guard
  (refuses a non-lab dir), asserted to actually fail as designed

Run the same checks locally before pushing — see the Testing section below;
CI runs literally the same commands, just on three OSes.

## Debugging a failed script run

- Scripts use `set -euo pipefail` (Bash) / `$ErrorActionPreference = "Stop"`
  (PowerShell), so they stop at the first failing command rather than
  continuing in a broken state.
- Re-run with `bash -x scripts/setup-lab.sh` to see every command as it
  executes, including variable expansion.
- Most failures are one of: `git` not on `PATH`, the target directory
  already existing, or (rarely) filesystem permissions on the target path.

## Keeping docs and scripts in sync

If you change a step in `scripts/setup-lab.sh`:

1. Make the equivalent change in `scripts/setup-lab.ps1`.
2. Update the relevant walkthrough doc (`bare-repo-setup.md` /
   `working-repo-setup.md`) if the manual steps changed too.
3. Re-run the validation commands above.

## Release process

This project uses [Keep a Changelog](https://keepachangelog.com/) and
[SemVer](https://semver.org/):

1. Add an entry under a new version heading in [CHANGELOG.md](../CHANGELOG.md).
2. Tag the release: `git tag -a vX.Y.Z -m "vX.Y.Z"`.
3. Push the tag: `git push origin vX.Y.Z`.
4. Create a GitHub Release from the tag, using the changelog entry as notes.
