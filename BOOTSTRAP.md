# Adaptação do boilerplate

Checklist para transformar o boilerplate no app real. Enquanto este arquivo
existir, o gate `bootstrap` só **avisa** sobre os marcadores `TODO(bootstrap)`
restantes. Quando terminar, apague este arquivo: a partir daí qualquer marcador
restante **reprova** o gate.

```bash
dart run scripts/bootstrap/check.dart   # lista os marcadores restantes
```

## 1. Identidade (rode primeiro)

- [ ] Renomear pacote, imports, applicationId, bundle id e nome exibido:

  ```bash
  dart run scripts/bootstrap/rename.dart --name meu_app --org com.empresa --display "Meu App"
  flutter pub get && dart run scripts/setup.dart
  ```

- [ ] Ajustar `description` do `pubspec.yaml`.
- [ ] Título do `AGENTS.md` e `appName` em `lib/i18n/common_pt_BR.i18n.csv`.
- [ ] Ícone e splash (`flutter_launcher_icons` e `flutter_native_splash`, se
  usados).

## 2. Repositório e CI

- [ ] `git init` (se ainda não houver), primeiro commit e repositório remoto.
- [ ] `git config core.hooksPath .githooks` em cada clone.
- [ ] Depois que o `pr-gate.yml` estiver na `main`, marcar `quality` e
  `build-android` como required checks.
- [ ] Conferir a versão do Flutter fixada no `pr-gate.yml` com a local.

## 3. Ambientes e plataformas

- [ ] URLs da API por flavor em `lib/core/config/environment.dart`.
- [ ] Flavors no iOS: criar os schemes `dev` e `prod` no Xcode (com build
  configurations `Debug-dev`, `Release-prod` etc.) e bundle id `.dev` no flavor
  de desenvolvimento. Sem eles, `flutter run --flavor dev` só funciona no
  Android.
- [ ] Chave de release do Android em `android/key.properties` (fora do Git).

## 4. Contrato da API

- [ ] Apontar `defaultBackendContract` (`scripts/openapi/src/contract.dart`)
  para o backend real e ajustar `excludedSecuritySchemes`/`accessTokenScheme`
  em `scripts/openapi/src/normalize.dart`.
- [ ] Trocar o snapshot de exemplo:
  `dart run scripts/openapi/sync.dart --from <openapi.json>`.
- [ ] Adaptar ou remover a feature de exemplo `lib/home/` (e seus testes) e a
  spec de exemplo em `specs/`.

## 5. Governança e domínio

- [ ] Descrever o app em "Contexto do Projeto" no `CLAUDE.md`.
- [ ] Revisar a constituição SDD com o maintainer e registrar a ratificação do
  projeto como emenda.
- [ ] Acrescentar os riscos do domínio ao roteador
  (`docs/development-strategies/README.md`).
- [ ] Listar as categorias de dados sensíveis na política de segurança.
- [ ] Cor da marca em `lib/core/themes/app_theme.dart`.

## 6. Integrações opcionais

- [ ] Firebase: `docs/development-context/integrations/firebase.md`.
- [ ] Autenticação: implementar `AccessTokenProvider` sobre o Secure Storage
  (com spec SDD).

## 7. Concluir

- [ ] `dart run scripts/bootstrap/check.dart` sem marcadores.
- [ ] `dart run scripts/quality/check.dart all` verde.
- [ ] Apagar este arquivo e registrar a adoção no `CHANGELOG.md`.
