# Creating a bare repository (the "server" side)

A **bare repository** has no working directory — only Git's internal data
(objects, refs, config). You can't edit files in it directly; it exists to be
pushed to and pulled from, which is exactly what makes it suitable as a
shared/central repository. This guide walks through creating one manually;
`scripts/setup-lab.sh` automates the same steps as step 1 of the lab.

## Steps

1. **Create a folder with a `.git` extension.**
   On the machine that will host the shared repository, create a new folder
   named with a `.git` suffix — e.g. `RemoteRepo.git`. This folder becomes
   the repository's root.

2. **Open a shell in that folder.**
   In Git Bash: right-click inside the folder and choose **Git Bash Here**.

3. **Initialize it as bare:**

   ```bash
   git init --bare
   ```

   This creates a bare Git repository — version-control data only, no
   working tree.

4. **Inspect what was created.** A bare repo contains, among others:

   | Path | Purpose |
   |---|---|
   | `HEAD` | Pointer to the currently checked-out branch |
   | `config` | Repository configuration |
   | `description` | Free-text repository description |
   | `objects/` | Compressed storage for all commits, trees, and blobs |
   | `refs/` | References to commits, branches, and tags |
   | `hooks/` | Sample/custom server-side hook scripts |
   | `info/` | Global repository metadata (e.g. `exclude` patterns) |

5. **(Optional) Configure remote access.** If other machines need to push to
   this repository, set up SSH (see [openssh-setup.md](openssh-setup.md)) or
   another transport, with appropriate authentication and permissions.

6. **Use it as a remote from a client repository:**

   ```bash
   # from a working repository
   git remote add origin username@server:/path/to/RemoteRepo.git
   git push origin master   # older Git default; the lab scripts use `main` — see ARCHITECTURE.md
   ```

Your team can now collaborate by pushing to and pulling from this central
repository.

## Try it hands-on

Rather than repeating these steps by hand, run:

```bash
./scripts/setup-lab.sh
```

which creates `lab/RemoteRepo.git` as a bare repo exactly this way, then
continues on to the client-side steps in
[working-repo-setup.md](working-repo-setup.md).

## See also

- [working-repo-setup.md](working-repo-setup.md) — the client side of this workflow
- [ARCHITECTURE.md](ARCHITECTURE.md) — how bare and working repos relate
