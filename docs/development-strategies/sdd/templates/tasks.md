# Tarefas — <ID e título>

## Convenções

- `[P]`: paralelizável sem conflito de arquivo, recurso ou dependência.
- `[US-nnn]`, `[FR-nnn]`, `[NFR-nnn]`: rastreabilidade.
- Caminhos partem da raiz do repositório.
- Uma tarefa só é marcada `[x]` após atender seu critério de conclusão.

## Fase 1 — Setup e fundações

- [ ] T001 [FR-001] <ação objetiva e caminho>

## Fase 2 — Incremento test-first <história>

- [ ] T002 [US-001] [FR-002] Escrever teste falhando para <comportamento> em `test/<módulo>/...`
- [ ] T003 [US-001] [FR-002] Confirmar falha esperada com `flutter test <arquivo>`
- [ ] T004 [US-001] [FR-002] Implementar mínimo em `lib/<módulo>/...`
- [ ] T005 [US-001] [FR-002] Confirmar teste direcionado passando
- [ ] T006 [US-001] [FR-002] Integrar <rota, BlocProvider, service_locator, i18n>
- [ ] T007 [US-001] [SC-001] Demonstrar <critério observável>
- [ ] T008 [US-001] [FR-002] Refatorar mantendo testes verdes

## Fase final — Convergência

- [ ] T009 [FR-001] Atualizar documentação, i18n, `CHANGELOG.md` e catálogo afetados
- [ ] T010 [SC-001] Executar `dart run scripts/quality/check.dart all` e registrar `validation.md`
- [ ] T011 [SC-001] Reconciliar spec, plano, tarefas, implementação e evidências

## Cobertura

| Requisito | Tarefas    | Evidência esperada |
| --------- | ---------- | ------------------ |
| FR-001    | T001, T009 | <evidência>        |

Somente referências presentes nas linhas formais de tarefa contam como cobertura; menções nesta matriz ou em texto narrativo não substituem uma tarefa.

## Dependências e paralelismo

- <ordem, bloqueios, grupos `[P]` e sequência entre app e backend>.

## Análise de consistência

- **Status:** pendente | aprovada | bloqueada
- **Revisor:** <pessoa ou função>
- **Data:** `AAAA-MM-DD`
- **Lacunas:** <nenhuma ou lista>

## Gate 2 — Plano e tarefas aprovados

- **Status:** pendente | aprovado | rejeitado
- **Aprovador:** <pessoa ou função>
- **Data:** `AAAA-MM-DD`
- **Artefatos aprovados:** `research.md`, `plan.md`, `tasks.md`
- **Referência:** <link, commit ou registro explícito da sessão>
- **Exceções:** <nenhuma ou lista aprovada>
