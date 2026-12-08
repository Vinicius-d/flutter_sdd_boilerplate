# Catálogo de specs

As specs são contratos vivos centralizados em
`specs/YYYY-MM-DD-<domínio>-<capacidade>-<objetivo>/`. O frontmatter de
`spec.md` é a fonte única dos metadados (id, título, domínio, status, aliases,
resumo e caminhos de código).

## Descoberta

Procure por título, domínio, capacidade, objetivo, aliases (inclusive o código
do card, como `PROJ-123`) ou `code_paths` no frontmatter de `specs/*/spec.md`.
O diretório não depende de conhecer previamente o caminho do código afetado.

## Exemplo

`2026-12-08-home-status-exibir-estado-api` é a spec de referência do
boilerplate: percorre todas as fases até `validated` para a feature `home`. Ela
é **didática**: as aprovações registradas ilustram o formato e não representam
uma aprovação real. Ao adotar o boilerplate, apague-a ou marque-a como
`abandoned` com justificativa (item do `BOOTSTRAP.md`).

## Manutenção

- Este README contém apenas convenções de organização e descoberta. Não mantenha
  uma lista individual de specs aqui; criar uma spec não exige atualizar este
  arquivo.
- Crie specs a partir dos [templates](../docs/development-strategies/sdd/templates/)
  seguindo a [fase de especificação](../docs/development-strategies/sdd/specify.md).
- Mantenha título, aliases, resumo e status atualizados no frontmatter.
- Não reutilize IDs removidos.
- Relacione substituições no frontmatter por `related_specs` e `supersedes`.
- Use os estados definidos no [ciclo de vida](../docs/development-strategies/sdd/README.md#estados).
- `.claude/worktrees/` não faz parte deste catálogo.

## Identidade

`id` é igual ao diretório completo (`created_at` + `"-"` + `slug`). A criação é
real, válida no calendário e imutável; `updated_at`, aprovação e merge não mudam
a identidade. Mesma data com slugs distintos e mesmo slug em datas distintas são
permitidos. Relações usam IDs completos existentes no catálogo.

## Verificação

```bash
dart run scripts/sdd/check_specs.dart
```

O checker é somente leitura e também roda no gate `static` e no `pr-gate`.
