# SSH commands

sudo sshd -T -> Show the configuration in use of the server OpenSSH.

flag -T -> Read the file from `/etc/ssh/sshd_config`, and after this, validate the syntax and output the result in terminal.

---

## How reload a SSH config

`sudo /etc/init.d/ssh reload` or `sudo service ssh restart`
[Where I found](https://askubuntu.com/questions/435615/disable-password-authentication-in-ssh)

Have Careful! Because I made two mistakes, when I'm deactivating the PasswordAuthenticaion.

1. I don't reload the SSH.
2. I don't change the file `/etc/ssh/sshd_config.d/50-cloud-init.conf`. In the documetation, the author makes it clear, we have to change this file.

ssh -o PubkeyAuthentication=no murilo@192.168.0.50

-o: Vem de option (opção)

`PubkeyAuthentication=no`: É a opção passada para o `-o`. Ela desativa a autenticação por chave pública (as chaves SSH armazenadas em ~/.ssh/). Com isso, o cliente SSH não tenta enviar nenhuma chave e parte direto para o próximo método aceito pelo servidor — que normalmente é pedir a senha do usuário.

---

sshd_config é o servidor (recebe conexões) e ssh_config é o cliente (faz conexões).

---

`sudo sshd -t` <- Only test if have error
