# Architecture

This project has no runtime application architecture — it's a documentation
and automation project. What follows is the *conceptual* architecture it
teaches, and the *file* architecture of the repo itself.

## Conceptual model: bare vs. working repositories

![The five stages a change moves through in Git: working directory, staging area, local repository, and remote repository](assets/stages-in-git.png)

Every file in a Git-managed project moves through these stages:

| Stage | Command that advances it | Where it lives |
|---|---|---|
| Working directory (untracked) | — | Local disk, outside Git's index |
| Working directory (tracked) | `git init` / `git clone` | Local disk, known to Git |
| Staging area | `git add` | `.git/index` |
| Local repository | `git commit` | `.git/objects` on your machine |
| Remote repository | `git push` | `.git/objects` on the remote |

Two repository *shapes* participate in this flow:

- **Working repository** (`git init`, no flags) — has a checked-out working
  tree. This is where you edit, stage, and commit. See
  [working-repo-setup.md](working-repo-setup.md).
- **Bare repository** (`git init --bare`) — has no working tree, only the
  `.git` internals. It exists purely to be pushed to / pulled from, which is
  why it's the natural choice for a shared or "central" repository. See
  [bare-repo-setup.md](bare-repo-setup.md).

## Lab topology

`scripts/setup-lab.sh` builds exactly this shape, entirely on the local
filesystem (no SSH/network required):

```
lab/
├── RemoteRepo.git/        bare repo — the shared "server"
├── LocalRepo_User1/       working repo — first collaborator
└── LocalRepo_User2/       working repo — second collaborator (clone of RemoteRepo.git)
```

Data flow during `setup-lab.sh`:

1. `RemoteRepo.git` is created bare and empty.
2. `LocalRepo_User1` is initialized, committed to, and pushed — `RemoteRepo.git`
   now has one commit (`Script1.txt`).
3. `LocalRepo_User2` is created by *cloning* `RemoteRepo.git` (so it starts
   from User1's commit), then commits and pushes its own change
   (`Script2.txt`).
4. `LocalRepo_User1` pulls — picking up User2's commit — closing the loop.

This mirrors real multi-developer collaboration through a shared remote
(e.g. a GitHub repo), just without any network hop: `origin` is a plain
filesystem path instead of an SSH/HTTPS URL. Swapping in a real remote
(a Windows machine reachable over SSH, or GitHub itself) requires no change
to the workflow — only to the remote URL, as covered in
[openssh-setup.md](openssh-setup.md).

## Repository layout

```
git-fundamentals-lab/
├── README.md                  Entry point: overview, quick start
├── LICENSE, CHANGELOG.md, CONTRIBUTING.md, CODE_OF_CONDUCT.md, SECURITY.md
├── .gitignore, .gitattributes, .editorconfig
├── .github/
│   └── workflows/
│       └── validate.yml        CI: shellcheck + full lab run, 3 OSes
├── scripts/
│   ├── setup-lab.sh            Bash: build the lab (Linux/macOS/Git Bash)
│   ├── teardown-lab.sh         Bash: safely remove a lab directory
│   ├── setup-lab.ps1           PowerShell equivalent of setup-lab.sh
│   └── teardown-lab.ps1        PowerShell equivalent of teardown-lab.sh
└── docs/
    ├── ARCHITECTURE.md         This file
    ├── USAGE.md                How to run the lab and interpret it
    ├── DEVELOPMENT.md          Contributing to this repo itself
    ├── EXAMPLES.md             Worked scenarios beyond the basic lab
    ├── bare-repo-setup.md      Manual walkthrough: server side
    ├── working-repo-setup.md   Manual walkthrough: client side
    ├── git-bash-installation.md
    ├── openssh-setup.md
    └── assets/
        ├── stages-in-git.png   Working dir -> staging -> local -> remote diagram
        └── demo.gif            Rendered terminal walkthrough (README hero image)
```

## Design decisions

- **Scripts default to a local filesystem remote, not SSH.** The original
  exercise this project is based on used a real SSH remote between two
  machines; the productized lab intentionally drops that dependency so
  anyone can run it with just Git installed, no second machine, no network
  config, no OpenSSH setup. SSH remains fully documented in
  [openssh-setup.md](openssh-setup.md) for when you *do* want a real
  client/server split.
- **Both Bash and PowerShell scripts are provided and kept in sync**, since
  the source material and target audience are Windows-first (Git Bash +
  PowerShell), while Bash keeps the lab runnable on macOS/Linux too.
- **`main` as the default branch**, set explicitly via
  `-c init.defaultBranch=main` in both scripts, rather than relying on the
  running machine's global Git config — so the lab's output is identical
  regardless of how the host machine is configured. (The original manual
  exercise predates this convention and used `master`; both are noted in
  the docs.)
- **CI runs the real thing, not just a linter.** `.github/workflows/validate.yml`
  runs `shellcheck`, then actually executes `setup-lab` → asserts both
  clones converged on the same commit → `teardown-lab`, on Ubuntu, macOS,
  and Windows (bash and PowerShell), plus negative tests for both safety
  guards. A change that breaks the lab fails CI even if the shell syntax is
  fine.
- **`docs/assets/demo.gif` is a rendered transcript, not a screen
  recording.** No terminal recorder (asciinema/vhs/ttyrec) was available
  when it was built, so it's drawn frame-by-frame from the actual command
  output captured while validating [EXAMPLES.md](EXAMPLES.md#example-1-a-rejected-push-and-how-to-resolve-it)
  — same commands, same output, different renderer.
- **Destructive operations are guarded.** `teardown-lab.sh`/`.ps1` refuse to
  `rm -rf` a directory unless it structurally looks like a lab
  (`RemoteRepo.git` + `LocalRepo_User1` present), so a typo in the target
  path can't delete unrelated data.
