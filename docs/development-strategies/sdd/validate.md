# Fase: Validação e convergência

## Propósito

Demonstrar, com evidências rastreáveis, que intenção, constituição,
implementação e operação aplicável convergem.

## Entradas

- spec no estado `validating`;
- tarefas de implementação concluídas;
- implementação integrada e demonstrações incrementais;
- estratégia de testes e gates do plano;
- [`templates/validation.md`](templates/validation.md).

## Saídas

- `validation.md` completo;
- matriz requisito → tarefa → evidência;
- limitações, riscos residuais e aceite explícitos;
- artefatos reconciliados;
- veredito do Gate 3 e estado `validated`, ou retorno ao primeiro estado
  afetado.

## Procedimento

1. Releia a solicitação original, spec, constituição, gates e critérios de
   sucesso.
2. Confirme que as tarefas estão completas e que cada FR aparece em ao menos uma
   linha formal de tarefa.
3. Execute os testes direcionados; depois, os gates proporcionais ao risco
   descritos em [checks de qualidade](../../development-context/quality/quality-gates.md)
   (no mínimo `dart run scripts/quality/check.dart all`).
4. Para cada comando, registre comando exato, data, resultado (`PASS`, `FAIL`,
   `BLOCKED`, `NOT_APPLICABLE`) e evidência relevante.
5. Registre cada FR exatamente uma vez na matriz `## Evidências por requisito`,
   com resultado final `PASS`, para cobrir `validated`. Linhas duplicadas,
   menções narrativas e resultados `FAIL` ou `BLOCKED` não contam.
6. Demonstre histórias e critérios de aceitação; saída zero de um comando não
   substitui demonstração comportamental. Para UI, registre as escalas de fonte e
   as plataformas verificadas.
7. Verifique contratos, metadata, docs, i18n, segurança, dados no aparelho e
   publicação conforme o escopo.
8. Revise UTF-8 e acentuação das linhas alteradas.
9. Compare a implementação real com cada FR, NFR e SC, indicando tarefa e
   evidência.
10. Execute o Constitution Check final e liste desvios ou riscos aceitos.
11. Percorra o loop de convergência até não haver divergências.
12. Registre o Gate 3 e promova a spec para `validated` somente se o veredito for
    aprovado.

## Loop de convergência

Para cada lacuna:

1. classifique como falha de implementação, teste, documento, requisito ou
   plano;
2. retorne ao artefato mais antigo afetado;
3. invalide aprovação quando intenção, risco ou abordagem aprovada mudar
   materialmente;
4. crie ou reabra tarefas e aplique o ciclo test-first quando houver
   comportamento;
5. execute novamente as evidências afetadas e os gates downstream;
6. preserve no Git o histórico, mantendo nos documentos somente o estado
   vigente.

Não marque uma limitação como "aceita" sem aprovador identificável. Resultado
`BLOCKED` impede `validated` quando cobre requisito obrigatório;
`NOT_APPLICABLE` exige justificativa. Falha de baseline preexistente deve ser
registrada separadamente das regressões da mudança.

## Gate 3 — Convergência validada

O veredito pode ser:

- **aprovado:** todos os requisitos obrigatórios e gates aplicáveis atendidos;
- **aprovado com risco aceito:** somente risco não bloqueador, com responsável e
  justificativa;
- **rejeitado:** divergência ou falha conhecida;
- **bloqueado:** evidência obrigatória indisponível.

Para `validated`, o veredito deve ser exatamente `aprovado` ou `aprovado com
risco aceito`; nenhum campo obrigatório pode conter `TODO`, `TBD` ou placeholder.
O registro contém a seção `Estado` completa, aprovador, data, commit quando
disponível, escopo, riscos residuais e a declaração de que nenhuma publicação,
release ou alteração em dados de produção ocorreu sem autorização.

### Aprovação do Gate 3 pelo merge

O maintainer pode aprovar o Gate 3 pelo merge da PR que entrega a spec, sem uma
rodada de aprovação separada, quando todas as condições abaixo são verdadeiras:

1. A PR inclui o `validation.md` com o veredito `aprovado` ou `aprovado com
   risco aceito`, o aprovador identificado (quem fará o merge), a data e os
   riscos aceitos com responsável e justificativa. O campo `Observações` diz que
   o veredito vale a partir do merge e cita a PR.
2. O corpo da PR declara que o merge aprova o Gate 3 daquela spec e lista os
   riscos aceitos. O merge de uma PR sem essa declaração não aprova o Gate 3.
3. Nenhum requisito obrigatório está `BLOCKED` ou `FAIL`, e o `pr-gate` da PR
   passou.
4. Quem executa a spec só registra o veredito como aprovado depois que o
   aprovador declarou, na PR ou na conversa de trabalho, que o merge vale como
   Gate 3. Silêncio não é aprovação.

Se outra pessoa fizer o merge, ou se o conteúdo mudar depois do veredito
registrado, o aprovador reconfirma o veredito e o registro é corrigido por uma
PR de documentação.
