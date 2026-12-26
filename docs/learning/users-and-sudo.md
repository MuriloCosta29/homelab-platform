# Users and Sudo task

_**task**_:

1. `teste` can only run `apt update` with sudo.
   `sudo visudo -f /etc/sudoers.d/teste`

- `visudo` is a command to safely edit `/etc/sudoers` and the files in `/etc/sudoers.d/`.
- `visudo -f` creates the file when I save.

- Instead of giving root access, we give only the commands the user needs.
  `teste ALL=(root) /usr/bin/apt update`
  `teste`: Who receives the permission
  `ALL =`: On which machines it applies
  `(root)`: Identity under which the command runs
  `/usr/bin/apt update`: what it can run.
- In case I only wanted to install htop:
  - `teste ALL=(root) /usr/bin/apt install htop`

A problem along the way:
`visudo: /etc/sudoers.d/teste busy, try again later: Resource temporarily unavailable (os error 11)`

How I solved it: I searched.
[Ask Ubuntu](https://askubuntu.com/questions/932490/issue-in-running-sudo-visudo-command-visudo-etc-sudoers-busy-try-again-later)

1. I read it!
2. I found the command: `sudo lsof /etc/sudoers`
3. I figured out what `lsof` is for; the box mentioned it could be used to find out which process was accessing the `sudoers` file, but I hadn't realized that was what the command was for. Right after that, I changed it to my case, which would be: `sudo lsof /etc/sudoers.d/teste`
4. I found the PID of the process in the output of the command above.
5. I killed it with `sudo kill <PID>` (I don't remember the number).

`su - teste` -> Switches to the `teste` user.

Deleting everything I did:

1. Delete: `/etc/sudoers.d/teste`
   `sudo rm -rf /etc/sudoers.d/teste`
1. The user `teste` WITH THE HOME directory.
   `sudo userdel --remove teste`
1. The group `estudo`.
   `sudo groupdel estudo`

_**What did I do?**_
Privilege delegation with visudo and /etc/sudoers.d/ is the practical application of the Principle of Least Privilege (PoLP) using drop-in files.

- I'm now using drop-in files to [SSH Hardening](./ssh-hardening.md.md)

- `drop-in` files are smaller, isolated files that we usually place in directories ending with `.d/`, such as `/etc/sudoers.d/`, so they extend and override the main configuration of a service.
