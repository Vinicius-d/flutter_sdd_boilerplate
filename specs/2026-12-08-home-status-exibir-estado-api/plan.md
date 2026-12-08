# Plano — 2026-12-08-home-status-exibir-estado-api

## Resumo técnico

Feature `home` em Clean Architecture: o data source chama o client gerado
(`AppStatusClient`) via `guardApiCall`, o repositório converte exceções em
`Failure`, o use case `GetAppStatus` alimenta o `HomeBloc`, e a `HomePage` só
renderiza o estado e dispara eventos. Falhas viram texto do i18n por
`Failure.localized`.

## Contexto técnico

- **Flutter/Dart:** Flutter 3.50.1, Dart 3.14.0; `sdk: ^3.14.0`.
- **Plataformas:** Android e iOS; flavors `dev`/`prod` não mudam o comportamento.
- **Dependências:** existentes (`flutter_bloc`, `go_router`, `get_it`, `dio`,
  `retrofit`, `dartz`, `equatable`, `slang`); nenhuma nova.
- **Camadas:** página/widgets, `HomeBloc`, `GetAppStatus`, `AppStatusRepo`,
  `AppStatusRemoteDataSource`, rota `home`, registros no `service_locator.dart`.
- **Persistência no aparelho:** não aplicável.
- **Contratos:** `GET /api/status` no snapshot OpenAPI; `screen_view` `home`.
- **Testes:** unitários (repo, use case, data source com `FakeHttpAdapter`),
  `bloc_test`, widget e escala de fonte.
- **Restrições:** i18n obrigatório, fonte dinâmica, sem texto técnico na UI.

## Constitution Check — pré-design

| Princípio/gate                         | Resultado | Evidência ou exceção                              |
| -------------------------------------- | --------- | ------------------------------------------------- |
| I. Intenção antes da implementação     | PASS      | Gate 1 registrado em `clarification.md`.          |
| II. Uma fonte vigente                  | PASS      | Decisões CQ-001 e CQ-002 incorporadas em `spec.md`. |
| III. Rastreabilidade                   | PASS      | FRs mapeados abaixo para abordagem e evidência.   |
| IV. Test-first e incremental           | PASS      | Estratégia test-first por camada.                 |
| V. Qualidade, segurança e dados        | PASS      | Sem dados persistidos; mensagens via i18n.        |
| VI. Neutralidade e contexto sob demanda | PASS     | Somente CLAUDE.md, qualidade e contrato carregados. |
| VII. Clareza e operação segura         | PASS      | Caminhos declarados em `code_paths`.              |

## Pesquisa e decisões

- `research.md` — não necessária: nenhuma alternativa material ao padrão do
  `CLAUDE.md`.

## Estrutura afetada

```text
contracts/backend-openapi.json
lib/core/api/{app_api_factory,auth_token_interceptor,guard_api_call}.dart
lib/core/commons/{failure_message.dart,widgets/error_view.dart,widgets/primary_button.dart}
lib/core/routes/{app_routes,app_router,app_route_observer}.dart
lib/home/{domain,data,presentation}/
lib/i18n/{common,home}_pt_BR.i18n.csv
test/home/, test/core/
```

## Design

### Componentes e responsabilidades

- `AppStatusRemoteDataSourceImpl`: chama o client, converte DTO → `AppStatus`;
  lança `ApiException`/`NetworkException`.
- `AppStatusRepoImpl`: converte exceções em `ApiFailure`/`NetworkFailure`.
- `GetAppStatus`: delega ao repositório.
- `HomeBloc`: `HomeStatusRequested` → `loading` → `success`/`failure`.
- `HomePage`: indicador, `AppStatusCard` ou `ErrorView` conforme o estado.

### Contratos e dados

`AppStatusResponseDto { status, version }`, ambos obrigatórios. Sem dados no
aparelho, sem compatibilidade com versões anteriores a considerar.

### Fluxo

Rota `home` cria o `HomeBloc` e dispara `HomeStatusRequested` → use case →
repositório → data source → client. Erros retornam como `Left<Failure>` e viram
estado `failure`; "Tentar novamente" dispara o mesmo evento.

## Mapeamento de requisitos

| Requisito | Abordagem                                         | Evidência planejada                         |
| --------- | ------------------------------------------------- | ------------------------------------------- |
| FR-001    | Data source + repo + use case + Bloc + card       | Testes de data source, repo, Bloc e página  |
| FR-002    | Estados `initial`/`loading` com indicador         | Teste do Bloc (emite `loading`)             |
| FR-003    | `Failure.localized` por tipo de falha             | Teste de widget sem texto técnico           |
| FR-004    | `ErrorView` dispara `HomeStatusRequested`         | Teste de widget com toque no botão          |
| FR-005    | `AppRouteObserver` com nome da rota               | Teste do observer                           |

## Estratégia test-first

1. Testes do repositório e do data source falhando (classes inexistentes);
2. implementação mínima das camadas de dados;
3. testes passando;
4. Bloc e página com testes, rota e registros no `service_locator.dart`;
5. demonstração por teste de widget e de escala de fonte;
6. refatoração (helpers `pump_app` e `FakeHttpAdapter`).

## Gates

- `dart run scripts/quality/check.dart all`. Build Android não aplicável à
  feature (sem mudança nativa); coberto pelo `pr-gate`.

## Riscos, rollout e rollback

| Risco                         | Mitigação                         | Rollback/contingência          |
| ----------------------------- | --------------------------------- | ------------------------------ |
| Contrato de exemplo divergente | Substituir na adoção (BOOTSTRAP) | Remover a feature `home`       |

## Constitution Check — pós-design

| Princípio/gate                     | Resultado | Evidência ou exceção                            |
| ---------------------------------- | --------- | ----------------------------------------------- |
| I. Intenção antes da implementação | PASS      | Design restrito aos FRs aprovados.              |
| IV. Test-first e incremental       | PASS      | Cada camada com teste antes da implementação.   |
| V. Qualidade, segurança e dados    | PASS      | Nenhum texto técnico na UI; sem persistência.   |

## Complexidade e desvios

| Necessidade   | Impacto | Alternativa mais simples rejeitada | Aprovação |
| ------------- | ------- | ---------------------------------- | --------- |
| Nenhum desvio | —       | —                                  | —         |
