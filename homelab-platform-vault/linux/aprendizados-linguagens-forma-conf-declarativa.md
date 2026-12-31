# Como aprender formatos de configuração declarativos

Diferente de uma linguagem de programação imperativa (onde você treina lógica,
algoritmos e estruturas de controle), aprender um formato de configuração ou
serialização — como **unit files do systemd**, **YAML** ou **TOML** — exige
foco **operacional e declarativo**.

A sintaxe você aprende rápido. O que realmente importa é entender o
**modelo mental** e o **ciclo de vida** da ferramenta que lê aquele arquivo.

---

## Os dois tipos de chave-valor

Em quase qualquer arquivo de configuração declarativo, as diretivas seguem o formato `Chave=Valor` (ou `chave: valor`), e se dividem em duas categorias:

### 1. Propriedades de _enum_ (valores fixos)

Aqui, **o lado direito não depende de você**. A ferramenta define um conjunto fechado de opções válidas, e cada uma muda o comportamento do sistema.

- **O que aprender:** tanto o que a chave (lado esquerdo) pergunta quanto o efeito de cada valor fixo principal (lado direito).
- **Exemplos no systemd:**
  - `Type=` só aceita valores predefinidos (`simple`, `oneshot`, `forking`, `notify`, etc.).
  - `Restart=` só aceita valores predefinidos (`no`, `always`, `on-failure`, etc.).

### 2. Propriedades abertas (argumentos)

Aqui, **apenas o lado esquerdo tem uma função fixa**. O lado direito é totalmente livre e depende do que você está configurando — funciona como passar argumentos para uma função.

- **O que aprender:** apenas o papel da chave (lado esquerdo).
- **Exemplos no systemd:**
  - `WorkingDirectory=` (um caminho no disco que muda a cada projeto).
  - `User=` (o usuário que vai rodar o processo).
  - `ExecStart=` (o comando/binário do seu programa e suas flags).
  - `Description=` (um texto livre para humanos).

---

## Resumo do método

- **Não decore tudo:** a documentação (`man`) funciona como um dicionário de referência, não como um livro linear.
- **Internalize o essencial:** as chaves mais usadas (lado esquerdo) e os principais valores de _enum_ (comportamentos fixos).
- **Consulte o resto sob demanda:** aprenda o ciclo de vida da ferramenta e use o arquivo de configuração como a "API" em texto para controlá-lo.
