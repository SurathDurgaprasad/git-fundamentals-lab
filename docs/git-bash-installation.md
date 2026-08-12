# Installing Git Bash for Windows

Everything else in this repository assumes you have Git (and Git Bash) on
Windows. If you're on macOS or Linux, your package manager's `git` is
sufficient and you can skip to [bare-repo-setup.md](bare-repo-setup.md).

## Install

1. Download the installer from [git-scm.com/downloads](https://git-scm.com/downloads).
2. Run the downloaded file and click **Next** through the installation
   wizard, keeping the default options.
3. Click **Finish** once installation completes.
4. Confirm the install by right-clicking anywhere in File Explorer — you
   should see **Git Bash Here** / **Git GUI Here** in the context menu.

## Add Git to your PATH (if it isn't already)

The installer normally does this for you, but if `git` isn't recognized from
a plain Command Prompt or PowerShell window:

1. Locate your Git installation's `bin` folder, typically:
   `C:\Program Files\Git\bin`
2. Also locate the `git-core` folder, typically:
   `C:\Program Files\Git\mingw64\libexec\git-core`
3. Open **System Properties → Environment Variables**.
4. Under **System variables**, select `Path`, click **Edit**, then **New**,
   and add both folder paths above.
5. Open a new terminal window (existing ones won't pick up the change) and
   verify:

   ```bash
   git --version
   ```

## Next

Continue to [bare-repo-setup.md](bare-repo-setup.md), or jump straight to
running the automated lab in [USAGE.md](USAGE.md).
