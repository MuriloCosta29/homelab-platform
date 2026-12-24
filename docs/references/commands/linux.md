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
