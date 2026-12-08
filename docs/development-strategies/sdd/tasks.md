# Fase: Tarefas

## Propósito

Decompor o plano em incrementos executáveis, rastreáveis e test-first, analisar
consistência e obter autorização humana para implementar.

## Entradas

- spec e clarificação aprovadas;
- `research.md` aplicável;
- `plan.md` com Constitution Check aprovado;
- requisitos e estratégia de validação.

## Saídas

- `tasks.md` baseado em [`templates/tasks.md`](templates/tasks.md);
- matriz de cobertura requisito → tarefa → evidência;
- análise de consistência;
- Gate 2 registrado;
- status `planned`.

## Formato

Cada item usa:

```text
- [ ] T001 [P?] [US-001] [FR-001, NFR-001] ação objetiva em caminho/esperado
```

- ID sequencial e imutável;
- `[P]` somente quando pode executar em paralelo sem disputar arquivo, recurso
  ou pré-condição;
- história e requisitos aplicáveis;
- verbo, resultado e caminho ou artefato esperado, a partir da raiz;
- critério de conclusão no detalhe da tarefa quando o título não bastar.

## Ordem test-first obrigatória

Para cada incremento comportamental, ordene tarefas como:

1. **Teste falhando:** descreva o comportamento em `test/<módulo>/...` e confirme
   a falha pela razão esperada com `flutter test <arquivo>`.
2. **Implementação mínima:** altere somente o necessário para passar.
3. **Teste passando:** execute o teste direcionado e registre o resultado.
4. **Integração:** conecte rota, `BlocProvider`, registro no `service_locator`,
   i18n (`dart run slang`) ou contrato.
5. **Demonstração:** prove o critério de aceitação em uso (teste de widget,
   execução no emulador com `--flavor dev` ou captura registrada).
6. **Refatoração:** melhore estrutura mantendo testes verdes.

Documentação puramente normativa pode usar revisão estrutural, checker SDD e
demonstração manual em vez de teste unitário. A exceção deve estar explícita no
plano; código comportamental não recebe teste pós-implementação por
conveniência.

## Procedimento

1. Agrupe por setup, fundações, histórias/incrementos e encerramento.
2. Garanta que cada história P1 possa ser implementada e demonstrada
   independentemente.
3. Referencie cada FR em ao menos uma linha formal de tarefa (`- [ ] Tnnn` ou
   `- [x] Tnnn`) e cada tarefa comportamental em um teste anterior; menções em
   matrizes ou texto narrativo não contam como cobertura.
4. Marque dependências, pontos paralelos e riscos operacionais, incluindo a
   ordem entre app e backend quando o contrato mudar (o app publicado convive
   com o backend antigo e o novo).
5. Inclua atualização de docs, i18n, `CHANGELOG.md` e evidências no mesmo
   incremento.
6. Execute análise de consistência entre spec, clarificação, pesquisa, plano e
   tarefas; registre status `aprovada`, revisor, data ISO e lacunas.
7. Resolva lacunas, duplicações, sequências inválidas e violações
   constitucionais.
8. Solicite aprovação explícita do Gate 2.

## Gate 2 — Plano e tarefas aprovados

Registre status, aprovador, data, artefatos, referência e exceções. A spec só
alcança `planned` quando:

- todos os FRs têm cobertura de tarefa e evidência planejada;
- testes precedem implementações comportamentais;
- a análise de consistência não possui bloqueadores;
- gates, limitações e riscos estão claros;
- plano e tarefas receberam aprovação humana.

Mudança posterior de escopo invalida a parte afetada do gate e retorna ao
primeiro estado necessário.
