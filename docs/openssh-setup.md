# Installing and configuring OpenSSH on Windows

This is only needed if your bare repository lives on a **separate machine**
from your working repository and you want to push/pull over SSH. If you're
just running the local lab (`scripts/setup-lab.sh`), you can skip this —
the lab uses local filesystem paths and never touches SSH.

> See [SECURITY.md](../SECURITY.md) before generating or copying key
> material — never commit private keys, and replace the example
> hostnames/IPs below with your own.

## 1. Install the OpenSSH Server feature

1. Open **Settings → Apps → Optional features**.
2. Click **Add a feature**.
3. Search for **OpenSSH Server**, select it, and click **Install**.
4. Wait for the download to finish; a reboot is required afterward.
5. If this machine will *also* act as a client, install **OpenSSH Client**
   the same way.

## 2. Start the OpenSSH Server service

1. Open **Services** (search from the Start menu) and find **OpenSSH SSH
   Server**.
2. Right-click it to open its properties.
3. Set **Startup type** to **Automatic**, click **Start**, then **OK**.

The OpenSSH Server service is now running.

## 3. Verify SSH connectivity

From the client machine:

```bash
ssh username@ip-address
# e.g.
ssh deploy-user@192.168.1.81
```

- The first connection asks you to confirm the host's fingerprint — type
  `yes`.
- Enter the account password when prompted.
- A successful login confirms the server machine is reachable over SSH.

## 4. Set up password-less (key-based) authentication

On the **client** machine:

```bash
ssh-keygen
```

This generates a public/private key pair (defaults to `~/.ssh/id_rsa` and
`~/.ssh/id_rsa.pub` — accept the defaults unless you have a reason not to).

```bash
cd ~/.ssh
type id_rsa.pub >> administrators_authorized_keys
```

Copy the resulting file to the server's expected location:

```bash
scp administrators_authorized_keys username@ip-address:C:/ProgramData/ssh
```

You'll be prompted for the password one last time.

On the **server**, restart the OpenSSH Server service (Services →
OpenSSH SSH Server → Restart) so it picks up the new authorized-keys file.

From the client, connect again:

```bash
ssh username@ip-address
```

You should now be logged in without a password prompt.

## Next

With SSH working, point a working repository's `origin` remote at the
server path over SSH as shown in
[working-repo-setup.md](working-repo-setup.md#steps) step 4.
