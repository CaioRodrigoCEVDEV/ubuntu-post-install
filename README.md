<p align="center">
  <img src="https://cdn.jsdelivr.net/gh/devicons/devicon@latest/icons/ubuntu/ubuntu-original.svg" width="110" alt="Logo do Ubuntu" />
</p>

<h1 align="center">Ubuntu Post-Install</h1>

<p align="center">
  Instalador modular para preparar uma instalação nova do <strong>Ubuntu Desktop</strong>.<br>
  Execute todos os módulos de uma vez ou escolha apenas os aplicativos que deseja instalar.
</p>

<p align="center">
  <img alt="Ubuntu 24.04 LTS | 26.04 LTS" src="https://img.shields.io/badge/Ubuntu-24.04%20LTS%20%7C%2026.04%20LTS-E95420?style=for-the-badge&logo=ubuntu&logoColor=white">
  <img alt="Plataforma amd64" src="https://img.shields.io/badge/Plataforma-amd64-333333?style=for-the-badge&logo=linux&logoColor=white">
  <img alt="Automação em Bash" src="https://img.shields.io/badge/Bash-automa%C3%A7%C3%A3o-4EAA25?style=for-the-badge&logo=gnubash&logoColor=white">
  <img alt="Licença MIT" src="https://img.shields.io/badge/Licen%C3%A7a-MIT-yellow?style=for-the-badge">
  <img alt="Idioma Português do Brasil" src="https://img.shields.io/badge/Idioma-PT--BR-009C3B?style=for-the-badge&logo=brazil&logoColor=white">
</p>

---

## Sumário

- [Visão geral](#visão-geral)
- [Aplicativos e extensões disponíveis](#aplicativos-e-extensões-disponíveis)
- [Compatibilidade](#compatibilidade)
- [Como usar o instalador principal](#como-usar-o-instalador-principal)
- [Instalar apenas um aplicativo](#instalar-apenas-um-aplicativo)
- [Como funciona a estrutura](#como-funciona-a-estrutura)
- [Fluxo de execução](#fluxo-de-execução)
- [Logs e tratamento de falhas](#logs-e-tratamento-de-falhas)
- [O que o projeto não faz](#o-que-o-projeto-não-faz)
- [Segurança](#segurança)
- [Contribuições](#contribuições)
- [Licença](#licença)

---

## Visão geral

O objetivo deste projeto é facilitar a preparação do ambiente após formatar ou reinstalar o Ubuntu.

Você pode escolher entre duas formas de uso:

| Modo | Como funciona |
|---|---|
| **Instalação completa** | Execute `instalar-ambiente.sh` para chamar todos os módulos na sequência. |
| **Instalação seletiva** | Execute somente o script da aplicação desejada dentro de `scripts/apps/`. |

Os instaladores individuais compartilham funções em `lib/common.sh`. Isso evita duplicar rotinas de validação, logs, instalação de pacotes e configuração de dependências.

O projeto foi pensado para ser executado novamente: os módulos verificam se os pacotes ou componentes já estão instalados e, quando possível, pulam a etapa correspondente.

<p align="center">
  <img alt="Vim" src="https://img.shields.io/badge/Vim-019733?style=for-the-badge&logo=vim&logoColor=white">
  <img alt="Samba" src="https://img.shields.io/badge/Samba-7A1F1F?style=for-the-badge">
  <img alt="Google Chrome" src="https://img.shields.io/badge/Google%20Chrome-4285F4?style=for-the-badge&logo=googlechrome&logoColor=white">
  <img alt="Oracle VirtualBox" src="https://img.shields.io/badge/VirtualBox-183A61?style=for-the-badge&logo=virtualbox&logoColor=white">
  <img alt="DBeaver Community" src="https://img.shields.io/badge/DBeaver-382923?style=for-the-badge&logo=dbeaver&logoColor=white">
  <img alt="Docker Engine + Compose" src="https://img.shields.io/badge/Docker%20%2B%20Compose-2496ED?style=for-the-badge&logo=docker&logoColor=white">
  <img alt="OpenCode Desktop" src="https://img.shields.io/badge/OpenCode%20Desktop-1E1E1E?style=for-the-badge&logo=opencode&logoColor=white">
  <img alt="VLC" src="https://img.shields.io/badge/VLC-FF8800?style=for-the-badge&logo=vlcmediaplayer&logoColor=white">
  <img alt="LibreOffice" src="https://img.shields.io/badge/LibreOffice-18A303?style=for-the-badge&logo=libreoffice&logoColor=white">
  <img alt="ble.sh" src="https://img.shields.io/badge/ble.sh-4EAA25?style=for-the-badge&logo=gnubash&logoColor=white">
  <img alt="Advanced Media Controller" src="https://img.shields.io/badge/Advanced%20Media%20Controller-E95420?style=for-the-badge&logo=gnome&logoColor=white">
  <img alt="GSConnect" src="https://img.shields.io/badge/GSConnect-4A86CF?style=for-the-badge&logo=gnome&logoColor=white">
  <img alt="Vitals" src="https://img.shields.io/badge/Vitals-4A86CF?style=for-the-badge&logo=gnome&logoColor=white">
</p>

## Aplicativos e extensões disponíveis

| Ícone | Aplicativo | Script individual | Descrição |
|:---:|---|---|---|
| <img src="https://cdn.jsdelivr.net/gh/devicons/devicon@latest/icons/vim/vim-original.svg" height="32" alt="Logo do Vim"> | **Vim** | `scripts/apps/vim.sh` | Editor de texto para terminal. |
| <img src="https://samba.org/samba/style/2010/samba_2010_logo_transparent_s_only.png" height="32" alt="Logo do Samba"> | **Samba** | `scripts/apps/samba.sh` | Instala os pacotes Samba; não cria compartilhamentos. |
| <img src="https://cdn.jsdelivr.net/gh/devicons/devicon@latest/icons/chrome/chrome-original.svg" height="32" alt="Logo do Google Chrome"> | **Google Chrome** | `scripts/apps/google-chrome.sh` | Navegador instalado pelo repositório oficial do Google. |
| <img src="https://www.virtualbox.org/graphics/vbox_logo2_gradient.png" height="32" alt="Logo do Oracle VirtualBox"> | **Oracle VirtualBox 7.2** | `scripts/apps/virtualbox.sh` | Virtualização pelo repositório oficial da Oracle. |
| <img src="https://cdn.jsdelivr.net/gh/devicons/devicon@latest/icons/dbeaver/dbeaver-original.svg" height="32" alt="Logo do DBeaver"> | **DBeaver Community** | `scripts/apps/dbeaver.sh` | Cliente gráfico para bancos de dados. |
| <img src="https://cdn.jsdelivr.net/gh/devicons/devicon@latest/icons/docker/docker-original.svg" height="32" alt="Logo do Docker"> | **Docker Engine + Compose** | `scripts/apps/docker.sh` | Instala Docker Engine e Docker Compose. |
| <picture><source media="(prefers-color-scheme: dark)" srcset="https://opencode.ai/brand/files/opencode-logo-dark-square.svg"><source media="(prefers-color-scheme: light)" srcset="https://opencode.ai/brand/files/opencode-logo-light-square.svg"><img src="https://opencode.ai/brand/files/opencode-logo-light-square.svg" height="32" alt="Logo do OpenCode Desktop"></picture> | **OpenCode Desktop** | `scripts/apps/opencode.sh` | Baixa o último `.deb` Linux `amd64` publicado no GitHub. |
| <img src="https://cdn.simpleicons.org/vlcmediaplayer/FF8800" height="32" alt="Logo do VLC"> | **VLC** | `scripts/apps/vlc.sh` | Player multimídia instalado pelos repositórios do Ubuntu. |
| <img src="https://cdn.simpleicons.org/libreoffice/18A303" height="32" alt="Logo do LibreOffice"> | **LibreOffice** | `scripts/apps/libreoffice.sh` | Suíte de escritório completa instalada pelos repositórios do Ubuntu. |
| <img src="https://cdn.jsdelivr.net/gh/devicons/devicon@latest/icons/bash/bash-original.svg" height="32" alt="Logo do Bash, usado pelo ble.sh"> | **ble.sh** | `scripts/apps/blesh.sh` | Editor avançado do Bash, com sugestões e autocomplete baseado no histórico. |
| <img src="https://extensions.gnome.org/extension-data/icons/icon_9184.png" height="32" alt="Logo do Advanced Media Controller"> | **Advanced Media Controller** | `scripts/apps/advanced-media-controller.sh` | Extensão GNOME com controles de mídia MPRIS no painel. |
| <img src="https://extensions.gnome.org/extension-data/icons/icon_1319_VlYFTP0.png" height="32" alt="Logo do GSConnect"> | **GSConnect** | `scripts/apps/gsconnect.sh` | Extensão GNOME compatível com KDE Connect para integração com dispositivos móveis. |
| <img src="https://cdn.simpleicons.org/gnome/4A86CF" height="32" alt="Logo do GNOME, usado pelo Vitals"> | **Vitals** | `scripts/apps/vitals.sh` | Extensão GNOME para monitoramento de recursos do sistema. |

### Detalhes por componente

- **ble.sh:** instalado em `~/.local/share/blesh`. O módulo configura o carregamento automático em sessões interativas do Bash, adicionando um bloco identificado no `~/.bashrc`. Não duplica o bloco em execuções futuras. Abra um novo terminal ou execute `source ~/.bashrc` para ativar.
- **OpenCode Desktop:** consulta a API de releases do GitHub e procura `opencode-desktop-linux-amd64.deb`. Se a API disponibilizar um digest SHA-256, o arquivo é validado antes da instalação.
- **VLC:** instalado pelo pacote `vlc` disponibilizado nos repositórios oficiais do Ubuntu.
- **LibreOffice:** instalado pelo pacote `libreoffice` disponibilizado nos repositórios oficiais do Ubuntu, incluindo os componentes da suíte de escritório.
- **Advanced Media Controller:** o módulo instala a extensão `advanced-media-controller@sanjai.com` compatível com a versão principal do GNOME Shell detectada. A ativação da extensão fica a cargo do usuário.
- **GSConnect:** o módulo instala a extensão `gsconnect@andyholmes.github.io` compatível com a versão principal do GNOME Shell detectada. A ativação e o pareamento com dispositivos ficam a cargo do usuário.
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

> [!WARNING]
> **Ubuntu 25.10 chegou ao fim do suporte padrão em julho de 2026.** Para novas instalações, prefira uma versão LTS que esteja dentro do período de suporte.

A disponibilidade de repositórios e pacotes externos pode mudar. Mesmo em uma versão listada, um fornecedor pode ainda não disponibilizar pacotes compatíveis.

## Como usar o instalador principal

### 1. Clonar o repositório

```bash
git clone https://github.com/CaioRodrigoCEVDEV/ubuntu-post-install.git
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

> [!IMPORTANT]
> **Não execute com `sudo`.** O script deve ser iniciado pelo usuário normal; ele solicita privilégios administrativos por meio de `sudo` quando necessário.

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
        ├── vlc.sh
        ├── libreoffice.sh
        ├── blesh.sh
        ├── advanced-media-controller.sh
        ├── gsconnect.sh
        └── vitals.sh
```

### Responsabilidade de cada parte

- `instalar-ambiente.sh`: valida o ambiente, prepara dependências e orquestra os módulos.
- `scripts/apps/`: contém um instalador independente por aplicativo.
- `lib/common.sh`: concentra funções reutilizadas, como validação do Ubuntu, logs, verificação de pacotes, instalação APT e instalação de extensões GNOME.

Ao adicionar uma aplicação, crie um novo módulo em `scripts/apps/` e inclua seu nome no array `APP_SCRIPTS` do instalador principal. Atualize também a tabela deste README.

## Fluxo de execução

```mermaid
flowchart TD
    A["Executar instalar-ambiente.sh"] --> B["Validar Ubuntu, arquitetura e versão"]
    B --> C["Atualizar APT e instalar dependências básicas"]
    C --> D["Executar módulos de scripts/apps/ em sequência"]
    D --> E{"Módulo concluído?"}
    E -- "Sim" --> F["Registrar em INSTALLED"]
    E -- "Não" --> G["Registrar em FAILED e continuar"]
    F --> H["Próximo módulo"]
    G --> H
    H --> I["Exibir resumo final e caminho dos logs"]
```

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
- Ativa, pareia dispositivos ou personaliza extensões GNOME (Advanced Media Controller, GSConnect e Vitals).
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
