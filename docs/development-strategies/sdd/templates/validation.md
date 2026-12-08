# Validação — <ID e título>

## Estado

- **Spec:** `spec.md`
- **Status:** pendente | em andamento | aprovado | rejeitado | bloqueado
- **Constituição:** <versão>
- **Data:** `AAAA-MM-DD`
- **Executor/revisor:** <pessoa ou função>
- **Commit:** <hash ou não disponível>

## Resumo do resultado

<Veredito objetivo, escopo validado e limitações.>

## Conclusão das tarefas

- **Concluídas:** <quantidade>
- **Pendentes:** <quantidade>
- **Evidência:** `tasks.md`

## Evidências por requisito

| Requisito | Tarefas | Evidência                      | Resultado                        |
| --------- | ------- | ------------------------------ | -------------------------------- |
| FR-001    | T001    | <teste, arquivo, demonstração> | PASS/FAIL/BLOCKED/NOT_APPLICABLE |

Para promoção a `validated`, cada FR deve possuir exatamente uma linha própria nesta matriz com resultado final `PASS`; linhas duplicadas ou conflitantes, ocorrências fora desta seção e resultados `FAIL` ou `BLOCKED` não constituem evidência final.

## Histórias e critérios de aceitação

| História/cenário   | Demonstração                                         | Resultado |
| ------------------ | ---------------------------------------------------- | --------- |
| US-001 / cenário 1 | <passos, plataforma, escala de fonte e resultado>    | PASS/FAIL |

## Comandos executados

| Comando exato                                 | Data       | Resultado                        | Evidência/observação |
| --------------------------------------------- | ---------- | -------------------------------- | -------------------- |
| `dart run scripts/quality/check.dart all`     | AAAA-MM-DD | PASS/FAIL/BLOCKED/NOT_APPLICABLE | <saída relevante>    |

## Validações estruturais e documentais

- **Estrutura da spec e catálogo:** <resultado do checker SDD e da revisão>.
- **Links:** <resultado>.
- **i18n e código gerado:** <CSVs alterados, `dart run slang`, textos sem hardcode>.
- **Acessibilidade:** <testes de escala de fonte ou não aplicável>.
- **Configuração e números:** <`.env.example`, Remote Config, constantes nomeadas ou não aplicável>.
- **Confronto da entrega:** <coerência entre diff, requisitos, configuração e documentação>.
- **UTF-8 e acentuação:** <resultado>.
- **Alterações fora de escopo:** <resultado>.
- **Publicação e dados de produção:** <nenhuma publicação, release, tag ou alteração em dados de produção sem autorização, ou autorização e evidência>.

## Constitution Check final

| Princípio/gate                     | Resultado | Evidência ou desvio aprovado |
| ---------------------------------- | --------- | ---------------------------- |
| I. Intenção antes da implementação | PASS/FAIL | <evidência>                  |

## Convergência

- **Divergências encontradas:** <nenhuma ou lista>.
- **Artefatos reabertos:** <nenhum ou lista>.
- **Reexecuções:** <nenhuma ou lista>.

## Limitações e riscos residuais

| Limitação/risco | Impacto | Responsável | Aceite |
| --------------- | ------- | ----------- | ------ |
| Nenhum          | —       | —           | —      |

## Gate 3 — Convergência validada

- **Veredito:** pendente | aprovado | aprovado com risco aceito | rejeitado | bloqueado
- **Aprovador:** <pessoa ou função>
- **Data:** `AAAA-MM-DD`
- **Escopo aprovado:** <requisitos e artefatos>
- **Riscos aceitos:** <nenhum ou lista>
- **Observações:** <nenhuma ou condições; quando o merge for a aprovação, citar a PR e dizer que o veredito vale a partir do merge>
