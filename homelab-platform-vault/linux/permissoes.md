
- `r` (read): ler
- `w` (write): alterar
- `x` (execute): executar

Who: **Owner**, **group** and **others**.

chmod = change mode.
In Unix, permissions are called "mode" in files.

Dividir sempre de três(3) em três.
`-rw-rw-r--`
o primeiro só diz tipo. `-` = arquivo comum
tenho que separar agora de 3 em 3.
`rw-` = Dono pode: ler, alterar e não pode executar.
`rw-` = Grupo pode: ler, alterar, mas não pode executar.
`r--` = Outros podem: Ler, não podem alterar nem executar.

![Saída do ls -l](../imagens/permissoes-ls.png)

---

### Cada letra vale um número

`r` = 4
`w` = 2
`x` = 1
`-` = 0

São 3 pedaços em um arquivo.
DONO | GRUPO | OUTROS
então, a conta fica assim:

| Entidade   | Permissão | Cálculo       | Resultado |
| :--------- | :-------: | :------------ | :-------: |
| **Dono**   |   `rw-`   | 4 + 2 + 0 = 6 |   **6**   |
| **Grupo**  |   `rw-`   | 4 + 2 + 0 = 6 |   **6**   |
| **Outros** |   `r--`   | 4 + 0 + 0 = 4 |   **4**   |
"Traduzindo":
*Dono* **lê**, **altera**, e **não executa**. 
*Grupo:*  **lê**, **altera**, e **não executa**.
*Outros*: **Leem**, **não alteram**, **nem executam**
👆 = 664
OBS: Leia tudo isso como se fosse uma frase só.

**Código:** `664`


Quero que só o dono leia e altere, e que ninguém mais faça nada. = 600
- chmod 600 `<arquivo>`

### Chmod com letras

- **Quem:** `u` (dono), `g` (grupo), `o` (outros)
- **Ação:** `+` (dá), `-` (tira)
- **O quê:** `r`, `w`, `x`


---

### Permissões em pastas

- `r`: ver os nomes
- `w`: criar, apagar e renomear (**só funciona junto com `x`**)
- `x`: atravessar

---

### chown - change owner

**`s` é de _set_:** _SUID_ = _Set User ID_.
- Com `s`, o programa roda como **DONO** do arquivo. Não como quem o chamou.


**`t` em /tmp**
ls -ld /tmp -> Lista apenas o diretório em si.

t = stickly "grudento" ficar grudado na memória.
O `t` impede **apagar e renomear** o que é dos outros. Só podem o **dono do arquivo**, o dono da pasta e o root.

---

### SUID e SGID

**SUID** (Set User ID — octal `4000`) - O **programa roda** **como** o **dono** do arquivo;
**SGID** (Set Group ID - octal `2000`) - O **programa roda como** **grupo** do arquivo.

bônus útil: numa **pasta**, o SGID faz os arquivos novos **herdarem o grupo dela**, ótimo pra pasta de equipe.

---

### Nota de aprendizado

Eu estava com um arquivo (`ola.sh`) na pasta `/tmp`. O usuário `userteste` tinha todas as permissões do grupo (`groupteste`): conseguia ler e executar, mas não escrever.

Isso acontece por causa de um parâmetro do kernel, o `fs.protected_regular` (fica em `/proc/sys/fs/`). Ele tem três níveis (0, 1 e 2) e estava no mais restrito, o 2.

Em pastas com sticky bit (`t`), como o `/tmp`, ele pode impedir a escrita em arquivos **de outro dono**, mesmo que as permissões deixem.

Para conseguir editar, criei uma pasta dentro do `/tmp` (sem o `t`) e coloquei o arquivo nela.