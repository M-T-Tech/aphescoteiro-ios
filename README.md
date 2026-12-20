<div align="center">

# ⚜️🚑 APH Escoteiro — iOS

**Atendimento Pré-Hospitalar na palma da mão, em acampamentos e atividades escoteiras.**

![iOS](https://img.shields.io/badge/iOS-17%2B-0B2350?logo=apple&logoColor=white)
![Swift](https://img.shields.io/badge/Swift-5.9-F05138?logo=swift&logoColor=white)
![SwiftUI](https://img.shields.io/badge/UI-SwiftUI-1E66D0)
![Arquitetura](https://img.shields.io/badge/arquitetura-VIP%20%2F%20Clean%20Swift-173A73)
![Status](https://img.shields.io/badge/status-MVP%20em%20desenvolvimento-A86400)

</div>

---

## 🗂️ Sumário

- [🧭 Sobre](#-sobre)
- [📱 Funcionalidades](#-funcionalidades)
- [🔧 Requisitos](#-requisitos)
- [🏁 Como rodar](#-como-rodar)
- [🎬 Modo demonstração](#-modo-demonstração)
- [🧱 Arquitetura](#-arquitetura)
- [🔐 Segurança e privacidade](#-segurança-e-privacidade)
- [✅ Testes](#-testes)

---

## 🧭 Sobre

O **APH Escoteiro** é o app dos profissionais de Atendimento Pré-Hospitalar que atuam em atividades escoteiras. Com ele, a equipe de APH:

- acompanha as atividades em que atua e responde a convites;
- encontra um jovem em segundos pelo nome ou pelo número de registro;
- consulta a ficha médica do jovem, vinda do PAXTU por meio do backend;
- registra atendimentos com sinais vitais, procedimentos e encaminhamento;
- não perde um atendimento quando a conexão do acampamento cai.

---

## 📱 Funcionalidades

| Aba | O que faz |
|---|---|
| 🏠 **Início** | Saudação, indicadores (atendimentos, atividades, pendências), atividade em andamento, ações rápidas e últimos atendimentos |
| ⛺ **Atividades** | *Minhas* (em andamento, próximas, aguardando aprovação, concluídas) e *Disponíveis*; convites com aceitar e recusar; solicitação de participação; equipe de APH e participantes |
| 🔍 **Buscar** | Busca por nome ou registro (mínimo de 3 caracteres) → perfil do jovem com alertas médicos e histórico de ocorrências |
| 🩺 **Ficha médica** | Alergias em destaque, tipo sanguíneo, condições, medicamentos, restrições alimentares e contatos de emergência com ligação direta |
| 🚑 **Ocorrências** | Histórico por dia, detalhe completo e **novo atendimento** em 2 etapas + revisão |
| 👤 **Perfil** | Dados cadastrais, alteração de senha e saída da conta |

### 📝 Novo atendimento

```mermaid
flowchart LR
    A["1. Identificação<br/>participante · atividade<br/>horário · tipo · queixa"] --> B["2. Atendimento<br/>procedimentos · sinais vitais<br/>intervenções · encaminhamento"]
    B --> C["Revisão"]
    C -->|enviar| D{Conexão?}
    D -->|ok| E["✅ Registrado"]
    D -->|falhou| F["💾 Rascunho cifrado<br/>no aparelho"]
    F -->|tentar novamente| C
```

- **Rascunho automático:** salvo e criptografado enquanto você preenche.
- **Reenvio seguro:** o mesmo `Idempotency-Key` é usado em todas as tentativas, então um reenvio não duplica o atendimento.
- **Sinais vitais validados:** FC, FR, PA, temperatura, SpO₂ e glicemia, com aviso para valores fora da faixa esperada.

---

## 🔧 Requisitos

| | Desenvolvimento | Publicação (App Store / TestFlight) |
|---|---|---|
| **Xcode** | 15.3 ou mais novo | **26 ou mais novo** (exigência da Apple desde 28/04/2026) |
| **macOS** | 14 (Sonoma) | 15.6 (Sequoia) ou mais novo |
| **iOS do app** | 17.0+ | 17.0+ |
| **XcodeGen** | 2.42+ | 2.42+ |

---

## 🏁 Como rodar

O arquivo `.xcodeproj` não fica no repositório: ele é gerado a partir do `project.yml` com o [XcodeGen](https://github.com/yonaskolb/XcodeGen).

### 1. Instale o XcodeGen

**Pelo Homebrew:**

```bash
brew install xcodegen
```

<details>
<summary>⚠️ O Homebrew falhou no macOS 14 ou no Xcode 15? Use o binário pronto</summary>

As versões novas do XcodeGen exigem Swift 6 para compilar. Com Xcode 15.x, baixe o binário já compilado:

```bash
curl -L -o /tmp/xcodegen.zip https://github.com/yonaskolb/XcodeGen/releases/download/2.42.0/xcodegen.zip
unzip -o /tmp/xcodegen.zip -d /tmp/xcodegen
xattr -dr com.apple.quarantine /tmp/xcodegen
sudo mkdir -p /usr/local/bin && sudo cp /tmp/xcodegen/xcodegen/bin/xcodegen /usr/local/bin/
```

</details>

### 2. Gere e abra o projeto

```bash
git clone https://github.com/M-T-Tech/aphescoteiro-ios.git
cd aphescoteiro-ios
xcodegen generate
open APHEscoteiro.xcodeproj
```

### 3. Rode

Escolha um simulador de iPhone e aperte **⌘R**. Se o Xcode pedir assinatura, selecione o seu *Team* em **Signing & Capabilities**.

> 💡 A primeira execução no simulador é mais lenta. Nas seguintes, o app abre em poucos segundos.

> ℹ️ O `Info.plist` também é gerado pelo XcodeGen. Para mudar nome, versão ou URL da API, edite o `project.yml` e rode `xcodegen generate` de novo.

---

## 🎬 Modo demonstração

Em **Debug**, o app usa **dados fictícios** (Workers de mock). Nenhum dado real de jovens é usado.

| Ação | Resultado |
|---|---|
| Login com qualquer e-mail válido | Entra como *Ana Paula Ribeiro* |
| Login com `erro@aph.com` | Credenciais inválidas |
| Login com `offline@aph.com` | Sem conexão |
| Ficha do registro `6789012` | Ficha médica indisponível |
| Ficha do registro `7890123` | PAXTU fora do ar |
| Queixa principal contendo `#offline` | Falha de envio (testa rascunho e reenvio) |

Para usar o **backend real**, adicione `-useRealAPI` em *Product → Scheme → Edit Scheme → Run → Arguments* e ajuste `APIBaseURL` no `project.yml`.

---

## 🧱 Arquitetura

**VIP (Clean Swift)** adaptada para SwiftUI, com um módulo independente por funcionalidade.

```mermaid
flowchart LR
    V[View<br/>SwiftUI] -->|interação| VC[ViewController<br/>@Observable]
    VC -->|Request| I[Interactor<br/>regras de negócio]
    I -->|chama| W[Worker<br/>API real · mock]
    I -->|Response| P[Presenter<br/>formatação]
    P -->|ViewModel| VC
    VC -->|estado| V
    R[Router] -.monta a cena.-> V
```

| Camada | Responsabilidade |
|---|---|
| **View** | Interface em SwiftUI; só exibe e captura interações |
| **ViewController** | Adaptador `@Observable` entre SwiftUI e VIP; guarda o estado da tela |
| **Interactor** | Casos de uso, validações e regras de negócio |
| **Presenter** | Transforma respostas em ViewModels prontos para exibir |
| **Worker** | Comunicação com a API, com uma versão real e uma de mock |
| **Router** | Monta a cena (configurator) e define os destinos de navegação |
| **Models** | `Request`, `Response` e `ViewModel` de cada cena |

### 📁 Estrutura

```
APHEscoteiro/
├── App/                  Entrada, rotas, tab bar e injeção de dependências
├── Core/
│   ├── DesignSystem/     Cores, tipografia e componentes reutilizáveis
│   ├── Network/          APIClient (URLSession + async/await), erros
│   ├── Security/         Keychain, sessão e rascunho cifrado
│   ├── Models/           Modelos do contrato v1
│   ├── Mocks/            Dados fictícios e "backend" em memória
│   └── Utilities/        Datas, validações, formatação de erros
├── Features/
│   ├── Authentication/   Login e recuperação de senha
│   ├── Dashboard/        Início
│   ├── Activities/       Lista, detalhe e convites
│   ├── Participants/     Busca, perfil do jovem, participantes da atividade
│   ├── MedicalRecord/    Ficha médica
│   ├── Occurrences/      Histórico, detalhe e novo atendimento
│   └── Profile/          Perfil e alteração de senha
└── Resources/            Assets (cores, ícone, logo)
APHEscoteiroTests/        Testes unitários (XCTest)
```

### 🎨 Design System

| Cor | Uso |
|---|---|
| ![](https://img.shields.io/badge/%20-%20-0B2350) `#0B2350` azul-marinho | Cor principal, cabeçalhos |
| ![](https://img.shields.io/badge/%20-%20-1E66D0) `#1E66D0` azul | Ações e destaques |
| ![](https://img.shields.io/badge/%20-%20-E3EEFC) `#E3EEFC` azul-claro | Fundos e indicadores |
| ![](https://img.shields.io/badge/%20-%20-D32F2F) `#D32F2F` vermelho | Alertas médicos e erros |

Os componentes ficam em `Core/DesignSystem`: `AppButton`, `AppTextField`, `StatusBadge`, `AlertBanner`, `StatTile`, estados de carregamento, erro e vazio, entre outros. Os botões têm 52 pt de altura, para facilitar o toque com luvas ou à noite.

---

## 🔐 Segurança e privacidade

- 🔑 **Tokens no Keychain**, só neste aparelho, com renovação automática de sessão.
- 🔒 **Somente HTTPS**: o cliente de rede recusa outros esquemas.
- 🩺 **Ficha médica não é salva** no aparelho e fica oculta no seletor de apps.
- 💾 **Rascunho de atendimento cifrado** (AES-GCM, chave no Keychain, arquivo com proteção completa).
- 🚪 **Sair da conta** apaga tokens e rascunhos.
- 🛡️ **Permissões vêm do backend**: o app só mostra jovens das atividades em que o profissional está aprovado.

---

## ✅ Testes

No Xcode, **⌘U**. Pelo Terminal (troque o nome pelo de um simulador instalado):

```bash
xcodebuild test -scheme APHEscoteiro -destination 'platform=iOS Simulator,name=iPhone 15'
```
 Os testes cobrem:

- `LoginInteractor` e `LoginPresenter`: validação, sucesso e erro;
- validação do novo atendimento: campos obrigatórios, encaminhamento e faixas de sinais vitais;
- conversão do formulário para o contrato da API;
- mapeamento de erros (ProblemDetails, status HTTP, falta de conexão) e leitura de datas.
