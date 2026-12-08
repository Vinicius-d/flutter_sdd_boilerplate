# Spec-Driven Development

O SDD trata a especificação como contrato vivo: a intenção aprovada governa
plano, tarefas, implementação e validação. O código expressa essa intenção e não
substitui silenciosamente a spec.

## Fluxo

```mermaid
flowchart LR
    C[Consultar Constituição] --> S[Especificação]
    S --> Q[Clarificação]
    Q --> A{Aprovação humana}
    A -->|Aprovada| P[Plano e pesquisa]
    P --> T[Tarefas]
    T --> X[Análise de consistência]
    X --> B{Aprovação humana}
    B -->|Aprovados| I[Implementação test-first]
    I --> V[Validação e convergência]
    V -->|Lacunas| T2[Revisar tarefas ou artefatos]
    T2 --> I
    V -->|Convergente| D[Validated]
```

A análise de consistência é um gate obrigatório entre tarefas e implementação,
não uma oitava fase.

## Fontes e responsabilidades

| Artefato                             | Responsabilidade                                        |
| ------------------------------------ | ------------------------------------------------------- |
| [`constitution.md`](constitution.md) | Princípios e restrições não negociáveis.                |
| [`specify.md`](specify.md)           | Criar e revisar `spec.md`.                              |
| [`clarify.md`](clarify.md)           | Resolver ambiguidades e registrar a primeira aprovação. |
| [`plan.md`](plan.md)                 | Pesquisar e definir a abordagem técnica.                |
| [`tasks.md`](tasks.md)               | Decompor o plano em incrementos test-first.             |
| [`implement.md`](implement.md)       | Executar tarefas e reconciliar descobertas.             |
| [`validate.md`](validate.md)         | Demonstrar conformidade e convergência.                 |
| [`templates/`](templates/)           | Pontos de partida dos artefatos de uma spec.            |

Em uma spec:

- `spec.md` é a única fonte vigente do comportamento e da intenção;
- `checklists/specification.md` registra a revisão da especificação;
- `clarification.md` preserva o raciocínio, mas cada decisão comportamental deve
  ser incorporada em `spec.md`;
- `research.md`, quando necessário, registra decisões, evidências e alternativas;
- `plan.md` define design e abordagem técnica;
- `tasks.md` registra a sequência executável e seu estado;
- `validation.md` registra comandos, resultados, limitações, cobertura e
  veredito;
- a implementação é o código, não um documento narrativo adicional.

## Proporção

O ciclo completo é obrigatório para as mudanças listadas no
[roteador](../README.md#seleção-por-risco). Para mudanças menores, o roteador
dispensa a spec, mas não dispensa as regras do [`CLAUDE.md`](../../../CLAUDE.md),
o teste antes da correção quando viável e os gates. Dentro de uma spec, a
profundidade de `research.md`, do plano e da validação acompanha o risco:
`research.md` é opcional e uma decisão sem alternativa real pode registrar
"nenhuma alternativa material".

## Localização e nome

As specs vivem em:

```text
specs/YYYY-MM-DD-<domínio>-<capacidade>-<objetivo>/
```

Regras:

- `YYYY-MM-DD`: data de criação válida no calendário, igual a `created_at` e
  imutável; atualização, aprovação e merge não alteram o prefixo;
- `domínio`: área de negócio ou engenharia afetada (por exemplo `home`,
  `auth`, `push`, `quality`, `delivery`);
- `capacidade`: capacidade estável relacionada à mudança;
- `objetivo`: resultado específico, preferencialmente verbo e objeto;
- segmentos em kebab-case, sem acento, objetivos e pesquisáveis;
- o diretório independe do nome do branch (por exemplo `PROJ-123-...`), que
  pode ser registrado em `branch` e em `aliases`;
- `code_paths` lista os caminhos afetados a partir da raiz do repositório.

O `id` canônico é o nome completo do diretório: data + slug. `slug` permanece
`<domínio>-<capacidade>-<objetivo>`. Specs distintas do mesmo dia coexistem sem
reservar números. Uma identidade completa duplicada exige reconciliação antes da
integração; não invente outra data para contornar a colisão.

Exemplo: `2026-12-08-home-status-exibir-estado-api`.

## Estados

| Estado         | Condição mínima                                                                                                         |
| -------------- | ----------------------------------------------------------------------------------------------------------------------- |
| `draft`        | Spec em elaboração.                                                                                                     |
| `specified`    | Spec completa e checklist de especificação aprovada.                                                                    |
| `clarified`    | Ambiguidades críticas resolvidas e Gate 1 registrado.                                                                   |
| `planned`      | Pesquisa, plano, tarefas, análise de consistência e Gate 2 concluídos.                                                  |
| `implementing` | Implementação autorizada e em andamento.                                                                                |
| `validating`   | Tarefas concluídas; evidências finais em coleta.                                                                        |
| `validated`    | Requisitos, constituição e gates aplicáveis atendidos (Gate 3).                                                         |
| `superseded`   | Outra spec substitui esta; `related_specs` não pode estar vazio e `## Substituição` preserva justificativa substantiva. |
| `abandoned`    | Trabalho interrompido; `## Abandono` preserva justificativa substantiva.                                                |

Mudanças de escopo retornam ao primeiro estado afetado. O Git preserva versões
anteriores; não mantenha regras obsoletas no texto atual apenas para formar um
changelog paralelo.

## Gates humanos

1. **Após Clarificação (Gate 1):** aprova comportamento, limites e critérios de
   sucesso.
2. **Após Plano e Tarefas (Gate 2):** aprova abordagem, riscos, sequência, testes
   e validação.
3. **Após Validação (Gate 3):** aprova a convergência; pode ser expresso pelo
   merge da PR, nas condições de [validação](validate.md#aprovação-do-gate-3-pelo-merge).

Cada aprovação registra status aprovado, pessoa ou função, data ISO, artefatos
aprovados e referência verificável. O Gate 1 também registra observações; o
Gate 2 registra exceções, inclusive "nenhuma". Campos obrigatórios não podem
conter `TODO`, `TBD` ou placeholder de template. Um agente de IA nunca registra
aprovação em nome de uma pessoa sem que ela a tenha declarado explicitamente.

## Validação oficial

O checker estrutural é somente leitura e roda no gate `static`:

```bash
dart run scripts/quality/check.dart static          # inclui o checker
dart run scripts/sdd/check_specs.dart               # somente o checker
dart run scripts/sdd/check_specs.dart --file AGENTS.md   # + links de outro documento
flutter test test/scripts/sdd                       # testes do checker
```

O checker verifica identidade e calendário, frontmatter, versão constitucional,
relações, estados e artefatos obrigatórios, registros de gates e checklist,
Constitution Check com `PASS` e sem `FAIL`, cobertura formal de FRs por tarefas
e evidências, placeholders em campos obrigatórios e links Markdown locais
(inline e por referência), incluindo fragmentos. Templates são excluídos porque
contêm placeholders intencionais. Links externos não são consultados.

Diagnósticos informam arquivo e regra; qualquer violação retorna código 1. A
ferramenta não escreve arquivos, não executa Git, não muda status e não comprova
a identidade do aprovador nem a integração do código na `main`. A revisão humana
continua responsável por semântica, exceções e gates.

Uma versão constitucional anterior exige seção `## Adoção constitucional` na spec
com `Status: aprovado`, `Versão preservada`, `Aprovador`, `Data`, `Referência` e
`Justificativa` preenchidos.

## Contexto compartilhado

Consulte [`../../development-context/README.md`](../../development-context/README.md)
e carregue apenas as áreas afetadas. A metodologia referencia políticas; não as
copia.
