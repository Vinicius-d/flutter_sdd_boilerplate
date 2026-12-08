---
description: SDD — pesquisa e plano técnico com Constitution Check (fase de Plano)
argument-hint: <id da spec>
---

Execute somente a fase de **Plano** do SDD para a spec `specs/$ARGUMENTS/`.

1. Confirme que a spec está `clarified` e o Gate 1 aprovado; se não, pare.
2. Siga `docs/development-strategies/sdd/plan.md`, lendo o código e as
   configurações reais dos módulos afetados e o `CLAUDE.md`.
3. Crie `research.md` só se houver incógnitas que mudem o design.
4. Crie `plan.md` a partir do template, com Constitution Check antes e depois
   do design, mapeamento FR → abordagem → evidência e estratégia test-first.
5. Se encontrar algo que mude o comportamento, volte à clarificação.

Não crie tarefas nem implemente; a próxima fase é `/sdd-tasks`.
