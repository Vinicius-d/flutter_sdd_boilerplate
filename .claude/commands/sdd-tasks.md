---
description: SDD — tarefas test-first, análise de consistência e Gate 2 (fase de Tarefas)
argument-hint: <id da spec>
---

Execute somente a fase de **Tarefas** do SDD para a spec `specs/$ARGUMENTS/`.

1. Siga `docs/development-strategies/sdd/tasks.md`.
2. Crie `tasks.md` a partir do template, com cada FR em ao menos uma linha
   formal de tarefa e a ordem teste falhando → implementação → teste passando
   → integração → demonstração → refatoração.
3. Faça a análise de consistência entre spec, clarificação, plano e tarefas.
4. Peça a aprovação explícita do Gate 2 (plano + tarefas + exceções). Só
   registre o Gate 2 e promova para `planned` depois que a pessoa aprovar.
5. Rode `dart run scripts/sdd/check_specs.dart` e relate o resultado.

Não implemente.
