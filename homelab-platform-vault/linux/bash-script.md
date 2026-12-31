shebang
`#!/usr/bin/env bash`
👆Qual interpretador deve ser usado pra executar o arquivo.
Nesse caso, bash.

`usr/bin/env` -> Faz com que o sistema procure o que está instalado no sistema do usuário, tornado o script mais portátil entre diferente sistemas.

Por que ./script.sh e não script.sh?

Por que `./script.sh` e não `script.sh`?
Por segurança, o linux/macOS não procura executáveis no diretório atual(`.`), porque pode ter algum arquivo malicioso no direito e se a pessoa escrever somente o nome, ele irá ser executado. Por isso usasse ./script.sh
Caso queiramos usar algo como `ls`, precisamos adicionar em um dos paths que estão $PATH.

---

Processos

`ps` - Lista processos em execução no momento.

`ps aux` - Lista todos os processos, de todos os usuários de forma detalhada.

`ps -ef` - Faz o mesmo que o `ps aux`, mas mostrando o PPID, ou processo pai.

Pra ver os status de um processos que eu vi em infra de software, sendo eles: ready, running, blocked/waiting, terminated, eu tenho que fazer:

`man ps` -> `/STATE CODES`

PPID -> Parent PID, **quem criou** o processo.

`pgrep` -> Process grep - OBS: Eu estava usando pgrep e nos estudos atuais, percebi que se eu s'p usar o pgrep seco, ele vai me jogar um monte de PID que não vou saber pra que serve em nada, então eu achei uma uma forma melhor:

`pgrep -a <o-que-eu-quero>` -> Dessa forma ele dá a "etiqueta" do PID.
man pgrep -a info:
"""
Include process ancestors in the match list. By default, the current pgrep or pkill
process and all of its ancestors are excluded (unless -v is used).
"""

`ps -o pid,ppid,cmd,state -p <PID>`

**VIRT** (Virtual): Toda a memória que o processo **reservou** usando ou não.
**RES** (Resident): A que **está de fato na RAM** agora. É "residente" porque **mora**lá.

**bg** = background (fundo)
**fg** = foreground (frente)

`CTRL + Z` ao invés de `CTRL + C`.

- CTRL + Z = Ele **pausa**! Manda sinal `SIGTSTP`(Terminal Stop).
- CTRL + C = Ele **interrompe**! Manda sinal `SIGINT`(Interrupt)

`&` -> O processo já nasce em segundo plano. Ex: sleep 1000 &

`nohup` - Faz o PROCESSO ignorar o sinal SIGHUP
`SIGHUP` - É um sinal que avisa que a conexão caiu, e interrompe o processo.

`nohup sleep 2000 &` -> Roda sleep em background por conta do `&`,
e o nohup faz com que o processo não seja interrompido caso a conexão caía.

`SIGTERM` - Pede pra o processo encerrar de forma educada.
`SIGKILL` - Força o encerramento imeditado pelo kernel.

`pgrep -f teimoso` -> -f procura o path inteiro.

| Etiqueta         | No seu caso         |
| :--------------- | :------------------ |
| Nome do programa | `bash`              |
| Linha de comando | `bash ./teimoso.sh` |

`S` -> Evento está dormindo! Esperando algum evento ser concluído, entrada de usuário ou uma operação de I/O.
`T` -> Processo foi parado ou pausado. CTRL + Z (SIGTSTP) algo assim.

## INTERESSANTE

No Docker, quando fazemos `docker stop`, ele manda `SIGTERM`, espera **10 segundos** e se, o programa não sair, manda `SIGKILL`.
