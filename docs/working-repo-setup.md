# Creating a working repository (the "client" side)

A **working repository** (a normal, non-bare repo) is where you actually edit
files, stage changes, and commit — the counterpart to the bare repository in
[bare-repo-setup.md](bare-repo-setup.md). This guide walks through creating
one and connecting it to a shared bare repository; `scripts/setup-lab.sh`
automates the same steps for two simulated users.

## Steps

1. **Create a folder for the working repository**, e.g. `LocalRepo_User1`.

2. **Open a shell in that folder** (Git Bash: right-click → **Git Bash Here**).

3. **Initialize it:**

   ```bash
   git init
   ```

   Git creates a `.git` folder inside `LocalRepo_User1` — this is what makes it a
   working repository rather than a plain folder.

4. **Configure identity and remote:**

   ```bash
   # Set your commit identity
   git config user.email "User1@Email.com"

   # Point at the shared bare repository
   git remote add origin User@IpAddress:FolderPath

   # If the remote is a Windows machine reached via SSH, the transport
   # commands need to run through PowerShell rather than a POSIX shell:
   git config --local remote.origin.receivepack "powershell git-receive-pack"
   git config --local remote.origin.uploadpack "powershell git-upload-pack"
   ```

5. **Add files, then stage them:**

   ```bash
   git add .
   ```

6. **Commit:**

   ```bash
   git commit -m "This is the 1st commit adding <folder/feature>"
   ```

7. **Push to the remote:**

   ```bash
   git push origin master   # older Git default; the lab scripts use `main` — see ARCHITECTURE.md
   ```

8. **Verify on the server.** On the machine hosting the bare repository:

   ```bash
   git log
   ```

   You'll see the commit message and details. You won't see any *files*
   change inside the bare repo's folder — that's expected. A bare repository
   only stores commit history and object data, not a checked-out working
   tree.

## Try it hands-on

```bash
./scripts/setup-lab.sh
```

builds two of these (`LocalRepo_User1`, `LocalRepo_User2`) pointed at a
shared bare repo, and drives them through the full add → commit → push →
clone → push → pull cycle automatically — see
[EXAMPLES.md](EXAMPLES.md) for the walkthrough of what it does and why.

## See also

- [bare-repo-setup.md](bare-repo-setup.md) — the server side of this workflow
- [ARCHITECTURE.md](ARCHITECTURE.md) — how bare and working repos relate
