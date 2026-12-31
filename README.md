# Ubuntu Post-Install

Instalador modular para preparar uma instalação nova do **Ubuntu Desktop**. O projeto mantém um instalador principal, que executa todos os módulos, e instaladores individuais para que você escolha exatamente quais aplicativos deseja instalar.

> **Idioma:** Português (Brasil) · **Plataforma:** Ubuntu `amd64`

## Sumário

- [Visão geral](#visão-geral)
- [Aplicativos disponíveis](#aplicativos-disponíveis)
- [Compatibilidade](#compatibilidade)
- [Como usar o instalador principal](#como-usar-o-instalador-principal)
- [Instalar apenas um aplicativo](#instalar-apenas-um-aplicativo)
- [Como funciona a estrutura](#como-funciona-a-estrutura)
- [Logs e tratamento de falhas](#logs-e-tratamento-de-falhas)
- [O que o projeto não faz](#o-que-o-projeto-não-faz)
- [Segurança](#segurança)
- [Contribuições](#contribuições)
- [Licença](#licença)

---

## Visão geral

O objetivo deste projeto é facilitar a preparação do ambiente após formatar ou reinstalar o Ubuntu.

Você pode escolher entre duas formas de uso:

1. **Instalação completa:** execute `instalar-ambiente.sh` para chamar todos os módulos na sequência.
2. **Instalação seletiva:** execute somente o script da aplicação desejada dentro de `scripts/apps/`.

Os instaladores individuais compartilham funções em `lib/common.sh`. Isso evita duplicar rotinas de validação, logs, instalação de pacotes e configuração de dependências.

O projeto foi pensado para ser executado novamente: os módulos verificam se os pacotes ou componentes já estão instalados e, quando possível, pulam a etapa correspondente.

## Aplicativos disponíveis

| Aplicativo | Script individual | Descrição |
|---|---|---|
| Vim | `scripts/apps/vim.sh` | Editor de texto para terminal. |
| Samba | `scripts/apps/samba.sh` | Instala os pacotes Samba; não cria compartilhamentos. |
| Google Chrome | `scripts/apps/google-chrome.sh` | Navegador instalado pelo repositório oficial do Google. |
| Oracle VirtualBox 7.2 | `scripts/apps/virtualbox.sh` | Virtualização pelo repositório oficial da Oracle. |
| DBeaver Community | `scripts/apps/dbeaver.sh` | Cliente gráfico para bancos de dados. |
| Docker Engine + Compose | `scripts/apps/docker.sh` | Instala Docker Engine e Docker Compose. |
| OpenCode Desktop | `scripts/apps/opencode.sh` | Baixa o último `.deb` Linux `amd64` publicado no GitHub. |
| ble.sh | `scripts/apps/blesh.sh` | Editor avançado do Bash, com sugestões e autocomplete baseado no histórico. |
| Vitals | `scripts/apps/vitals.sh` | Extensão GNOME para monitoramento de recursos do sistema. |

### Detalhes por componente

- **ble.sh:** instalado em `~/.local/share/blesh`. O módulo configura o carregamento automático em sessões interativas do Bash, adicionando um bloco identificado no `~/.bashrc`. Não duplica o bloco em execuções futuras. Abra um novo terminal ou execute `source ~/.bashrc` para ativar.
- **OpenCode Desktop:** consulta a API de releases do GitHub e procura `opencode-desktop-linux-amd64.deb`. Se a API disponibilizar um digest SHA-256, o arquivo é validado antes da instalação.
- **Vitals:** o módulo instala a extensão compatível com a versão principal do GNOME Shell detectada. A ativação da extensão fica a cargo do usuário.
- **Docker:** o usuário não é adicionado automaticamente ao grupo `docker`, pois essa associação concede privilégios elevados.
- **Samba:** somente os pacotes são instalados. Configuração de usuários, pastas compartilhadas, permissões e rede não faz parte deste projeto.

## Compatibilidade

O instalador valida a distribuição, a arquitetura e a versão antes de executar os módulos.

| Sistema | Arquitetura | Tratamento |
|---|---|---|
| Ubuntu 24.04 LTS | `amd64` | Suportado pelo fluxo configurado. |
| Ubuntu 25.10 | `amd64` | Compatibilidade best effort; utiliza pacotes Ubuntu para Docker e pede confirmação em execução individual. |
| Ubuntu 26.04 LTS | `amd64` | Suportado pelo fluxo configurado. |

**Atenção:** Ubuntu 25.10 chegou ao fim do suporte padrão em julho de 2026. Para novas instalações, prefira uma versão LTS que esteja dentro do período de suporte.

A disponibilidade de repositórios e pacotes externos pode mudar. Mesmo em uma versão listada, um fornecedor pode ainda não disponibilizar pacotes compatíveis.

## Como usar o instalador principal

### 1. Clonar o repositório

Substitua `SEU_USUARIO` pelo seu usuário ou organização do GitHub:

```bash
git clone https://github.com/SEU_USUARIO/ubuntu-post-install.git
cd ubuntu-post-install
```

### 2. Dar permissão de execução

```bash
chmod +x instalar-ambiente.sh
```

### 3. Executar todos os módulos

```bash
./instalar-ambiente.sh
```

O instalador principal atualiza os índices APT, instala as dependências comuns e executa os módulos em sequência. Se um módulo falhar, os demais continuam sendo executados e a falha aparece no resumo final.

**Não execute com `sudo`.** O script deve ser iniciado pelo usuário normal; ele solicita privilégios administrativos por meio de `sudo` quando necessário.

## Instalar apenas um aplicativo

Entre na pasta do repositório e execute somente o módulo desejado. Por exemplo:

```bash
# Instalar apenas o ble.sh
bash scripts/apps/blesh.sh

# Instalar apenas o Docker
bash scripts/apps/docker.sh

# Instalar apenas o DBeaver
bash scripts/apps/dbeaver.sh

# Instalar apenas o Google Chrome
bash scripts/apps/google-chrome.sh
```

Também é possível executar qualquer outro arquivo disponível em `scripts/apps/`.

Cada módulo pode ser executado isoladamente: ele carrega as funções compartilhadas, valida o ambiente e instala as dependências necessárias quando ainda não estão disponíveis.

## Como funciona a estrutura

```text
ubuntu-post-install/
├── instalar-ambiente.sh       # Instalador principal: executa todos os módulos
├── README.md                  # Documentação do projeto
├── LICENSE                    # Licença MIT
├── .gitignore                 # Arquivos ignorados pelo Git
├── lib/
│   └── common.sh              # Funções compartilhadas
└── scripts/
    └── apps/
        ├── vim.sh
        ├── samba.sh
        ├── google-chrome.sh
        ├── virtualbox.sh
        ├── dbeaver.sh
        ├── docker.sh
        ├── opencode.sh
        ├── blesh.sh
        └── vitals.sh
```

### Responsabilidade de cada parte

- `instalar-ambiente.sh`: valida o ambiente, prepara dependências e orquestra os módulos.
- `scripts/apps/`: contém um instalador independente por aplicativo.
- `lib/common.sh`: concentra funções reutilizadas, como validação do Ubuntu, logs, verificação de pacotes e instalação APT.

Ao adicionar uma aplicação, crie um novo módulo em `scripts/apps/` e inclua seu nome no array `APP_SCRIPTS` do instalador principal. Atualize também a tabela deste README.

## Logs e tratamento de falhas

Cada módulo cria um arquivo de log no diretório pessoal do usuário, com nome semelhante a:

```text
~/ubuntu-post-install-ble_sh-AAAAMMDD-HHMMSS.log
```

O instalador principal também gera seu próprio log. Ao final, ele apresenta os módulos concluídos e os que falharam.

Os módulos usam `set -Eeuo pipefail` para interromper a execução em erros não tratados. O instalador principal, por sua vez, continua para o próximo módulo quando um módulo individual retorna falha.

## O que o projeto não faz

O escopo é a instalação de aplicativos. O projeto não:

- Configura compartilhamentos Samba, usuários ou permissões.
- Cria projetos, redes, volumes ou containers Docker.
- Adiciona o usuário ao grupo `docker`.
- Ativa ou personaliza a extensão Vitals.
- Configura chaves SSH, credenciais ou preferências pessoais.
- Instala drivers proprietários de vídeo ou modifica parâmetros do kernel.
- Remove aplicativos ou pacotes existentes.

Essas tarefas podem ser implementadas em módulos próprios futuramente.

## Segurança

Este projeto executa comandos administrativos por meio de `sudo` e configura repositórios de terceiros. Antes de executar:

1. Leia os scripts que pretende utilizar.
2. Confira os endereços dos fornecedores e repositórios externos.
3. Execute apenas em sistemas nos quais você tenha autorização para instalar software.
4. Não execute o instalador como `root`.
5. Revise alterações antes de aceitar contribuições de terceiros.

## Contribuições

Sugestões e melhorias são bem-vindas. Ao contribuir:

- Preserve a possibilidade de executar cada módulo isoladamente.
- Evite duplicar funções já existentes em `lib/common.sh`.
- Mantenha verificações para evitar instalações e configurações duplicadas.
- Atualize este README quando adicionar, remover ou alterar um aplicativo.
- Verifique a sintaxe dos scripts:

```bash
find . -type f -name '*.sh' -print0 | xargs -0 -n1 bash -n
```

## Licença

Distribuído sob a licença MIT. Consulte o arquivo [`LICENSE`](./LICENSE).
