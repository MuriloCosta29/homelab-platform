# Linux

---

## File System Hierarchy(FHS) - Linux

`man hier` -> Show the Filesystem Hierarchy Standard(FHS) manual.

`/etc` -> Configuration files, larger software can have its own package like `ssh`. The configuration is the for entire machine.

`/var/log/` -> keeps the logs, a record of what the system and programs do.
PS: journalctl read the logs from(`/var/log/journal`), the logs here are not in text.

`/tmp` -> Here, keep temporary files, which are normally deleted after a reboot.

`/opt` -> reserve for the installation of third-party or additional applications.

`/usr/local` -> Used for software the user installed or compiled locally.
PS: The program keep here, because when the OS update, it update everthing minus the folder /usr/local/, so the programs and script don't broke.

`/proc` -> Show information about running process and their state. Information like: CPU and Memory.

`/sys` -> Provides information about the kernel, but better structured. Hardware and Drivers.

---

## File and text manipulation

uniq -> Report or omit repeated lines.
uniq -c -> Count repeated adjacents lines.

sort frutas.txt | uniq -c | sort -rn -> Ordena frutas, uniq conta,
sort -n = Faz com que ordene as linhas pelo valor númerico.
sort -r = reverso(inverte).

sed -E 's/uva/manga/' frutas.txt -> Flter and transforming text.
-E serve to complexe regex
-i change the file! Have caution, because change the original file.

sed -Ei 's/uva/manga/' frutas.txt⬆️

ls -l | head -5 | awk '{print $NF}'

awk '{print $NF}' -> Filters and prints the last field ($NF) of each line.
NF = Number of Fields in the current line.
$NF = The value of the last field (using $ with NF accesses the last column).

---

## Links

ln = link.
-s = symbolic
`ln -s`

`ls -li`
-i mostra o INODE de um arquivo que é tipo o CPF dele.

---

## Users and Groups

`useradd -m` -> Create an user in `/home`;
`sudo usermod -s /bin/bash teste` -> change the standard shell of the user;
`sudo passwd teste` -> add a password to the user teste;

- `sudo passwd -S teste` -> Status of password;
  - `teste P 2026-12-25 0 99999 7 -1` -> P = password defined;

`sudo groupadd estudo` -> Create a group called estudo

- `sudo usermod -aG estudo teste` -> add an user in a secundary group without remove them from the groups they are already in.
  - `-a(append)` -> informated group be add to the list of actual secundary groups of the user, instead replace all.
  - `-G(groups)`: Define the secundary list aos quais the user will belong.

`id teste` -> Display current user and group identity.

`sudo -l -U teste` -> See if the user can use sudo.

_**task**_:

1. teste can be run `apt update` with sudo only.
   `sudo visudo -f /etc/sudoers.d/teste`
   - `visudo` is a command to edit the files `/etc/sudoers` and `/etc/sudoers.d/`, with security.
   - `visudo -f` create when I save.

- Em vez de dar acesso de root a ele, damos apenas o comando exato que ele precisa.
  `teste ALL=(root) /usr/bin/apt update`
  `teste`: Quem recebe a permissão
  `ALL =`: Em quais máquinas vale
  `(root)`: Identidade de quem o comando roda
  `/usr/bin/apt update`: o que ele pode rodar.
  - Caso eu quisesse instalar somente o htop:
    - `teste ALL=(root) /usr/bin/apt install htop`

Problema no meio do caminho:
`visudo: /etc/sudoers.d/teste busy, try again later: Resource temporarily unavailable (os error 11)`

Como resolvi, Pesquisei e achei isso:
[AskUbuntu](https://askubuntu.com/questions/932490/issue-in-running-sudo-visudo-command-visudo-etc-sudoers-busy-try-again-later)

1. Li!
2. Achei esse comando que `sudo lsof /etc/sudoers`
3. Descobri pra que serve o `lsof`, porque na caixa ele falava que era pra descobrir qual processo sudoers tava usando, mas eu não achava que era pra o comando.
   Logo apos isso, eu mudei pra o meu caso que seria: sudo lsof /etc/sudoers.d/teste
4. Descobri o PID dele com o output do comando de cima.
5. Matei ele com `sudo kill pid(que eu não lembro o número).

`su - teste` -> Muda o usuário do Ubuntu.

Deletar o que fiz:

1. Arquivo em /etc/sudoers.d/teste
2. O usuário `teste` COM A HOME.
3. O grupo `estudo`.

_**O que é isso que fiz:**_
Delegação de privilégios com visudo e /etc/sudoers.d/ é a aplicação prática do Princípio do Menor Privilégio (PoLP) usando arquivos drop-in.

- Arquivos `drop-in`, são arquivos menores e isolados que colocamos normalmente em pastas que terminam com `.d/` como `/etc/sudoers.d/`, assim ela estende e sobrescreve a configuração principal de um serviço.

---
