# Runbook: Deactivating PasswordAuthentication

Last updated: 2026-12-24

## Goal

Guide to deactivate and activate the password to enter in the Ubuntu Server.

## Before you start

- SSH key login already working.
- A second SSH session open, in case something goes wrong.
- A user with `sudo`.
- Physical access to the server (monitor and keyboard) as a last resort.

## Steps

1. Open the file: `sudoedit /etc/ssh/sshd_config.d/50-cloud-init.conf`
2. Set `PasswordAuthentication no`.
3. Test the config: `sudo sshd -t` (no output means OK).
4. Restart SSH: `sudo service ssh restart`

Reference: [Ask Ubuntu](https://askubuntu.com/questions/435615/disable-password-authentication-in-ssh)

## Verify

Run on the server (expected: `passwordauthentication no`):

`sudo sshd -T | grep -i passwordauthentication`

Run on the Mac (expected: `Permission denied (publickey)`):

`ssh -o PubkeyAuthentication=no murilo@192.168.0.50`

## Rollback

1. `sudoedit /etc/ssh/sshd_config.d/50-cloud-init.conf`
2. Set `PasswordAuthentication yes`.
3. Test the config: `sudo sshd -t`
4. Restart SSH: `sudo service ssh restart`

## Troubleshooting

### Password login is still accepted

**Problem:** the server still asks for a password after setting `PasswordAuthentication no` in `sshd_config`.

**Cause:** `sshd_config.d/50-cloud-init.conf` sets it to `yes`. It is read first, and SSH keeps the first value.

**Fix:** set it to `no` in that file, run `sudo sshd -t` and restart SSH.
