# Tarefas — 2026-12-08-home-status-exibir-estado-api

## Convenções

- `[P]`: paralelizável sem conflito de arquivo, recurso ou dependência.
- `[US-nnn]`, `[FR-nnn]`, `[NFR-nnn]`: rastreabilidade.
- Caminhos partem da raiz do repositório.
- Uma tarefa só é marcada `[x]` após atender seu critério de conclusão.

## Fase 1 — Setup e fundações

- [x] T001 [FR-001] Registrar `GET /api/status` no snapshot `contracts/backend-openapi.json` via `scripts/openapi/sync.dart`
- [x] T002 [FR-003] Criar exceções e failures em `lib/core/errors/` e `guardApiCall` em `lib/core/api/guard_api_call.dart`

## Fase 2 — Incremento test-first US-001

- [x] T003 [US-001] [FR-001] Escrever testes falhando em `test/home/data/` (data source com `FakeHttpAdapter` e repositório)
- [x] T004 [US-001] [FR-001] Confirmar falha esperada com `flutter test test/home/data`
- [x] T005 [US-001] [FR-001, FR-003] Implementar data source e repositório em `lib/home/data/`
- [x] T006 [US-001] [FR-001, FR-002] Escrever teste do Bloc em `test/home/presentation/home/bloc/` e implementar `HomeBloc` e `GetAppStatus`
- [x] T007 [US-001] [FR-001, NFR-002] Implementar `HomePage` e `AppStatusCard` com textos em `lib/i18n/home_pt_BR.i18n.csv`
- [x] T008 [US-001] [FR-001, FR-005, NFR-003] Integrar rota `home` em `lib/core/routes/app_router.dart` e registros em `lib/core/di/service_locator.dart`
- [x] T009 [US-001] [FR-005] Testar o screen tracking em `test/core/routes/app_route_observer_test.dart`

## Fase 3 — Incremento test-first US-002

- [x] T010 [US-002] [FR-003, FR-004] Escrever teste de widget falhando em `test/home/presentation/home/home_page_test.dart`
- [x] T011 [US-002] [FR-003, FR-004] Implementar `Failure.localized` e `ErrorView` em `lib/core/commons/`
- [x] T012 [US-002] [NFR-001] Testar escalas de fonte em `test/home/presentation/home/home_page_text_scale_test.dart`

## Fase final — Convergência

- [x] T013 [FR-001] Atualizar `CHANGELOG.md` e documentação do contrato
- [x] T014 [SC-001, SC-002] Executar `dart run scripts/quality/check.dart all` e registrar `validation.md`
- [x] T015 [SC-001] Reconciliar spec, plano, tarefas, implementação e evidências

## Cobertura

| Requisito | Tarefas                  | Evidência esperada                      |
| --------- | ------------------------ | --------------------------------------- |
| FR-001    | T001, T003–T008, T013    | Testes de data source, repo, Bloc, página |
| FR-002    | T006                     | `home_bloc_test.dart`                   |
| FR-003    | T002, T005, T010, T011   | `home_page_test.dart`, `app_status_repo_impl_test.dart` |
| FR-004    | T010, T011               | `home_page_test.dart`                   |
| FR-005    | T008, T009               | `app_route_observer_test.dart`          |

Somente referências presentes nas linhas formais de tarefa contam como cobertura; menções nesta matriz ou em texto narrativo não substituem uma tarefa.

## Dependências e paralelismo

- T001–T002 antes das demais; T003–T005 antes de T006; T010–T011 dependem de
  T007. Sem grupos `[P]`: as tarefas tocam arquivos compartilhados.

## Análise de consistência

- **Status:** aprovada
- **Revisor:** maintainer do boilerplate (revisão ilustrativa da spec de exemplo)
- **Data:** `2026-12-08`
- **Lacunas:** nenhuma

## Gate 2 — Plano e tarefas aprovados

- **Status:** aprovado
- **Aprovador:** maintainer do boilerplate (aprovação ilustrativa da spec de exemplo)
- **Data:** `2026-12-08`
- **Artefatos aprovados:** `plan.md`, `tasks.md`
- **Referência:** specs/README.md, seção Exemplo (spec didática, sem aprovação real)
- **Exceções:** nenhuma
