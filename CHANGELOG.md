# Changelog

Todas as mudanças relevantes do app e do fluxo de desenvolvimento. Formato
inspirado em [Keep a Changelog](https://keepachangelog.com/pt-BR/1.1.0/); a
versão segue o `version` do `pubspec.yaml`.

## [Não publicado]

## [0.1.0] - 2026-12-08

### Adicionado

- Boilerplate inicial: Clean Architecture por módulo, BLoC, go_router, get_it,
  Dio com client gerado do OpenAPI, Slang e flavors `dev`/`prod` (Android).
- Feature de referência `home` (estado da API) com testes em todas as camadas,
  inclusive de escala de fonte.
- SDD: constituição, guias das fases, templates, catálogo `specs/`, checker e
  spec de exemplo.
- Quality gates em `scripts/quality/check.dart` (format, SDD, bootstrap,
  arquitetura, contrato, slang, codegen, analyze, test, build), hooks
  `pre-push` e `commit-msg` e `pr-gate` no GitHub Actions.
- Scaffold de feature, rename do projeto e checklist `BOOTSTRAP.md`.
- Comandos e permissões do Claude Code em `.claude/`.
