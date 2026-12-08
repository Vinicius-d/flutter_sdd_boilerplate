# Flutter SDD Boilerplate

Ponto de partida para apps Flutter com Spec-Driven Development (SDD), Clean
Architecture por módulo, BLoC e quality gates executáveis, prontos para pessoas
e agentes de IA trabalharem com as mesmas regras.

> Recém-copiado? Comece pelo [`BOOTSTRAP.md`](BOOTSTRAP.md).

## O que vem pronto

| Área                | Conteúdo                                                                                         |
| ------------------- | ------------------------------------------------------------------------------------------------ |
| Arquitetura         | `data/domain/presentation` por módulo, Bloc com eventos, use cases com `Either<Failure, T>`      |
| Infra               | go_router + screen tracking, get_it, Dio + client gerado do OpenAPI, flavors `dev`/`prod`        |
| i18n                | Slang com CSV (pt-BR, en-US, es-ES)                                                               |
| Acessibilidade      | Regras de fonte dinâmica, `TextMetricsExtension` e testes em 5 escalas de fonte                   |
| Integrações         | Analytics, relatório de erros e Remote Config atrás de interfaces (Firebase opcional)            |
| SDD                 | Constituição, 6 fases, templates, catálogo `specs/` e checker estrutural                          |
| Gates               | format, SDD, bootstrap, arquitetura, contrato, slang, codegen, analyze, test, build              |
| Guardrails          | Hooks `pre-push` e `commit-msg`, `pr-gate` no GitHub Actions, permissões do Claude Code           |
| Produtividade       | Scaffold de feature, rename do projeto, comandos `/sdd-*` para o Claude Code                      |
| Referência          | Feature `home` completa (API → Bloc → página) com testes e uma spec SDD de exemplo               |

## Começando

```bash
cp .env.example .env
flutter pub get
dart run scripts/setup.dart          # .env + slang + client OpenAPI
git config core.hooksPath .githooks  # hooks versionados
flutter run --flavor dev -t lib/main_dev.dart
```

Outra URL de API sem criar flavor:
`flutter run --flavor dev -t lib/main_dev.dart --dart-define=API_BASE_URL=http://10.0.2.2:3000`.

## Comandos

| Comando                                                  | Para quê                                          |
| -------------------------------------------------------- | ------------------------------------------------- |
| `dart run scripts/quality/check.dart all`                | Gate completo (o mesmo do CI)                     |
| `dart run scripts/quality/check.dart static`             | Gate sem testes (o mesmo do `pre-push`)           |
| `dart run scripts/quality/check.dart build`              | APK debug do flavor `dev`                         |
| `dart run scripts/scaffold/feature.dart <nome>`          | Nova feature no padrão do projeto, com testes     |
| `dart run scripts/openapi/sync.dart --from <json>`       | Atualizar o contrato do backend e o client        |
| `dart run scripts/sdd/check_specs.dart`                  | Validar o catálogo de specs                       |
| `dart run scripts/bootstrap/check.dart`                  | Listar o que falta adaptar                        |
| `dart run scripts/bootstrap/rename.dart --name --org`    | Renomear o projeto                                |

## Fluxo de trabalho

1. Classifique a mudança no [roteador](docs/development-strategies/README.md):
   mudanças de risco seguem o [SDD](docs/development-strategies/sdd/README.md)
   (spec → clarificação → plano → tarefas → implementação → validação, com 3
   gates humanos).
2. Implemente test-first seguindo o [`CLAUDE.md`](CLAUDE.md).
3. Valide com os [gates](docs/development-context/quality/quality-gates.md) e
   registre no [`CHANGELOG.md`](CHANGELOG.md).

No Claude Code, os comandos `/sdd-specify`, `/sdd-clarify`, `/sdd-plan`,
`/sdd-tasks`, `/sdd-implement`, `/sdd-validate` e `/feature` conduzem cada etapa.

## Documentação

- [`AGENTS.md`](AGENTS.md): gateway para pessoas e agentes.
- [`CLAUDE.md`](CLAUDE.md): regras de código, arquitetura, i18n e acessibilidade.
- [Contexto de desenvolvimento](docs/development-context/README.md): qualidade,
  segurança, contrato da API e Firebase.
- [Catálogo de specs](specs/README.md).
