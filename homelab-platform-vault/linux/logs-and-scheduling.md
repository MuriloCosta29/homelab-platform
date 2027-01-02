## Comandinhos 👻

`journalctl -u <service> -f`: Ler logs em tempo real quando serviço falhar e
não subir.
`-u` ou `--unit` -> Unit. Mostra apenas a mensagem de um serviço.
`-f` ou `--follow` -> Deixa o terminal aberto, e continua exibindo os logs em
tempo real.

`journalctl -u <service> -f --since "10 min ago"` -> Mostra logs de 10 min atrás.

`systemctl list-units --type=service --all` -> Lista Unit files do tipo serviço.

`journalctl -xe` ->
`-e` -> End, pula diretamente pra o final do log.
`x` -> Catalog, Adiciona explicações extras aos registros, quando elas estão disponíveis.

---

**Momento curiosidade**:
Porque na documentação de journalctl não tem o formato --since "10 min ago":
"""
Porque esse formato não é só do journalctl: várias ferramentas do systemd
entendem tempo do mesmo jeito. Em vez de repetir em cada manual, documentaram uma vez.
"""

---

## Logrotate

Ele "gira" os arquivos: guardando os antigos, comprimindo e apagando os velhos demais.

```ini
 /var/log/nginx/*.log {
    daily
    missingok -> Sem o log não existir, tudo bem, sem erro.
    rotate 14 -> guarda 14 antigos, o mais velho é apagado.
    compress
    delaycompress -> Só comprime na próxima rotação.
    notifempty -> not if empty(não gira log vazio).
    create 0640 www-data adm -> OLHAR MAIS EMBAIXO EXPLICAÇÃO.
    sharedscripts -> roda os scripts UMA VEZ pra todos os logs.
    prerotate
      if [ -d /etc/logrotate.d/httpd-prerotate ]; then \
        run-parts /etc/logrotate.d/httpd-prerotate; \
      fi \
    endscript
    postrotate -> post = depois. (avisa o neginx pra usar o arquivo novo.
      invoke-rc.d nginx rotate >/dev/null 2>&1 -> 2 erros pro mesmo lugar da saída normal (1). Buraco negro 🕳️
    endscript
  }
```

`0640`:
Dono: 6 -> read(4), write(2)
grupo: 4 -> read(4)
outros: não podem fazer nada.

O primeiro zero(0), são números especiais que neles existem:
**SUID** 4 | **SGID** 2 | **Sticky** 1 | Zero = Nenhum.

---

## Cron

Cron = Chronos = tempo.

Cron e Timer, servem pra rodar coisas na hora marcada.

- Por que um timer do sytemd é mais fácil de depurar que um cron?
  - **R:** No cron, ele não manda o output do erro! Já no service, o journalctl,
    mostra de forma mais detalhada as informações, sendo mais fácil de depurar?

## Esse site me ajudou a entender como os `* * * * *` funcionam

[Crontab.guru](<https://crontab.guru/#59_23__\>___*)
