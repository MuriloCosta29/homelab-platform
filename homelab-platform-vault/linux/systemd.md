## Nota MUITO importante, porque eu dei uma confundida legal

Systemd -> O systemd, ele se encaixa em categoria chamada SISTEMA DE INIT, que vai iniciar no boot. Ele serve pra gerenciar o sistema e serviços. É importante na minha opinião, não se apegar ao nome systemd, porque isso é só um nome pra GERENCIADOR DE SISTEMA E SERVIÇOS. Vi que existem outros que fazem a mesma função que ele, mas tem outros nomes.

Aqui vem a parte importante.

Eu estava confundindo com o SYSTEMCTL.

o `SYSTEMCTL`,(aqui vou usar uma analogia que gostei), é um CONTROLE REMOTO. Ele vai CONTROLAR o **systemd**. por exemplo: `sudo systemctl restart ssh`, aqui eu estou com meu controle remoto, pedindo ao SYSTEMD, pra reiniciar o SSH.

## O que é

Systemd que era o pai do ssh que foi quem iniciou ele, ELE:

### O que faz

- **Liga** (que nem ligou ssh)
- **Vigia**
- **Reinicia** serviços

Cada serviço é uma **unit**

---

`systemctl service ssh`

- **Loaded**: Mostra de que arquivo veio.
- **Active**: Mostra os estados do serviço, sendo eles: Active | inactive | failed
- **Main PID**: É o processo principal do próprio serviço.

### Diferença de ENABLED x ACTIVE

- **ACTIVE**: Ele está rodando agora.
- **ENABLED**: Vai ligar sozinho no boot.

---

**Start** sem **enable** -> depois do **reboot**, fica **inactive**

---

### Qual dos dois derruba o serviço restart ou reload

Só o **restart**

- **Restart**: **para** o processo e inicia do zero. -> Muda o PID.
- **Reload**: O processo **continua vivo** e só **relê a configuração**. -> Mesmo PID.

### Camadas do SSH

```
listener            porteiro, fica na porta 22
 └─ sshd-session [priv]   confere sua chave (root)
     └─ sshd-session      a conexão, já como murilo
         └─ shell         a "casa", onde você digita
```
