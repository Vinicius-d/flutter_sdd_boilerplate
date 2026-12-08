---
description: SDD — evidências, convergência e Gate 3 (fase de Validação)
argument-hint: <id da spec>
---

Execute somente a fase de **Validação** do SDD para a spec `specs/$ARGUMENTS/`.

1. Confirme que a spec está `validating` e todas as tarefas `[x]`.
2. Siga `docs/development-strategies/sdd/validate.md`.
3. Rode os testes direcionados e `dart run scripts/quality/check.dart all`;
   registre comando, data e resultado real em `validation.md`.
4. Preencha a matriz FR → tarefa → evidência (uma linha `PASS` por FR) e as
   demonstrações das histórias, com escalas de fonte e plataformas.
5. Percorra o loop de convergência até não haver divergências.
6. Peça o veredito do Gate 3. Só registre `aprovado` e promova para `validated`
   depois que a pessoa declarar a aprovação (ou que o merge vale como Gate 3).
