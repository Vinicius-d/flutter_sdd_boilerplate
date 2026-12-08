# Fase: Clarificação

## Propósito

Resolver ambiguidades de alto impacto antes do design técnico e obter aprovação
humana da intenção vigente.

## Entradas

- `spec.md` no estado `specified`;
- `checklists/specification.md` concluída;
- constituição vigente;
- dúvidas de stakeholders, revisão e contexto aplicável.

## Saídas

- `clarification.md` baseado em [`templates/clarification.md`](templates/clarification.md);
- `spec.md` atualizado com cada decisão comportamental;
- Gate 1 registrado;
- status `clarified` no frontmatter.

## Priorização das perguntas

Pergunte primeiro o que pode alterar escopo, contrato com a API, dados
persistidos, segurança, privacidade de dados sensíveis, compatibilidade com
versões instaladas, arquitetura ou critério de sucesso. Depois trate UX, textos
e preferências. Não bloqueie por detalhe que possa ser assumido com baixo risco:
registre hipótese explícita e sua forma de validação.

Faça perguntas curtas, uma decisão por vez, oferecendo opções e recomendação
quando houver base. Evite entrevistas extensas sobre decisões reversíveis do
plano.

## Procedimento

1. Examine spec, checklist, constituição e contratos relacionados.
2. Liste ambiguidades e classifique impacto e urgência.
3. Pergunte somente o que não pode ser inferido com segurança.
4. Para cada resposta, registre ID (`CQ-001`), data, pergunta, decisão, razão,
   alternativas e seções afetadas.
5. Atualize imediatamente `spec.md`; `clarification.md` é log auditável, não uma
   segunda fonte vigente.
6. Revise consistência entre objetivos, fora de escopo, histórias, requisitos e
   sucesso.
7. Liste hipóteses remanescentes e confirme que nenhuma é crítica.
8. Solicite aprovação explícita de `spec.md` e `clarification.md`.
9. Registre aprovador, data ISO, artefatos, referência da aprovação e
   observações.
10. Promova o status da spec para `clarified`.

## Gate 1 — Clarificação aprovada

A aprovação é válida quando:

- o aprovador é uma pessoa ou função autorizada;
- a intenção aprovada está refletida em `spec.md`;
- ambiguidades críticas estão resolvidas;
- riscos aceitos e hipóteses remanescentes estão explícitos;
- artefatos e data são identificáveis;
- observações registram condições reais ou "nenhuma", sem placeholders.

Se o escopo mudar depois, invalide aprovações afetadas, retorne ao primeiro
estado necessário e reconcilie os artefatos downstream.
