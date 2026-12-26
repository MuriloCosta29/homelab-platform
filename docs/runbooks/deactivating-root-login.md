# Runbook: Deactivating Root Login

Last updated: 2026-12-26

## Goal

Deactivate the Client enter as root.

## Before you start

- SSH key login already working.
- A user with `sudo`.

## Steps

1. Create a file called: `/etc/ssh/sshd_config.d/10-hardening.conf`
2. Access with `sudoedit /etc/ssh/sshd_config.d/10-hardening.conf`
3. Add `PermitRootLogin no`
4. Test `sudo sshd -t` <- Only test if have error
5. `sudo service ssh restart`, to restart ssh, and load the conf.
6. See if the config are loaded with: `sudo sshd -T | grep permitrootlogin`
7. Test with `ssh root@192.168.0.50`

Reference: [Ask Ubuntu](https://askubuntu.com/questions/484628/changed-permitrootlogin-to-no-but-i-can-still-login-as-root)

This reference is not a tutorial, but connecting the dots, I understand where I have to put the conf! Because I do the same in `50-cloud-init.conf`.

## Verify

Run on the server (expected: `permitrootlogin no`):

`sudo sshd -T | grep -i permitrootlogin`

Run on the Mac (expected: `Permission denied`):

`ssh root@192.168.0.50`

The first check is the real proof: the Mac test can fail just because root has no key.

## Rollback

1. `sudoedit /etc/ssh/sshd_config.d/10-hardening.conf`
2. Remove the line `PermitRootLogin no`.
3. Test the config: `sudo sshd -t`
4. Restart SSH: `sudo service ssh restart`

## Troubleshooting

### The value is still not `no`

**Problem:** `sshd -T` shows another value for `permitrootlogin`.

**Cause:** another file that is read first may set it, because SSH keeps the first value.

**Fix:** find every place that sets it with `sudo grep -ri permitrootlogin /etc/ssh/`, then run `sudo sshd -t` and restart SSH after the change.
