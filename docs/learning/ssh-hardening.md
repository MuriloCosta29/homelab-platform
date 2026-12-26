# SSH Hardening and Config Precedence

## Client vs Server

| File                                   | Side            | Controls                          |
| :------------------------------------- | :-------------- | :-------------------------------- |
| `/etc/ssh/ssh_config`, `~/.ssh/config` | Client          | How you connect to other machines |
| `/etc/ssh/sshd_config`                 | Server (`sshd`) | Who can get in, and how           |

## PermitRootLogin (server only)

| Value                  | Effect                                         |
| :--------------------- | :--------------------------------------------- |
| `no`                   | No direct root login (recommended)             |
| `prohibit-password`    | Root can log in with a key (OpenSSH default)   |
| `yes`                  | Root can log in, even with a password          |
| `forced-commands-only` | Root can only run preset commands, using a key |

## Drop-in files and precedence

- Put changes in `/etc/ssh/sshd_config.d/*.conf`, not in the main file.
- On Ubuntu, these files are read before the rest of `sshd_config`, in lexical order.
- For most settings, the **first value wins**.
- Use a low number, such as `10-hardening.conf`, to be read before `50-cloud-init.conf`.

- **Why it matters:** system updates don't overwrite your own drop-in files, so your settings stay separate from the defaults.

## Safe change workflow

1. Keep one SSH session open.
2. Edit: `sudoedit /etc/ssh/sshd_config.d/10-hardening.conf`
3. Check the syntax: `sudo sshd -t`
4. Restart: `sudo service ssh restart`
5. Test a new connection.
6. Check the final values: `sudo sshd -T`
