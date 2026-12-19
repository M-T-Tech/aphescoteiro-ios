# APH Escoteiro — iOS

App iOS (SwiftUI, iOS 17+) para profissionais de Atendimento Pré-Hospitalar em atividades escoteiras: atividades, busca de jovens, ficha médica (via PAXTU, intermediada pelo backend) e registro de atendimentos.

## Como abrir

```bash
brew install xcodegen
xcodegen generate
open APHEscoteiro.xcodeproj
```

Em **Debug** o app roda com dados fictícios (Workers de mock). Para usar o backend, adicione o argumento `-useRealAPI` no scheme e ajuste `APIBaseURL` em `project.yml`.

### Atalhos do modo demonstração

| Ação | Resultado |
|---|---|
| Login com qualquer e-mail válido | Entra como "Ana Paula Ribeiro" |
| Login com `erro@aph.com` / `offline@aph.com` | Credenciais inválidas / sem conexão |
| Ficha do registro `6789012` | Ficha indisponível |
| Ficha do registro `7890123` | PAXTU fora do ar |
| Queixa principal contendo `#offline` | Falha de envio (testa rascunho + reenvio) |

## Arquitetura (VIP / Clean Swift adaptada para SwiftUI)

Cada cena tem `Models` (Request/Response/ViewModel), `Interactor` (regras), `Presenter` (formatação), `ViewController` (adaptador `@Observable` entre SwiftUI e VIP), `View`, `Router` (monta a cena e define destinos) e `Worker` (API real + mock).

```
APHEscoteiro/
├── App/            AppRouter (rotas, tab bar, coordenação), DependencyContainer
├── Core/           DesignSystem, Network, Security, Models, Mocks, Utilities
└── Features/       Authentication, Dashboard, Activities, Participants,
                    MedicalRecord, Occurrences, Profile
```

## Telas

- **Login** com recuperação de senha e aviso de sessão expirada.
- **Início**: saudação, indicadores, atividade em andamento, ações rápidas, últimos atendimentos.
- **Atividades**: minhas (em andamento, próximas, aguardando aprovação, concluídas) e disponíveis; convites; detalhe com aceitar, recusar ou solicitar participação; equipe; participantes da atividade.
- **Buscar**: por nome ou registro (mínimo de 3 caracteres, com debounce) → perfil do jovem com alertas e histórico.
- **Ficha médica**: alergias em destaque, tipo sanguíneo, condições, medicamentos, restrições e contatos com ligação direta. A ficha não é guardada e fica oculta no seletor de apps.
- **Ocorrências**: histórico por dia, detalhe completo e **novo atendimento** em 2 etapas + revisão, com sinais vitais validados, autosave em rascunho cifrado (AES-GCM, chave no Keychain) e reenvio com `Idempotency-Key`.
- **Perfil**: dados cadastrais, alteração de senha, saída (apaga tokens e rascunho).

## Contrato

Segue o contrato v1 (docs do projeto): erros em ProblemDetails com `code` (`forbidden`, `medical_record_unavailable`, `paxtu_unavailable`), refresh de token automático e HTTPS obrigatório.

## Decisões em aberto refletidas no código

- Procedimentos: sugestões fixas + texto livre (`NewOccurrence.procedureSuggestions`).
- Sinais vitais: FC, FR, PA, temperatura, SpO₂ e glicemia, com faixas em `VitalSignsRules`.
- Configurações e privacidade no Perfil aparecem como "Em breve" (M5).
- Logo oficial: adicione uma imagem `Logo` em `Assets.xcassets`; sem ela, aparece um emblema provisório.
