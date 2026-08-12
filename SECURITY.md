# Security Policy

This is an educational repository (Git workflow lab + setup guides). It has
no application code, network service, or dependency tree, so there isn't a
conventional vulnerability surface — but the OpenSSH setup guide
([docs/openssh-setup.md](docs/openssh-setup.md)) walks through generating and
deploying SSH key material, so a few things are worth stating explicitly.

## Scope

- `scripts/setup-lab.sh` and `scripts/setup-lab.ps1` only touch the target
  lab directory you pass in (default `./lab`); they run entirely locally
  over the filesystem and do not open any network port or call SSH.
- `docs/openssh-setup.md` documents OS-level SSH server/client configuration
  for connecting two machines you control. Nothing in this repo automates
  that setup — it is manual, deliberately, since it requires administrator
  privileges and machine-specific values (hostnames, IPs, usernames).

## Reporting a concern

If you find a documentation example that encourages an insecure practice
(e.g. an overly permissive ACL, a weak default), please open a GitHub issue.
There's no bug bounty here, just a request to fix the docs.

## Handling credentials if you follow the OpenSSH guide

- Never commit private keys (`id_rsa`, `*.pem`), `administrators_authorized_keys`,
  or `.ssh/config` files containing real hosts to this or any public repo —
  `.gitignore` in this project already excludes the common filenames, but
  double-check `git status` before pushing.
- Use `ssh-keygen` to generate a fresh key pair for the lab; do not reuse a
  key you already use elsewhere.
- Prefer key-based auth over password auth once the password-less section of
  [docs/openssh-setup.md](docs/openssh-setup.md) is complete, and rotate the
  key when you're done experimenting.
- Replace the example hostnames/IPs/usernames in the docs with your own —
  they are placeholders (`192.168.1.81`, `Username@IpAddress`), not live
  targets.
