---
description: SDD — resolver ambiguidades e preparar o Gate 1 (fase de Clarificação)
argument-hint: <id da spec>
---

Execute somente a fase de **Clarificação** do SDD para a spec `specs/$ARGUMENTS/`.

1. Siga `docs/development-strategies/sdd/clarify.md`.
2. Pergunte uma decisão por vez, com opções e recomendação, priorizando escopo,
   contrato, dados persistidos, segurança e compatibilidade.
3. Registre cada decisão em `clarification.md` (`CQ-nnn`) e incorpore-a em
   `spec.md`.
4. Ao final, peça a aprovação explícita do Gate 1. Só registre o Gate 1 e
   promova o status para `clarified` depois que a pessoa aprovar.
5. Rode `dart run scripts/sdd/check_specs.dart` e relate o resultado.

Não planeje nem implemente.
