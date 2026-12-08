# Gateway canônico do app

<!-- TODO(bootstrap): troque o título pelo nome do app. -->

Este arquivo é o ponto de entrada compartilhado por pessoas e agentes de IA
(Claude Code, Codex, Kiro e outros). Ele roteia para as fontes vigentes; não
substitui as regras de código, a estratégia, a spec nem as configurações
executáveis.

O repositório é um único pacote Flutter (`pubspec.yaml` na raiz), com Clean
Architecture por módulo e BLoC. As regras de arquitetura, i18n e acessibilidade
estão no [`CLAUDE.md`](CLAUDE.md), que é a fonte canônica dessas regras para
qualquer agente — não apenas para o Claude Code.

Enquanto o [`BOOTSTRAP.md`](BOOTSTRAP.md) existir, o projeto ainda está sendo
adaptado a partir do boilerplate: confira os itens pendentes antes de assumir
que um valor de exemplo (URL, nome, cor, contrato) é real.

## Mapa

| Caminho                       | Conteúdo                                         | Fonte                                                                          |
| ----------------------------- | ------------------------------------------------ | ------------------------------------------------------------------------------ |
| `lib/`, `test/`               | App e testes (espelham os módulos)               | [`CLAUDE.md`](CLAUDE.md)                                                       |
| `docs/`                       | Estratégias e contexto de desenvolvimento        | [índice de contexto](docs/development-context/README.md)                       |
| `specs/`                      | Specs SDD vivas                                  | [catálogo](specs/README.md)                                                    |
| `scripts/`                    | Tooling Dart (gates, checkers, scaffold, rename) | [checks de qualidade](docs/development-context/quality/quality-gates.md)       |
| `contracts/`, `lib/core/api/` | Contrato OpenAPI do backend e client gerado      | [contrato da API](docs/development-context/contracts/backend-api-contract.md)  |
| `.github/`, `.githooks/`      | CI, template de PR e hooks locais                | [checks de qualidade](docs/development-context/quality/quality-gates.md)       |
| `.claude/`                    | Comandos e permissões do Claude Code             | [comandos](.claude/commands/)                                                  |

## Ordem de trabalho

1. Verifique `git status` e preserve alterações preexistentes e fora do escopo.
2. Classifique tipo e risco e selecione a abordagem no
   [roteador de estratégias](docs/development-strategies/README.md).
3. Para SDD, leia a [constituição](docs/development-strategies/sdd/constitution.md),
   procure a spec no [catálogo](specs/README.md) e execute somente a fase
   autorizada do [ciclo de vida](docs/development-strategies/sdd/README.md).
   Preserve os gates humanos.
4. Leia as regras do [`CLAUDE.md`](CLAUDE.md) e carregue apenas as fontes
   aplicáveis do [índice de contexto](docs/development-context/README.md).
5. Confirme o código, as configurações e os testes reais da revisão atual antes
   de confiar em exemplos documentais.
6. Implemente com teste antes do código comportamental e valide com os gates
   proporcionais (abaixo). Registre evidências e limitações reais.
7. Registre a mudança no [`CHANGELOG.md`](CHANGELOG.md) quando ela afetar o app
   ou o fluxo de desenvolvimento.

## Gates

O contrato de qualidade é `scripts/quality/check.dart`; o CI (`pr-gate`) e os
hooks executam o mesmo script. Detalhes em
[checks de qualidade](docs/development-context/quality/quality-gates.md).

| Mudança                                     | Gate mínimo antes de concluir                                  |
| ------------------------------------------- | -------------------------------------------------------------- |
| Qualquer mudança de código                  | teste focado + `dart run scripts/quality/check.dart all`       |
| Somente documentação ou specs               | `dart run scripts/quality/check.dart static`                   |
| Build, flavors, Gradle, Xcode ou plugins    | `all` + `dart run scripts/quality/check.dart build`            |
| Contrato da API do backend mudou            | `dart run scripts/openapi/sync.dart` + `all` (ver [contrato](docs/development-context/contracts/backend-api-contract.md)) |
| Tela ou componente novo/alterado            | `all`, incluindo teste `_text_scale_test.dart` (ver CLAUDE.md) |

Depois de cada `flutter pub get` (e em checkout novo), rode
`dart run scripts/setup.dart`: o código gerado não é versionado e o app não
compila sem ele. Ative os hooks versionados uma vez por clone:
`git config core.hooksPath .githooks`.

## Regras não negociáveis

- Leia e grave texto em UTF-8; preserve a acentuação em português.
- Não descarte nem sobrescreva mudanças preexistentes sem autorização.
- Faça alterações pequenas, rastreáveis e testáveis; não reescreva módulos nem
  troque bibliotecas ou padrões sem necessidade demonstrada.
- Não use GetX (`get`, Rx, `Obx`, `Get.*`); `sl()` só nos composition roots
  (regras completas no [`CLAUDE.md`](CLAUDE.md)).
- Checks são somente leitura. Código gerado não é versionado nem editado à mão:
  `lib/generated/` (slang), `lib/core/api/generated/` (client OpenAPI) e
  `*.g.dart` são recriados por `dart run scripts/setup.dart` e pelo gate. O
  snapshot `contracts/backend-openapi.json` só muda por
  `dart run scripts/openapi/sync.dart`.
- Não remova testes, regras de lint nem configurações de CI para fazer um gate
  passar. Relate falhas de baseline separadamente das regressões da mudança.
- Não leia para copiar, não versione e não exponha `.env`, `android/key.properties`,
  keystores nem credenciais
  ([segurança](docs/development-context/security/security-policy.md)).
- Não faça commit, push, merge, tag, publicação nas lojas nem deploy sem pedido
  explícito na hora. Alterar `version` no `pubspec.yaml` muda a tag criada pelo
  `auto-tag` na `main`.

## Commits, PRs e revisão

- Commits em [Conventional Commits](https://www.conventionalcommits.org/):
  `tipo(escopo opcional): descrição` (`feat`, `fix`, `refactor`, `test`, `docs`,
  `chore`, `ci`, `build`, `perf`, `style`, `revert`). O hook `commit-msg`
  valida o cabeçalho.
- PRs seguem o [template](.github/PULL_REQUEST_TEMPLATE.md) e passam pelo
  `pr-gate`. Spec SDD com Gate 3 pelo merge segue
  [validação](docs/development-strategies/sdd/validate.md#aprovação-do-gate-3-pelo-merge).
- Na revisão, compare diff, requisitos, testes e documentação: gates verdes não
  comprovam sozinhos que a intenção foi atendida.

## Adaptadores

- O [`CLAUDE.md`](CLAUDE.md) importa este gateway e mantém as regras de código do
  app; não copie essas regras para outros arquivos.
- Os comandos de `.claude/commands/` só apontam para as fases do SDD e para o
  scaffold; a metodologia continua nos documentos canônicos.
- Codex e Kiro leem `AGENTS.md` nativamente; não crie steering que duplique este
  gateway.
- `.claude/worktrees/` são checkouts de outras branches, não fontes canônicas.
- Uma regra específica de provedor nunca prevalece sobre constituição, spec
  aprovada, contexto compartilhado ou configuração real.
