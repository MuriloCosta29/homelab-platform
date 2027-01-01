Na filosofia Linux/Unix é normal colocar o sufixo CTL no final de coisas que controlam, exemplo:

- **journalctl** — controla/consulta os logs do journald.
- **hostnamectl** — controla o nome (hostname) da máquina.
- **timedatectl** — controla data, hora e fuso horário.
- **kubectl** — controla o cluster Kubernetes.
- **apachectl** — controla o servidor Apache.

E também tem a questão d que aparece as vezes em lugares como: `systemd`, `sshd`, `dockerd`, `crond`
esse "d" no final, significa **Daemon**.

Daemon, é um processo em background que roda em segundo plano e não tem interação com o usuário.
Ex: `sshd`, que foi uma coisa que mexi bastante e fiz alguns experimentos. Ele é um Daemon que
escuta portas para ver se tem alguma conexão querendo ser feita.
