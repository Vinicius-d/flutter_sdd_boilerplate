---
description: SDD — criar ou revisar a spec de uma mudança (fase de Especificação)
argument-hint: <intenção, card ou issue>
---

Execute somente a fase de **Especificação** do SDD para: $ARGUMENTS

1. Confirme pelo roteador (`docs/development-strategies/README.md`) que a
   mudança exige SDD; se não exigir, diga isso e pare.
2. Siga `docs/development-strategies/sdd/specify.md` e a constituição
   (`docs/development-strategies/sdd/constitution.md`).
3. Procure specs relacionadas em `specs/*/spec.md` antes de criar outra.
4. Crie `spec.md` e `checklists/specification.md` a partir de
   `docs/development-strategies/sdd/templates/`, com a data real de hoje.
5. Liste as questões de clarificação que encontrar; não as responda por conta
   própria.
6. Rode `dart run scripts/sdd/check_specs.dart` e relate o resultado.

Não planeje nem implemente. Não registre revisão nem aprovação em nome de uma
pessoa sem que ela a declare explicitamente.
