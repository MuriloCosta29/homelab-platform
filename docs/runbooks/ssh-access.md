# Runbook: SSH access

Last updated: 2026-12-26

## Goal

Connect from the Mac to the Ubuntu Server using an SSH key stored in 1Password.

## Before you start

- OpenSSH Server turned on in Ubuntu (I did it on the first boot).
- 1Password on the Mac, with the SSH agent turned on.
- A working session on the server, to add the public key.

## Steps

1. Create an SSH key in 1Password.
2. Copy the public key: `Developer` -> `SSH Agent` -> `View Key` -> `Public Key`.
3. On the server, add the public key to `~/.ssh/authorized_keys` (one key per line).
4. Disable password login: [Deactivating PasswordAuthentication](deactivating-password-authentication.md), only after the test below works.

## Verify

Run on the Mac, in a new terminal:

`ssh murilo@192.168.0.50`

Expected: 1Password asks for authorization and you get in without the server password.

## Rollback

Remove the key's line from `~/.ssh/authorized_keys`. Keep another way in before you do it.
