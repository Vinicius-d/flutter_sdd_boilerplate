# Checks de qualidade

O contrato de qualidade vive em `scripts/quality/check.dart`. O desenvolvedor, o
hook local de pré-push e o CI (`pr-gate`) executam o mesmo script; regras novas
nascem reproduzíveis nele antes de entrar no workflow e nunca são definidas
somente no YAML.

## Princípios

- Checks são somente leitura sobre arquivos versionados. As únicas escritas são
  os artefatos gerados e não versionados: slang (`lib/generated/`), client
  OpenAPI (`lib/core/api/generated/`) e `*.g.dart`.
- Gates leves rodam primeiro, para falhar rápido; a execução para no primeiro
  gate que falha e indica o comando a corrigir.
- Não desabilite regra de lint, não exclua arquivos da análise, não pule testes
  nem reduza um gate para contornar uma falha. Relate falhas de baseline
  separadamente das regressões da mudança.
- Gates novos são promovidos de informativo para obrigatório somente quando
  rodam em checkout limpo com o Flutter do CI, não modificam arquivos
  versionados, falham com diagnóstico acionável, ficam verdes em três execuções
  consecutivas e não dependem de credenciais.

## Comandos

```bash
dart run scripts/quality/check.dart static   # format + SDD + bootstrap + arquitetura + contrato + slang + codegen + analyze
dart run scripts/quality/check.dart all      # static + flutter test
dart run scripts/quality/check.dart build    # flutter build apk --debug --flavor dev
```

Opções: `--base <ref>` (compara com o merge-base de `<ref>`, como o `pr-gate`) e
`--pre-push` (uso do hook).

| Passo          | O que verifica                                                                 | Modo           | Bloqueante |
| -------------- | ------------------------------------------------------------------------------ | -------------- | ---------- |
| `format`       | `dart format --set-exit-if-changed` em todos os `.dart` (exceto gerados)       | `static`/`all` | Sim        |
| `sdd`          | checker de `scripts/sdd/` sobre `specs/`, guias e `.md` alterados              | `static`/`all` | Sim        |
| `bootstrap`    | marcadores `TODO(bootstrap):` (aviso com `BOOTSTRAP.md`, erro sem ele)         | `static`/`all` | Sim*       |
| `architecture` | `sl()` só nos composition roots; camadas domain/data/presentation; sem GetX    | `static`/`all` | Sim        |
| `contract`     | snapshot `contracts/backend-openapi.json` normalizado como o sync o grava     | `static`/`all` | Sim        |
| `i18n`         | `dart run slang`                                                               | todos          | Sim        |
| `codegen`      | `dart run scripts/openapi/generate.dart` (client + `build_runner`)             | todos          | Sim        |
| `analyze`      | `flutter analyze` (infos também reprovam)                                      | `static`/`all` | Sim        |
| `test`         | `flutter test`                                                                 | `all`          | Sim        |
| `build`        | `flutter build apk --debug --flavor dev -t lib/main_dev.dart`                  | `build`        | Sim (job `build-android`) |

\* Enquanto o `BOOTSTRAP.md` existir, a adaptação está em andamento e os
marcadores só geram aviso. Ao concluir a adaptação, apague o `BOOTSTRAP.md`: a
partir daí qualquer marcador restante reprova o gate.

Cada passo também roda isolado:

```bash
dart run scripts/sdd/check_specs.dart
dart run scripts/bootstrap/check.dart
dart run scripts/architecture/check.dart
dart run scripts/openapi/check.dart
```

Testes direcionados continuam sendo o primeiro passo de cada incremento:
`flutter test test/<módulo>/...`.

### Arquivos alterados

- **Local, sem `--base`:** arquivos dos commits que ainda não estão em nenhuma
  branch remota, mais mudanças não commitadas e arquivos não rastreados. Em um
  repositório sem commits (logo após `git init`), todos os arquivos.
- **Local ou CI, com `--base <ref>`:** diferença para o merge-base de `<ref>`,
  mais a árvore de trabalho. O `pr-gate` usa o SHA da base da PR. Para reproduzir
  a PR localmente: `--base origin/main`.
- **Hook:** para cada ref enviada, a diferença desde o commit remoto; em branch
  nova, os commits que nenhuma branch remota contém.

`lib/generated/`, `lib/core/api/generated/`, `.claude/`, `build/` e
`.dart_tool/` nunca entram; templates SDD ficam fora da verificação de links.
Os arquivos alterados definem os documentos `.md` que o checker SDD verifica.

### Arquitetura

O passo `architecture` (`scripts/architecture/`) transforma em gate as regras do
[`CLAUDE.md`](../../../CLAUDE.md) que podem ser verificadas por texto:

| Regra                | Falha quando                                                                         |
| -------------------- | ------------------------------------------------------------------------------------ |
| `service-locator`    | `sl(...)`, `GetIt.instance` ou `GetIt.I` fora de `service_locator.dart`, `app_router.dart` e `bootstrap.dart` |
| `layer-domain`       | `domain/` importa Flutter/UI, Bloc, Dio/Retrofit, `core/api/`, `data/` ou `presentation/` |
| `layer-presentation` | `presentation/` importa `data/` ou `core/api/`                                       |
| `layer-data`         | `data/` importa `presentation/`                                                      |
| `getx`               | qualquer import de `package:get/`                                                    |

Regras que dependem de semântica (strings hardcoded, widgets gigantes, regra de
negócio na UI) continuam na revisão humana.

### `.env` e código gerado

- O `pubspec.yaml` declara `.env` como asset; sem ele, testes e build não
  compilam. `all` falha cedo com a instrução `cp .env.example .env`. O CI cria o
  arquivo a partir do `.env.example`, que não contém segredos.
- `lib/generated/`, `lib/core/api/generated/` e `*.g.dart` não são versionados:
  os passos `i18n` e `codegen` os regeneram antes da análise, para que a análise
  e os testes nunca usem artefatos defasados. Depois de cada `flutter pub get`
  (e em checkout novo), rode `dart run scripts/setup.dart`.
- Fluxo do contrato OpenAPI em [contrato da API](../contracts/backend-api-contract.md).

## CI: `pr-gate`

`.github/workflows/pr-gate.yml` roda em PRs prontas (`opened`, `synchronize`,
`reopened`, `ready_for_review`); rascunhos não consomem minutos. Dois jobs em
paralelo:

- **`quality`:** instala o Flutter fixado, cria o `.env` a partir do template,
  roda `flutter pub get` e `check.dart all --base <sha da base da PR>`.
- **`build-android`:** Java 17 + `check.dart build`.

O gate vem **ligado**. Para desligar temporariamente (por exemplo, para poupar
minutos do Actions), crie a variável de repositório `PR_GATE_ENABLED` com valor
`false` (Settings → Secrets and variables → Actions → Variables). Com a flag
desligada, os jobs aparecem como *skipped* e a qualidade depende do hook local e
de rodar `check.dart all` antes de abrir a PR.

- Permissões somente de leitura, sem segredos.
- O Flutter do CI é fixado na versão usada no desenvolvimento (ver
  `flutter-version` no workflow). Ao atualizar o Flutter local, atualize o
  workflow na mesma mudança.
- O merge só é bloqueado com os jobs `quality` e `build-android` marcados como
  required checks na proteção da `main`: Settings → Branches (ou Rules →
  Rulesets) → *Require status checks to pass*. Configure depois que o
  `pr-gate.yml` estiver na `main` (um required check que nunca reporta deixa as
  PRs pendentes) e nunca com a flag desligada (o GitHub trata job pulado como
  aprovado).
- `auto-tag.yml` cria a tag `vX.Y.Z` a cada push na `main` a partir do
  `version` do `pubspec.yaml`.

## Hooks locais

Ative uma vez por clone:

```bash
git config core.hooksPath .githooks
```

| Hook          | O que roda                                                           | Contorno pontual        |
| ------------- | -------------------------------------------------------------------- | ----------------------- |
| `pre-push`    | `check.dart static --pre-push` (sem a suíte de testes, que fica no CI) | `git push --no-verify`  |
| `commit-msg`  | `scripts/git/commit_msg.dart`: Conventional Commits                  | `git commit --no-verify` |
| `post-commit` | só preserva um hook local de mesmo nome                              | —                       |

Em macOS/Linux, os launchers precisam do bit de execução no Git
(`git update-index --chmod=+x .githooks/*`). Hooks locais não versionados em
`.git/hooks/` continuam valendo: cada launcher executa primeiro o hook local de
mesmo nome, quando existir, e só então o gate.

## Build

`check.dart build` gera as strings, o client OpenAPI e o APK de debug do flavor
`dev`. A assinatura do `android/app/build.gradle.kts`:

- debug usa a `debug.keystore` padrão do Android (CI e máquinas novas);
- release usa `android/key.properties` (fora do Git) e, sem ele, fica sem
  assinatura: não há fallback para a chave de debug.

Builds de release (`appbundle`, `ipa`) e publicação só com pedido explícito. Não
há build iOS no CI: exigiria runner macOS e certificados.

## Decisões e dívidas

| Item                                  | Situação                                                                      |
| ------------------------------------- | ----------------------------------------------------------------------------- |
| `pubspec.lock`                        | Versionado: CI reproduzível e auditoria de dependências possível              |
| Flavors no iOS                        | Pendente: exige schemes `dev`/`prod` no Xcode (ver `BOOTSTRAP.md`)            |
| Auditoria de dependências e segredos  | Sem gate; avaliar `osv-scanner`/`gitleaks` quando houver CI estável           |
| Cobertura sem limite                  | `flutter test --coverage` é informativo; definir limite com medição estável   |
| Sem `integration_test/`               | Fluxos ponta a ponta demonstrados manualmente até haver emulador no CI        |
