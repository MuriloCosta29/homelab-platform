### Primeiro, o que é um .service?

É um arquivo de configuração `unit file`, que o systemd usa para saber como
iniciar, parar, reiniciar e monitorar um serviço(daemon) no linux.

### O que é um arquivo de configuração `unit file`?

- unit file = arquivo de unidade
- Diz ao linux:
  - O que é um determinado serviço ou recurso.
  - Como inicia-ló.
  - Quando ele deve ser carregado.
  - De quem ele depende.

### O que esse Unit file pode controlar?

A extensão de um arquivo indica o tipo de unidade que ele representa.
Os mais comuns são:

`.service` -> O mais usado. Define serviços e aplicações em segundo plano
(Como um servidor web Nginx), um banco de dados ou um script meu.

`.timer` -> Funciona como um agendador de tarefas (semelhante ao `cron`),
dispara um serviço em em horários ou intervalos especificos.

`.socket` -> Gerencia scokets de rede ou comunimcação, entre processos,
podendo iniciar um serviço sobre demanda quando alguém se conecta.

`.mount` -> Controla pontos de montagem de sistemas de arquivos
(partições, pendrives, compartilhamento de redes).

`.target` -> Agrupa várias unidades para definir um "estado" do sistema
(por exemplo, `multi-user.target` para modo texto ou `graphical.target` para interface gráfica).

### Aprendendo sobre unit file

**O mais importante(Na minha opinião):** Tinha uma coisa me incomodando em
relação em como aprendemos uma linguagem de Fomato de configuração,
serialização tanto de dados quanto sem dados. Porque essas linguagens não exige
que você treine uma hora de fibonacci em yaml, toml ou ini/unit file,
ela exige que você entenda o processo de configuração e como a ferramenta
funciona por trás. Temos que ter conhecimento **operacional e declarativo**,
e entender o **ciclo de vida**, "da coisa".

#### Onde procurar ajuda

`man systemd.unit` (opções de `[Unit]` e `[Install]`)

`man systemd.service` (opções específicas de `[Service]`)

`man systemd.exec` (usuario, diretorio, variaveis de ambiente, segurança)

#### Fluxo de comandos

`systemctl daemon-reload`: Quando crio ou edito um unit file, eu preciso rodar
isso para o systemd reler os arquivos do disco.

`systemd-analyze verify <arquivo>`: Valida sintaxe antes mesmo de rodar. Salva
de erros de digitação.

`systemctl start / stop / restart / status / enable --now`: Controlar e checar
estado.

`journalctl -u <service> -f`: Ler logs em tempo real quando serviço falhar e
não subir.
`-u` ou `--unit` -> Unit. Mostra apenas a mensagem de um serviço.
`-f` ou `--follow` -> Deixa o terminal aberto, e continua exibindo os logs em
tempo real.

---

## Importante

Eu fiz uma nota sobre como aprender **Linguagens de configuração declarativa**.
Eu estava sentindo falta de alguma coisa! Do porque eu não conseguia "entender"
Como as coisas em um `.service` funcionavam, até que entendi como essas linguagens
"funcionam", e a frase chave: "Como devemos olhar pra ela".

Fiz uma anotação sobre em: [Clica aqui pra ver](./aprendizados-linguagens-forma-conf-declarativa.md)

---

Começando parte "SINTAXAL".

- `[Unit]`
  - Serve pra alocar os **metadados** e **dependências**.
  - metadados = dados sobre dados.

---

- `ExecStart` -> Define o comando que o systemd irá executar quando iniciar o serviço.

- `Restart=` -> Define em quais situações o systemd deve reiniciar AUTOMATICAMENTE o serviço.
  - `no` -> Não reinicia (Esse é o padrão).
  - `always` -> Reinicia idependente do motivo do cancelamento.
  - `on-failure` -> Reinicia quando há falha.
  - `on-success` -> Reinicia após um encerramento bem sucedido.

- `User=` -> Qual usuário do sistema será executado.
- `WorkingDirectory=` -> Diretório que o serviço irá trabalhar.
  - OBS: Utilizado para referência em caminhos relativos.

- `After=` -> - After= → Define que, caso a unidade especificada seja inicializada,
  a unidade atual deverá ser inicializada depois dela.

- `WantedBy=` -> Defini qual unidade deverá solicitar a inicialização da unidade
  atual quando ela estiver habilitada. (sytemctl enable).

---

`systemctl list-units --type=service --all` -> Lista Unit files do tipo serviço.
[Peguei desse vídeo](https://www.youtube.com/watch?v=b5tiKA8V9zA)

---

## Problema que tive

Eu tava com um problema quando rodei o systemctl status `meu-app.service`,
a linha: `Loaded: loaded (/etc/systemd/system/meu-app.service; disabled; preset: enabled)`

Eu precisava que ela ficasse `enabled`, porque o `.service`, precisa iniciar
com o servidor.

Pesquisando pra lá, entrando em site suspeito pra cá, achei esse post salvador no
[Stack Overflow](https://stackoverflow.com/questions/31929389/how-to-make-a-systemctl-unit-or-service-start-with-system-on-boot)

Solução: `sytemctl enable meu-app.service` -> Ativa serviço no boot.
Linha fica assim: `Loaded: loaded (/etc/systemd/system/meu-app.service; enabled; preset: enabled)`

## Por que quando faço systemctl daemon-reload depois de corrigir um problema no .service ele não volta há funcionar?

**Resposta**: O systemctl daemon-reload somente **RELÊ** as fichas dos arquivos.
Ele não reincia eles.

> [!info] Estou anotando isso depois, porque foi quando quebrei o serviço, que fui nos logs,
> consertei, reiniciei com o daemon-reload e percebi que ele não voltava automaticamente,
> que percebi que ele não REINICIAVA o serviço, ele RELIA.

---

## Troubleshooting

### Serviço renomeado não sobe (`request repeated too quickly`)

**Problema:** renomeei o `meu-app.service` para `my-app.service`, e o novo falhava.

**Causa:** o `meu-app` antigo continuava rodando e ocupando a porta 8000. Renomear o arquivo não para o processo.

**Como achei:** `systemctl list-units --type=service --all` mostrou o serviço antigo. `sudo ss -ltnp` também mostra quem está em cada porta.

**Solução:**

1. `sudo systemctl stop meu-app`
2. `sudo systemctl disable meu-app`
3. `sudo systemctl daemon-reload`
4. `sudo systemctl restart my-app`
5. `systemctl status my-app` (esperado: `active`)

**O que não era:** o dono do arquivo ser `murilo`. Isso não derruba o serviço, mas o dono deve ser `root` por segurança: `sudo chown root:root /etc/systemd/system/my-app.service`

**Dica:** `request repeated too quickly` é só o systemd desistindo. O motivo está nas linhas anteriores do `journalctl -u my-app`.
