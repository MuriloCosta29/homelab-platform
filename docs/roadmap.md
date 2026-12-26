# Roadmap

## Phase 0: Inventory

- [x] Document the server model.
- [x] Document CPU, RAM, and disk.
- [x] Document the network interface.
- [x] Document the Mac IP.
- [x] Document the planned Ubuntu Server IP.
- [x] Document the gateway.
- [x] Document the router mode: router or access point.

## Phase 1: Network

- [x] Decide between DHCP reservation and static IP with Netplan.
- [x] Make sure the Mac and Ubuntu Server are in the same subnet.
- [x] Test `ping` from the Mac to the Ubuntu Server.
- [x] Test internet access from Ubuntu by IP: `ping 1.1.1.1`.
- [x] Test DNS from Ubuntu: `resolvectl query google.com`.
- [x] Record the final configuration in `docs/inventory.md`.
- [ ] Write a learning note explaining DHCP, Netplan, gateway, subnet, and DNS.
- [ ] Draft the first blog post.

## Phase 2: SSH

Decision recorded in `docs/decisions/0001-dedicated-ssh-key.md`.

- [x] Install and enable OpenSSH Server.
- [x] Create an SSH key on the Mac if needed.
- [x] Copy the public key to Ubuntu.
- [x] Test SSH with key authentication.
- [x] Disable root SSH login.
- [x] Disable password authentication after key login is confirmed.
- [x] Record the procedure in `docs/runbooks/ssh-access.md`.
- [ ] Write a blog post about secure remote access.
