# Git Fundamentals Lab

[![Validate](https://github.com/SurathDurgaprasad/git-fundamentals-lab/actions/workflows/validate.yml/badge.svg)](https://github.com/SurathDurgaprasad/git-fundamentals-lab/actions/workflows/validate.yml)

A hands-on, scripted lab for learning how Git actually moves data between a
**bare (remote) repository** and **working (client) repositories** — plus
the setup guides (Git Bash, OpenSSH) needed to run the same workflow across
real machines.

Run one script, get a fully populated two-user Git collaboration scenario on
your own machine in seconds — no server, account, or network required.

![Demo: setup-lab.sh building the lab, then a rejected push, a merge conflict, and its resolution](docs/assets/demo.gif)

## What you'll learn

- **Bare vs. working repositories** — what a bare repo actually is and why it's the right shape for a shared remote
- **Remote-tracking branches** — how `origin/main` relates to your local `main`
- **The push/pull workflow** — `add` → `commit` → `push`, and `fetch`/`pull` on the other side
- **Multi-user collaboration** — two independent clones converging on the same history through a shared remote
- **Merge conflicts** — reproducing a real rejected push, then a real conflict, end to end
- **Conflict resolution** — reading conflict markers and committing a clean merge

## Why this exists

Most Git tutorials either wave their hands at "the remote" or require you to
already have a GitHub account and a second machine to see multi-user
collaboration for real. This project does neither: it builds an actual bare
repository and two independent working repositories on your local
filesystem, drives them through a real push/clone/push/pull cycle, and
documents every command it ran — so you can inspect exactly what happened,
then repeat any part of it by hand.

It started as a personal set of setup notes (bare repo creation, working
repo creation, Git Bash install, OpenSSH install) and a one-off manual
two-user exercise; this repository turns that into a reproducible,
documented, runnable teaching tool.

## Key features

- **One-command lab**: `./scripts/setup-lab.sh` builds a bare repo and two
  client repos and drives them through init → add → commit → push → clone →
  push → pull, printing every command and the resulting commit graph.
- **Cross-platform**: Bash scripts (Linux/macOS/Git Bash) and PowerShell
  equivalents, kept behaviorally identical.
- **Idempotent and safe**: refuses to overwrite an existing lab directory;
  teardown refuses to delete anything that doesn't look like a lab it
  created.
- **No network, no accounts**: the "remote" is a local bare repo, so there's
  nothing to sign up for and nothing that reaches the internet.
- **Full manual walkthroughs**, for when you want to type the commands
  yourself instead of running the script — see [docs/](docs/).
- **A real SSH path is documented too**, for when you want to split the bare
  repo onto an actual second machine — see
  [docs/openssh-setup.md](docs/openssh-setup.md).

## Architecture summary

```
lab/
├── RemoteRepo.git/     bare repo — shared "server"
├── LocalRepo_User1/    working repo — first collaborator
└── LocalRepo_User2/    working repo — second collaborator (cloned from RemoteRepo.git)
```

A bare repository holds only Git's internal object/ref data — no checked-out
files — which is what makes it safe to `push`/`pull` against from multiple
clients simultaneously. Full explanation, diagram, and design rationale in
[docs/ARCHITECTURE.md](docs/ARCHITECTURE.md).

## Project structure

```
git-fundamentals-lab/
├── scripts/            setup-lab / teardown-lab, Bash + PowerShell
├── docs/                ARCHITECTURE, USAGE, DEVELOPMENT, EXAMPLES,
│                         plus the four setup walkthroughs and assets/
├── .github/workflows/    validate.yml (CI)
├── README.md, LICENSE, CHANGELOG.md, CONTRIBUTING.md,
│   CODE_OF_CONDUCT.md, SECURITY.md
└── .gitignore, .gitattributes, .editorconfig
```

Full breakdown, including what each file is for, in
[docs/ARCHITECTURE.md](docs/ARCHITECTURE.md#repository-layout).

## Cross-platform support

| Platform | Shell | Script |
|---|---|---|
| Linux | Bash | `scripts/setup-lab.sh` / `scripts/teardown-lab.sh` |
| macOS | Bash | `scripts/setup-lab.sh` / `scripts/teardown-lab.sh` |
| Windows (Git Bash) | Bash | `scripts/setup-lab.sh` / `scripts/teardown-lab.sh` |
| Windows (native) | PowerShell | `scripts/setup-lab.ps1` / `scripts/teardown-lab.ps1` |

Both implementations are exercised on every commit — see
[CI validation](#development-setup-and-testing) below — and produce the same
lab layout, commit history, and safety-guard behavior.

## Installation

Requires only Git (any reasonably current version).

- **Windows**: see [docs/git-bash-installation.md](docs/git-bash-installation.md),
  or if you already have Git, you're done.
- **macOS/Linux**: install Git via your package manager (`brew install git`,
  `apt install git`, etc.).

Then clone this repository:

```bash
git clone https://github.com/SurathDurgaprasad/git-fundamentals-lab.git
cd git-fundamentals-lab
```

No other dependencies, package manager, or build step — the scripts are
plain Bash/PowerShell and the docs are plain Markdown.

## Quick start

```bash
./scripts/setup-lab.sh
```

```
==> 1. Creating the bare 'remote' repository (RemoteRepo.git)
==> 2. User1: creating a working repository and publishing the first commit
==> 3. User2: cloning the remote and contributing a second commit
==> 4. User1: pulling User2's change to complete the collaboration loop
==> 5. Lab ready. History as seen from each clone:

LocalRepo_User1:
* 76c3512 (HEAD -> main, origin/main) 2nd commit from LocalRepo_User2: add Script2.txt
* 262c11b 1st commit from LocalRepo_User1: add Script1.txt
...
```

On Windows without Git Bash:

```powershell
.\scripts\setup-lab.ps1
```

Explore the result (`cd lab`), then clean up:

```bash
./scripts/teardown-lab.sh
```

## Example workflow

The scenario in the demo GIF above, condensed — a real rejected push and a
real merge conflict, not a simulated one:

```bash
# User1 pushes a change
cd lab/LocalRepo_User1 && echo "User1 edit" >> Script1.txt
git commit -am "User1: edit Script1.txt" && git push origin main

# User2 edits the same line and tries to push without syncing first
cd ../LocalRepo_User2 && echo "User2 edit" >> Script1.txt
git commit -am "User2: conflicting edit" && git push origin main
# ! [rejected]  main -> main (fetch first)

# Resolve it the standard way
git pull origin main
# CONFLICT (content): Merge conflict in Script1.txt
#   ...edit the file to remove the <<<<<<< / ======= / >>>>>>> markers...
git add Script1.txt && git commit && git push origin main
```

Full transcript with real captured output in
[docs/EXAMPLES.md](docs/EXAMPLES.md#example-1-a-rejected-push-and-how-to-resolve-it).

## Usage examples

```bash
# Custom location
./scripts/setup-lab.sh /tmp/my-git-lab
./scripts/teardown-lab.sh /tmp/my-git-lab

# Inspect the bare repo directly
git --git-dir=lab/RemoteRepo.git log --oneline

# Compare what each simulated user sees
git -C lab/LocalRepo_User1 log --oneline
git -C lab/LocalRepo_User2 log --oneline
```

More worked scenarios (a real merge conflict, branching through the shared
remote, inspecting object storage) with real captured output are in
[docs/EXAMPLES.md](docs/EXAMPLES.md).

## Configuration

The scripts take one positional argument (`TargetDir` in PowerShell), the
lab's target directory, defaulting to `./lab`. Everything else (branch name
`main`, the two simulated users' names/emails) is defined as a variable near
the top of `scripts/setup-lab.sh` / `scripts/setup-lab.ps1` for easy editing;
there's no external config file since there's nothing environment-specific
to configure.

## Docker

Not applicable — there's no service or dependency tree to containerize. The
scripts only need a local Git installation and write to a directory you
specify.

## Development setup and testing

See [docs/DEVELOPMENT.md](docs/DEVELOPMENT.md) for local setup, how to
validate changes to the scripts (there's no test framework — the scripts
validate themselves by running end to end), and the release process.

Every push and pull request runs [`.github/workflows/validate.yml`](.github/workflows/validate.yml):
`shellcheck` against `scripts/*.sh`, plus a full `setup-lab` → assert
convergence → `teardown-lab` run on Ubuntu, macOS, and Windows (bash and
PowerShell), including the re-run and non-lab-directory safety guards.

## Troubleshooting

| Symptom | Cause | Fix |
|---|---|---|
| `error: 'lab' already exists` | A previous lab wasn't torn down | `./scripts/teardown-lab.sh` first, or pass a different target dir |
| `git: command not found` | Git isn't installed / not on PATH | See [docs/git-bash-installation.md](docs/git-bash-installation.md) |
| `! [rejected] main -> main (fetch first)` | Two users pushed without syncing | Expected — see [docs/EXAMPLES.md](docs/EXAMPLES.md#example-1-a-rejected-push-and-how-to-resolve-it) |
| `teardown-lab.sh` refuses to delete a directory | It doesn't contain `RemoteRepo.git` + `LocalRepo_User1` | Intentional safety guard — verify the path, or `rm -rf` manually if you're sure |
| `LF will be replaced by CRLF` warning | Git's line-ending normalization on Windows | Harmless; safe to ignore for this lab |

## Roadmap

- [ ] Add a scripted merge-conflict scenario as a third setup-script mode
      (currently manual, see [docs/EXAMPLES.md](docs/EXAMPLES.md))
- [ ] macOS/Linux equivalent of the OpenSSH setup guide
- [ ] Optional third simulated user to demonstrate diverged-branch scenarios

## Contributing

Contributions are welcome — see [CONTRIBUTING.md](CONTRIBUTING.md) for the
workflow and [CODE_OF_CONDUCT.md](CODE_OF_CONDUCT.md) for expected conduct.

## Security

No secrets or credentials are used by this repo's own scripts. If you follow
the OpenSSH guide, see [SECURITY.md](SECURITY.md) for key-handling guidance.

## License

[MIT](LICENSE)
