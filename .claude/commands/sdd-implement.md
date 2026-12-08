---
description: SDD — implementar as tarefas aprovadas em incrementos test-first
argument-hint: <id da spec> [tarefa]
---

Execute a fase de **Implementação** do SDD para `specs/$ARGUMENTS`.

1. Confirme que a spec está `planned` (ou `implementing`) e o Gate 2 aprovado e
   válido; se não, pare.
2. Siga `docs/development-strategies/sdd/implement.md` e o `CLAUDE.md`.
3. Para cada tarefa: teste falhando (confirme a falha) → mínimo para passar →
   teste direcionado verde → integração → demonstração → refatoração. Marque
   `[x]` só quando o critério de conclusão for atendido.
4. Descoberta de comportamento ou escopo: pare e atualize primeiro `spec.md`.
5. Ao concluir todas as tarefas, rode `dart run scripts/quality/check.dart all`
   e promova para `validating`.

Não faça commit, push, build de release nem altere `version` sem pedido
explícito.
