# Linux

man hier -> Show the Filesystem Hierarchy Standard(FHS) manual.

/etc -> Configuration files, larger software can have its own package like `ssh`. The configuration is the for entire machine.

/var/log/ -> keeps the logs, a record of what the system and programs do.
PS: journalctl read the logs from(`/var/log/journal`), the logs here are not in text.

/tmp -> Here, keep temporary files, which are normally deleted after a reboot.

/opt -> reserve for the installation of third-party or additional applications.

/usr/local -> Used for software the user installed or compiled locally.
PS: The program keep here, because when the OS update, it update everthing minus the folder /usr/local/, so the programs and script don't broke.

/proc -> Show information about running process and their state. Information like: CPU and Memory.

/sys -> Provides information about the kernel, but better structured. Hardware and Drivers.

---

uniq -> Report or omit repeated lines.
uniq -c -> Count adjacent words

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

ln = link.
-s = symbolic
`ln -s`

`ls -li`
-i mostra o INODE de um arquivo que é tipo o CPF dele.

---

`useradd -m` -> Create an user in `/home`;
`sudo usermod -s /bin/bash teste` -> Muda o shell padrão do usuário;
`sudo passwd teste` -> add a password to the user teste;

- `sudo passwd -S teste` -> Status of password.
  - `teste P 2026-12-25 0 99999 7 -1` -> P = password defined.

`sudo groupadd estudo` -> Create a group called estudo

- `sudo usermod -aG estudo teste` -> add an user in a secundary group without remove them from the groups they are already in.
  - `-a(append)` -> informated group be add to the list of actual secundary groups of the user, instead replace all.
  - `-G(groups)`: Define the secundary list aos quais the user will belong.

`id teste` -> Display current user and group identity.

`sudo -l -U teste` -> See if the user can use sudo.
