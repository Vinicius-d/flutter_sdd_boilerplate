# Contexto compartilhado de desenvolvimento

Conhecimento técnico reutilizável por qualquer estratégia. Estratégias
referenciam estas fontes sem duplicar procedimentos; as regras de código do app
ficam no [`CLAUDE.md`](../../CLAUDE.md).

## Tipos documentais

| Tipo      | Responsabilidade                                       |
| --------- | ------------------------------------------------------ |
| Política  | Regra normativa e durável.                             |
| Guia      | Orientação de implementação e manutenção.              |
| Contrato  | Interface com outro sistema e seu fluxo de mudança.    |
| Avaliação | Análise datada que pode perder atualidade.             |
| Histórico | Evidência preservada, não aplicável como estado atual. |

## Índice por responsabilidade

| Documento                                                               | Tipo      | Quando carregar                                                                     |
| ----------------------------------------------------------------------- | --------- | ----------------------------------------------------------------------------------- |
| [Regras de código do app (`CLAUDE.md`)](../../CLAUDE.md)                | Política  | Antes de alterar qualquer código: arquitetura, BLoC, DI, i18n e fonte dinâmica.     |
| [Checks de qualidade](quality/quality-gates.md)                         | Política  | Seleção e composição de gates, CI, hooks locais e dívidas.                          |
| [Contrato da API do backend](contracts/backend-api-contract.md)         | Contrato  | Endpoints, payloads, client gerado do OpenAPI, sync e uso nos data sources.         |
| [Segredos, dados sensíveis e dependências](security/security-policy.md) | Política  | `.env`, assinatura, credenciais, dados sensíveis em logs/Analytics e dependências.  |
| [Firebase](integrations/firebase.md)                                    | Guia      | Ligar Analytics, Crashlytics, Remote Config e Messaging às interfaces do app.       |
| [README](../../README.md)                                               | Guia      | Ambientes, flavors, comandos, scaffold e estrutura.                                 |
| [BOOTSTRAP](../../BOOTSTRAP.md)                                         | Guia      | Adaptação do boilerplate ao app; removido quando a adaptação termina.               |
| [CHANGELOG](../../CHANGELOG.md)                                         | Histórico | Mudanças por versão; registrar toda mudança relevante.                              |

## Roteamento rápido

- **Código ou arquitetura:** `CLAUDE.md` + checks de qualidade.
- **Tela ou componente:** `CLAUDE.md` (fonte dinâmica e i18n) + testes de escala.
- **Endpoint novo ou contrato alterado:** contrato da API + qualidade.
- **Autenticação, sessão, push, segredos ou dependências:** segurança + qualidade.
- **Firebase:** guia do Firebase + segurança.
- **Build, flavors, CI ou publicação:** README + qualidade.
- **Decisão histórica:** avaliação ou histórico apenas como evidência datada,
  sempre confirmada contra código e configuração atuais.

## Autoridade

- Configurações e scripts executáveis (`pubspec.yaml`, `analysis_options.yaml`,
  `scripts/`, workflows) prevalecem sobre exemplos documentais.
- Documentos que podem perder atualidade são classificados como avaliação ou
  histórico.
- `lib/generated/`, `lib/core/api/generated/` e `*.g.dart` são artefatos
  gerados, não documentação editável.
- `.claude/worktrees/` não é fonte canônica para novas decisões.
- Use o [roteador de estratégias](../development-strategies/README.md) antes de
  iniciar uma mudança relevante.
