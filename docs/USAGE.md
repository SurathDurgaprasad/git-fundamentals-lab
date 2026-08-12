# Usage

## Running the lab

```bash
# Bash / Git Bash / macOS / Linux
./scripts/setup-lab.sh            # creates ./lab
./scripts/setup-lab.sh /tmp/mylab # or a custom path
```

```powershell
# Native PowerShell (no Git Bash required)
.\scripts\setup-lab.ps1
.\scripts\setup-lab.ps1 -TargetDir C:\temp\mylab
```

Both scripts print each Git command as they run it, then finish by printing
`git log --oneline --graph` from each user's clone so you can see the two
commit histories converge.

### Tearing down

```bash
./scripts/teardown-lab.sh            # removes ./lab
./scripts/teardown-lab.sh /tmp/mylab
```

```powershell
.\scripts\teardown-lab.ps1
.\scripts\teardown-lab.ps1 -TargetDir C:\temp\mylab
```

Teardown refuses to run on a directory that doesn't look like a lab (see
[ARCHITECTURE.md](ARCHITECTURE.md#design-decisions)), so it's safe to run
against a path even if you're not sure what's in it — it will simply refuse
and tell you why, rather than deleting it.

## Inspecting the lab after it's built

```bash
cd lab

# See the bare repo has no working tree, only Git internals:
ls RemoteRepo.git

# See both users' commits are present in the bare repo:
git --git-dir=RemoteRepo.git log --oneline

# Compare each user's local view:
git -C LocalRepo_User1 log --oneline
git -C LocalRepo_User2 log --oneline
```

## Common workflows to practice manually against the lab

Once `setup-lab.sh` has run, the `lab/` directory is a completely normal set
of Git repositories — use it to practice anything you'd do against a real
remote:

- **Make a conflicting change:** edit `Script1.txt` in both
  `LocalRepo_User1` and `LocalRepo_User2`, commit both, push one, then try
  to push the other — observe the rejected push and resolve it with
  `git pull --rebase` or a merge.
- **Branch and merge:** `git checkout -b feature/x` in one user's repo, add
  a commit, push the branch, then merge it via a second clone.
- **Inspect object storage:** `git cat-file -p <hash>` inside
  `RemoteRepo.git` to see that a bare repo stores the exact same object
  graph as a working repo, just without a checkout.

See [EXAMPLES.md](EXAMPLES.md) for a couple of these worked end-to-end.

## Doing it by hand instead

If you want to follow the original manual steps (useful for learning what
the scripts are automating), see:

- [git-bash-installation.md](git-bash-installation.md) — install Git first, if needed
- [bare-repo-setup.md](bare-repo-setup.md) — create the bare "remote" repo
- [working-repo-setup.md](working-repo-setup.md) — create a working repo and connect it
- [openssh-setup.md](openssh-setup.md) — only if splitting the remote onto a real second machine
